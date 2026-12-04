-- Client entry point. Everything privileged is decided by the server.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")

local Movement = require(script.Parent:WaitForChild("Movement"))
local UI = require(script.Parent:WaitForChild("UI"))
local TeamManagement = require(script.Parent:WaitForChild("TeamManagement"))
local SecurityScanner = require(script.Parent:WaitForChild("SecurityScanner"))

local DOOR_TAG = "PA_TestDoor" -- must match AdminConfig.doorTag
local JUMP_ATTRIBUTE = "PA_InfiniteJump"

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local remotes = ReplicatedStorage:WaitForChild("PrisonAdminRemotes", 15)
if not remotes then
	warn("PrisonAdmin: server remotes not found. Check the server installation.")
	return
end
local requestEvent = remotes:WaitForChild("Request")
local responseEvent = remotes:WaitForChild("Response")

local connections = {}
local pending = {}
local nextId = 0
local closed = false
local state = nil
local scanResults = {}
local ui, movement, movementRow

local function shutdown()
	if closed then
		return
	end
	closed = true
	for index = #connections, 1, -1 do
		connections[index]:Disconnect()
		connections[index] = nil
	end
	pending = {}
	movement:destroy()
	ui:destroy()
end

local function request(action, payload)
	if closed then
		return
	end
	nextId = nextId + 1
	local id = nextId
	pending[id] = action
	ui:setStatus("Sending " .. action .. "...")
	requestEvent:FireServer(id, action, payload or {})
	task.delay(8, function()
		if pending[id] then
			pending[id] = nil
			ui:setStatus("No response from server: " .. action, "error")
		end
	end)
end

local function updateMovementRow()
	if movementRow and movement then
		movementRow.Text = "State: " .. movement:describe()
	end
end

local function render()
	for _, page in pairs(ui.pages) do
		ui:clear(page)
	end
	movementRow = nil
	local pages = ui.pages
	if not state or not state.isAdmin then
		for _, page in pairs(pages) do
			ui:addRow(page, "Not authorized.")
			ui:addRow(page, "Refresh permissions", function()
				request("getState")
			end)
		end
		return
	end

	local jumpText = "Infinite Jump: OFF"
	if state.infiniteJump then
		jumpText = "Infinite Jump: ON"
	end
	ui:addRow(pages.Move, jumpText, function()
		request("setInfiniteJump", { enabled = not state.infiniteJump })
	end)
	movementRow = ui:addRow(pages.Move, "")
	updateMovementRow()
	ui:addRow(pages.Move, "Reset movement settings", function()
		request("resetMovement")
	end)

	TeamManagement.render(ui, pages.Team, state, request)

	local owned = {}
	for _, name in ipairs(state.inventory) do
		owned[name] = true
	end
	for _, name in ipairs(state.items) do
		local verb, action = "Give ", "giveItem"
		if owned[name] then
			verb, action = "Remove ", "removeItem"
		end
		ui:addRow(pages.Items, verb .. name, function()
			request(action, { item = name })
		end)
	end
	ui:addRow(pages.Items, "Refresh inventory", function()
		request("getState")
	end)

	if #state.doors == 0 then
		ui:addRow(pages.World, "No tagged test doors found.")
	end
	for _, door in ipairs(state.doors) do
		local verb = "Open "
		if door.open then
			verb = "Close "
		end
		ui:addRow(pages.World, verb .. door.name, function()
			request("setDoor", { door = door.name, open = not door.open })
		end)
	end
	ui:addRow(pages.World, "Run security scan", function()
		scanResults = SecurityScanner.scan(ReplicatedStorage, CollectionService:GetTagged(DOOR_TAG))
		if #scanResults == 0 then
			scanResults = { "No findings from these limited checks." }
		end
		render()
	end)
	for _, finding in ipairs(scanResults) do
		ui:addRow(pages.World, finding)
	end

	ui:addRow(pages.Admin, "Permission: administrator")
	ui:addRow(pages.Admin, "Admins online: " .. table.concat(state.admins, ", "))
	ui:addRow(pages.Admin, "Door auto-close: " .. tostring(state.autoClose) .. "s (tap)", function()
		request("setAutoClose", { seconds = state.autoClose == 0 and 5 or 0 })
	end)
	ui:addRow(pages.Admin, "Animations: " .. (ui.animate and "ON" or "OFF"), function()
		ui.animate = not ui.animate
		render()
	end)
	ui:addRow(pages.Admin, "Refresh", function()
		request("getState")
	end)
	ui:addRow(pages.Admin, "Event log (newest first)")
	for _, line in ipairs(state.logs) do
		ui:addRow(pages.Admin, line)
	end
end

ui = UI.new(playerGui, {
	userInput = UserInputService,
	tween = TweenService,
	camera = workspace.CurrentCamera,
}, shutdown)
for _, name in ipairs({ "Move", "Team", "Items", "World", "Admin" }) do
	ui:addPage(name)
end
movement = Movement.new(player, UserInputService, os.clock, updateMovementRow)

local function syncJump()
	movement:setEnabled(player:GetAttribute(JUMP_ATTRIBUTE) == true)
end

table.insert(connections, player:GetAttributeChangedSignal(JUMP_ATTRIBUTE):Connect(syncJump))
table.insert(connections, responseEvent.OnClientEvent:Connect(function(id, ok, data)
	local action = pending[id]
	if not action then
		return
	end
	pending[id] = nil
	if ok then
		state = data
		render()
		if data.isAdmin then
			ui:setStatus("Done: " .. action, "ok")
		else
			ui:setStatus("Not authorized", "error")
		end
	else
		ui:setStatus(action .. " failed: " .. tostring(data), "error")
	end
end))
table.insert(connections, script.Destroying:Connect(shutdown))

syncJump()
render()
ui:select("Move")
request("getState")
