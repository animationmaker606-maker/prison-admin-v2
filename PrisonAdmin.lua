--[[
PrisonAdmin.lua - Prison Admin V2 (satu file), untuk experience milik sendiri.

Pasang ISI YANG SAMA di dua tempat:
  1. LocalScript di StarterPlayer > StarterPlayerScripts   -> GUI
  2. Script di ServerScriptService                         -> izin dan fitur admin

Tanpa Script server: GUI dan scanner tetap jalan; Infinite Jump hanya bisa
dipakai saat playtest di Roblox Studio.
]]

local RunService = game:GetService("RunService")

local VERSION = "3.0"
local REMOTES_NAME = "PrisonAdminV2Remotes"
local JUMP_ATTRIBUTE = "PA_InfiniteJump"

-- Konfigurasi. Izin admin hanya diputuskan oleh salinan di server.
local CONFIG = {
	-- Add the numeric UserIds of trusted administrators.
	adminUserIds = {},
	-- The user who owns the experience is an admin automatically.
	allowCreator = true,
	-- Studio only: treat every test player as admin. Keep false when not testing.
	studioEveryoneIsAdmin = false,
	-- Tanpa Script server: Infinite Jump lokal tetap jalan di game yang sudah
	-- dipublish, hanya untuk pemilik game atau UserId di adminUserIds.
	-- Pemeriksaan ini ada di client, jadi hanya cocok untuk efek lokal.
	standaloneMode = true,

	teams = { "Guards", "Inmates", "Testers" },
	items = { "TestKeycard", "TestFlashlight" },
	doorTag = "PA_TestDoor",

	rateBurst = 8,
	ratePerSecond = 3,
	maxLogs = 100,
}

-- LOGIKA IZIN --------------------------------------------------
local AdminLogic = {}
AdminLogic.__index = AdminLogic

local function contains(list, value)
	for _, item in ipairs(list) do
		if item == value then
			return true
		end
	end
	return false
end

-- Each action lists the exact payload fields and types it accepts.
local SCHEMAS = {
	getState = {},
	setInfiniteJump = { enabled = "boolean" },
	resetMovement = {},
	changeTeam = { team = "string" },
	giveItem = { item = "string" },
	removeItem = { item = "string" },
	setDoor = { door = "string", open = "boolean" },
	setAutoClose = { seconds = "number" },
}

local function validate(action, payload)
	local schema = SCHEMAS[action]
	if not schema or type(payload) ~= "table" then
		return false
	end
	for key in pairs(payload) do
		if schema[key] == nil then
			return false
		end
	end
	for key, kind in pairs(schema) do
		local value = payload[key]
		if type(value) ~= kind then
			return false
		end
		if kind == "string" and #value > 50 then
			return false
		end
		if kind == "number" and (value ~= value or value == math.huge or value == -math.huge) then
			return false
		end
	end
	return true
end

function AdminLogic.new(config, world, clock)
	return setmetatable({
		config = config,
		world = world,
		clock = clock,
		buckets = {},
		logs = {},
		autoClose = 0,
	}, AdminLogic)
end

function AdminLogic:isAdmin(userId)
	local world, config = self.world, self.config
	if config.studioEveryoneIsAdmin and world.isStudio() then
		return true
	end
	if config.allowCreator and world.isCreator(userId) then
		return true
	end
	return contains(config.adminUserIds, userId)
end

function AdminLogic:allow(userId)
	local now = self.clock()
	local bucket = self.buckets[userId] or { tokens = self.config.rateBurst, at = now }
	bucket.tokens = math.min(self.config.rateBurst,
		bucket.tokens + (now - bucket.at) * self.config.ratePerSecond)
	bucket.at = now
	self.buckets[userId] = bucket
	if bucket.tokens < 1 then
		return false
	end
	bucket.tokens = bucket.tokens - 1
	return true
end

function AdminLogic:log(userId, text)
	table.insert(self.logs, 1, "#" .. tostring(userId) .. " " .. text)
	while #self.logs > self.config.maxLogs do
		table.remove(self.logs)
	end
end

function AdminLogic:forget(userId)
	self.buckets[userId] = nil
end

function AdminLogic:state(userId)
	local world = self.world
	local admins = {}
	for _, player in ipairs(world.players()) do
		if self:isAdmin(player.userId) then
			table.insert(admins, player.name)
		end
	end
	local logs = {}
	for index = 1, math.min(20, #self.logs) do
		logs[index] = self.logs[index]
	end
	return {
		isAdmin = true,
		infiniteJump = world.getInfiniteJump(userId),
		teams = world.teams(),
		currentTeam = world.currentTeam(userId),
		items = self.config.items,
		inventory = world.inventory(userId),
		doors = world.doors(),
		admins = admins,
		logs = logs,
		autoClose = self.autoClose,
	}
end

-- userId must come from the Player object Roblox passes to the server.
function AdminLogic:handle(userId, action, payload)
	if not self:allow(userId) then
		return false, "rate_limited"
	end
	if type(action) ~= "string" or not validate(action, payload) then
		return false, "invalid_request"
	end
	if not self:isAdmin(userId) then
		if action == "getState" then
			return true, { isAdmin = false }
		end
		self:log(userId, "denied " .. action)
		return false, "not_authorized"
	end

	local world, config = self.world, self.config
	local done = true
	if action == "getState" then
		return true, self:state(userId)
	elseif action == "setInfiniteJump" then
		world.setInfiniteJump(userId, payload.enabled)
	elseif action == "resetMovement" then
		world.setInfiniteJump(userId, false)
		world.resetMovement(userId)
	elseif action == "changeTeam" then
		done = contains(config.teams, payload.team) and world.setTeam(userId, payload.team)
	elseif action == "giveItem" then
		done = contains(config.items, payload.item) and world.giveItem(userId, payload.item)
	elseif action == "removeItem" then
		done = contains(config.items, payload.item) and world.removeItem(userId, payload.item)
	elseif action == "setDoor" then
		done = world.setDoor(payload.door, payload.open, self.autoClose)
	elseif action == "setAutoClose" then
		local seconds = payload.seconds
		done = seconds >= 0 and seconds <= 60
		if done then
			self.autoClose = seconds
		end
	end
	if not done then
		return false, "rejected"
	end
	self:log(userId, action)
	return true, self:state(userId)
end

-- SERVER -------------------------------------------------------
local function startServer()
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local CollectionService = game:GetService("CollectionService")
	local StarterPlayer = game:GetService("StarterPlayer")
	local Teams = game:GetService("Teams")

	local ITEM_ATTRIBUTE = "PA_Item"
	local doorVersions = {}

	local function playerFor(userId)
		return Players:GetPlayerByUserId(userId)
	end

	local function findTeam(name)
		for _, team in ipairs(Teams:GetTeams()) do
			if team.Name == name then
				return team
			end
		end
		return nil
	end

	local function ownedItems(player)
		local found = {}
		local containers = { player:FindFirstChildOfClass("Backpack"), player.Character }
		for index = 1, 2 do
			local container = containers[index]
			if container then
				for _, child in ipairs(container:GetChildren()) do
					if child:GetAttribute(ITEM_ATTRIBUTE) then
						table.insert(found, child)
					end
				end
			end
		end
		return found
	end

	local function findDoor(name)
		for _, door in ipairs(CollectionService:GetTagged(CONFIG.doorTag)) do
			if door.Name == name and door:IsA("BasePart") and door:IsDescendantOf(workspace) then
				return door
			end
		end
		return nil
	end

	local function applyDoor(door, open)
		if door:GetAttribute("PA_Transparency") == nil then
			door:SetAttribute("PA_Transparency", door.Transparency)
			door:SetAttribute("PA_CanCollide", door.CanCollide)
		end
		door:SetAttribute("PA_Open", open)
		if open then
			door.CanCollide = false
			door.Transparency = 0.75
		else
			door.CanCollide = door:GetAttribute("PA_CanCollide")
			door.Transparency = door:GetAttribute("PA_Transparency")
		end
	end

	local world = {}

	function world.isStudio()
		return RunService:IsStudio()
	end

	function world.isCreator(userId)
		return game.CreatorType == Enum.CreatorType.User and game.CreatorId == userId
	end

	function world.players()
		local list = {}
		for _, player in ipairs(Players:GetPlayers()) do
			table.insert(list, { userId = player.UserId, name = player.Name })
		end
		return list
	end

	function world.teams()
		local names = {}
		for _, name in ipairs(CONFIG.teams) do
			if findTeam(name) then
				table.insert(names, name)
			end
		end
		return names
	end

	function world.currentTeam(userId)
		local player = playerFor(userId)
		return player and player.Team and player.Team.Name or "None"
	end

	function world.setTeam(userId, name)
		local player, team = playerFor(userId), findTeam(name)
		if not player or not team then
			return false
		end
		player.Neutral = false
		player.Team = team
		return true
	end

	function world.getInfiniteJump(userId)
		local player = playerFor(userId)
		return player ~= nil and player:GetAttribute(JUMP_ATTRIBUTE) == true
	end

	function world.setInfiniteJump(userId, enabled)
		local player = playerFor(userId)
		if player then
			player:SetAttribute(JUMP_ATTRIBUTE, enabled)
		end
	end

	function world.resetMovement(userId)
		local player = playerFor(userId)
		local humanoid = player and player.Character
			and player.Character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.WalkSpeed = StarterPlayer.CharacterWalkSpeed
			humanoid.UseJumpPower = StarterPlayer.CharacterUseJumpPower
			humanoid.JumpPower = StarterPlayer.CharacterJumpPower
			humanoid.JumpHeight = StarterPlayer.CharacterJumpHeight
		end
	end

	function world.inventory(userId)
		local player = playerFor(userId)
		local names = {}
		if player then
			for _, item in ipairs(ownedItems(player)) do
				table.insert(names, item.Name)
			end
		end
		return names
	end

	function world.giveItem(userId, name)
		local player = playerFor(userId)
		local backpack = player and player:FindFirstChildOfClass("Backpack")
		if not backpack then
			return false
		end
		for _, item in ipairs(ownedItems(player)) do
			if item.Name == name then
				return false
			end
		end
		local tool = Instance.new("Tool")
		tool.Name = name
		tool.RequiresHandle = false
		tool:SetAttribute(ITEM_ATTRIBUTE, true)
		tool.Parent = backpack
		return true
	end

	function world.removeItem(userId, name)
		local player = playerFor(userId)
		if player then
			for _, item in ipairs(ownedItems(player)) do
				if item.Name == name then
					item:Destroy()
					return true
				end
			end
		end
		return false
	end

	function world.doors()
		local list = {}
		for _, door in ipairs(CollectionService:GetTagged(CONFIG.doorTag)) do
			if door:IsA("BasePart") and door:IsDescendantOf(workspace) then
				table.insert(list, { name = door.Name, open = door:GetAttribute("PA_Open") == true })
			end
		end
		return list
	end

	function world.setDoor(name, open, autoClose)
		local door = findDoor(name)
		if not door then
			return false
		end
		local version = (doorVersions[door] or 0) + 1
		doorVersions[door] = version
		applyDoor(door, open)
		if open and autoClose > 0 then
			task.delay(autoClose, function()
				if doorVersions[door] == version and door.Parent then
					applyDoor(door, false)
				end
			end)
		end
		return true
	end

	if ReplicatedStorage:FindFirstChild(REMOTES_NAME) then
		warn("PrisonAdmin: server sudah berjalan. Pasang hanya satu Script server.")
		return
	end
	local remotes = Instance.new("Folder")
	remotes.Name = REMOTES_NAME
	local request = Instance.new("RemoteEvent")
	request.Name = "Request"
	request.Parent = remotes
	local response = Instance.new("RemoteEvent")
	response.Name = "Response"
	response.Parent = remotes
	remotes.Parent = ReplicatedStorage

	local logic = AdminLogic.new(CONFIG, world, os.clock)

	request.OnServerEvent:Connect(function(player, id, action, payload)
		if type(id) ~= "number" then
			return
		end
		local safe, ok, data = pcall(logic.handle, logic, player.UserId, action, payload)
		if not safe then
			warn("PrisonAdmin request failed: " .. tostring(ok))
			ok, data = false, "server_error"
		end
		response:FireClient(player, id, ok, data)
	end)

	Players.PlayerRemoving:Connect(function(player)
		logic:forget(player.UserId)
	end)
end

-- GERAKAN ------------------------------------------------------
local Movement = {}
Movement.__index = Movement

local MIN_INTERVAL = 0.25

local function disconnectAll(list)
	for index = #list, 1, -1 do
		list[index]:Disconnect()
		list[index] = nil
	end
end

function Movement.new(player, userInput, clock, onChanged)
	local self = setmetatable({
		player = player,
		clock = clock,
		onChanged = onChanged or function() end,
		enabled = false,
		lastJump = -math.huge,
		humanoid = nil,
		connections = {},
		characterConnections = {},
	}, Movement)
	table.insert(self.connections, userInput.JumpRequest:Connect(function()
		self:tryJump()
	end))
	table.insert(self.connections, player.CharacterAdded:Connect(function(character)
		self:bind(character)
	end))
	table.insert(self.connections, player.CharacterRemoving:Connect(function()
		self:unbind()
	end))
	if player.Character then
		task.spawn(function()
			self:bind(player.Character)
		end)
	end
	return self
end

function Movement:unbind()
	disconnectAll(self.characterConnections)
	self.humanoid = nil
	self.onChanged()
end

function Movement:bind(character)
	self:unbind()
	local humanoid = character:WaitForChild("Humanoid", 10)
	if self.destroyed or self.player.Character ~= character or not humanoid then
		return
	end
	self.humanoid = humanoid
	table.insert(self.characterConnections, humanoid.StateChanged:Connect(function(_, state)
		if state == Enum.HumanoidStateType.Jumping then
			self.lastJump = self.clock()
		end
		self.onChanged()
	end))
	table.insert(self.characterConnections, humanoid.Died:Connect(function()
		self:unbind()
	end))
	self.onChanged()
end

function Movement:tryJump()
	local humanoid = self.humanoid
	if not self.enabled or not humanoid or humanoid.Health <= 0 then
		return false
	end
	local state = humanoid:GetState()
	if state ~= Enum.HumanoidStateType.Freefall and state ~= Enum.HumanoidStateType.Jumping then
		return false
	end
	local strength = humanoid.JumpHeight
	if humanoid.UseJumpPower then
		strength = humanoid.JumpPower
	end
	if strength <= 0 or not humanoid:GetStateEnabled(Enum.HumanoidStateType.Jumping) then
		return false
	end
	local now = self.clock()
	if now - self.lastJump < MIN_INTERVAL then
		return false
	end
	self.lastJump = now
	humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
	return true
end

function Movement:setEnabled(enabled)
	self.enabled = enabled == true
	self.onChanged()
end

function Movement:describe()
	if not self.humanoid then
		return "No character"
	end
	local state = tostring(self.humanoid:GetState()):gsub("Enum%.HumanoidStateType%.", "")
	return state
end

function Movement:destroy()
	self.destroyed = true
	self.enabled = false
	self.onChanged = function() end
	self:unbind()
	disconnectAll(self.connections)
end

-- SCANNER ------------------------------------------------------
local SecurityScanner = {}

local EXPECTED = { Request = true, Response = true }

function SecurityScanner.scan(replicatedStorage, doors)
	local findings = {}
	for _, object in ipairs(replicatedStorage:GetDescendants()) do
		if object:IsA("RemoteEvent") or object:IsA("RemoteFunction") then
			local ours = object.Parent.Name == REMOTES_NAME and EXPECTED[object.Name]
			if not ours then
				table.insert(findings, "Review server validation: " .. object:GetFullName())
			end
		elseif object:IsA("ModuleScript") then
			table.insert(findings, "Client-readable module (no secrets): " .. object:GetFullName())
		end
	end
	for _, door in ipairs(doors) do
		if door:IsA("BasePart") and not door.Anchored then
			table.insert(findings, "Test door is not anchored: " .. door:GetFullName())
		end
	end
	return findings
end

-- CLIENT -------------------------------------------------------
local function startClient()
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local UserInputService = game:GetService("UserInputService")
	local TweenService = game:GetService("TweenService")
	local CollectionService = game:GetService("CollectionService")

	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")
	local previous = playerGui:FindFirstChild("PrisonAdminGui")
	if previous then
		previous:Destroy()
	end

	local DARK = Color3.fromRGB(24, 25, 29)
	local SIDE = Color3.fromRGB(33, 34, 40)
	local CARD = Color3.fromRGB(48, 50, 58)
	local RED = Color3.fromRGB(196, 43, 48)
	local WHITE = Color3.fromRGB(245, 245, 247)
	local GREEN = Color3.fromRGB(34, 120, 70)

	local connections = {}
	local closed = false
	local movement
	local serverStatus = "menghubungkan"
	local state = nil
	local requestEvent = nil
	local pending = {}
	local nextId = 0
	local scanResults = nil
	local animate, notifications = true, true
	local isOpen, minimized = false, false
	local currentPage = "Dashboard"
	local stateRows = {}
	local pages = {}
	local noticeVersion = 0

	local function make(class, properties, parent)
		local object = Instance.new(class)
		for key, value in pairs(properties) do
			object[key] = value
		end
		object.Parent = parent
		return object
	end

	local function round(object, radius)
		make("UICorner", { CornerRadius = UDim.new(0, radius or 8) }, object)
	end

	local function connect(signal, callback, list)
		table.insert(list or connections, signal:Connect(callback))
	end

	local function disconnectAll(list)
		for index = #list, 1, -1 do
			list[index]:Disconnect()
			list[index] = nil
		end
	end

	local gui = make("ScreenGui", {
		Name = "PrisonAdminGui", ResetOnSpawn = false, DisplayOrder = 50,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, playerGui)

	local notice = make("TextLabel", {
		Name = "Notice", Visible = false, ZIndex = 20,
		Size = UDim2.new(0.9, 0, 0, 46), Position = UDim2.new(0.05, 0, 1, -58),
		BackgroundColor3 = CARD, BorderSizePixel = 0, TextColor3 = WHITE,
		Font = Enum.Font.GothamMedium, TextSize = 14, TextWrapped = true, Text = "",
	}, gui)
	round(notice)

	local function notify(text, important)
		if closed or (not notifications and not important) then
			return
		end
		noticeVersion = noticeVersion + 1
		local version = noticeVersion
		notice.Text = text
		notice.Visible = true
		task.delay(4, function()
			if version == noticeVersion and not closed then
				notice.Visible = false
			end
		end)
	end

	-- Every button callback goes through this, so errors are visible.
	local function guard(callback)
		return function()
			local ok, problem = pcall(callback)
			if not ok then
				warn("PrisonAdmin: " .. tostring(problem))
				notify("Terjadi error. Lihat jendela Output.", true)
			end
		end
	end

	local function button(text, properties, parent, callback, list)
		local object = make("TextButton", {
			Text = text, TextColor3 = WHITE, BackgroundColor3 = CARD, BorderSizePixel = 0,
			Font = Enum.Font.GothamMedium, TextSize = 14, TextWrapped = true, Selectable = false,
		}, parent)
		for key, value in pairs(properties) do
			object[key] = value
		end
		round(object)
		connect(object.Activated, guard(callback), list)
		return object
	end

	-- Window ---------------------------------------------------
	local window = make("Frame", {
		Name = "Window", Visible = false, Active = true, ClipsDescendants = true,
		BackgroundColor3 = DARK, BorderSizePixel = 0,
		Size = UDim2.fromOffset(540, 360), Position = UDim2.fromOffset(80, 40),
	}, gui)
	round(window, 12)
	local titleBar = make("Frame", {
		Name = "TitleBar", Active = true, BackgroundColor3 = RED, BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 46),
	}, window)
	make("TextLabel", {
		Text = "PRISON ADMIN", BackgroundTransparency = 1, TextColor3 = WHITE,
		Font = Enum.Font.GothamBold, TextSize = 17, TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.new(1, -110, 1, 0), Position = UDim2.fromOffset(14, 0),
	}, titleBar)
	local sidebar = make("ScrollingFrame", {
		Name = "Sidebar", BackgroundColor3 = SIDE, BorderSizePixel = 0, ScrollBarThickness = 3,
		Position = UDim2.fromOffset(0, 46), Size = UDim2.new(0, 136, 1, -46),
		CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, window)
	make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, sidebar)
	local content = make("Frame", {
		Name = "Content", BackgroundTransparency = 1,
		Position = UDim2.fromOffset(144, 52), Size = UDim2.new(1, -150, 1, -58),
	}, window)

	-- Floating shield icon -------------------------------------
	local icon = make("TextButton", {
		Name = "FloatingIcon", Text = "", ZIndex = 10, Selectable = false,
		Size = UDim2.fromOffset(58, 58), Position = UDim2.fromOffset(12, 110),
		BackgroundColor3 = RED, BorderSizePixel = 0,
	}, gui)
	round(icon, 29)
	make("UIStroke", { Color = WHITE, Thickness = 2 }, icon)
	local function shape(x, y, width, height, color, rotation, layer)
		return make("Frame", {
			Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(width, height),
			BackgroundColor3 = color, BorderSizePixel = 0, Rotation = rotation or 0, ZIndex = layer,
		}, icon)
	end
	shape(20, 24, 18, 18, WHITE, 45, 11)
	round(shape(17, 13, 24, 21, WHITE, 0, 11), 4)
	shape(27, 18, 4, 21, RED, 0, 12)
	shape(21, 24, 16, 4, RED, 0, 12)

	-- Layout, dragging, open and close -------------------------
	local width, height = 540, 360
	local windowWanted = nil
	local iconWanted = { x = 12, y = 110 }
	local tween = nil

	local function screen()
		local size = gui.AbsoluteSize
		if size and size.X > 100 and size.Y > 100 then
			return size.X, size.Y
		end
		return 800, 450
	end

	local function clamp(value, low, high)
		return math.max(low, math.min(value, math.max(low, high)))
	end

	local function placeIcon()
		local w, h = screen()
		icon.Position = UDim2.fromOffset(clamp(iconWanted.x, 0, w - 58), clamp(iconWanted.y, 0, h - 58))
	end

	local function placeWindow()
		local w, h = screen()
		local wanted = windowWanted or { x = (w - width) / 2, y = (h - height) / 2 }
		local shown = minimized and 46 or height
		window.Position = UDim2.fromOffset(clamp(wanted.x, 0, w - width), clamp(wanted.y, 0, h - shown))
	end

	local function resize(smooth)
		local w, h = screen()
		width = math.floor(math.min(540, w - 16))
		height = math.floor(math.min(360, h - 16))
		local side = width >= 440 and 136 or 104
		sidebar.Size = UDim2.new(0, side, 1, -46)
		content.Position = UDim2.fromOffset(side + 8, 52)
		content.Size = UDim2.new(1, -(side + 14), 1, -58)
		local goal = UDim2.fromOffset(width, minimized and 46 or height)
		if tween then
			tween:Cancel()
			tween = nil
		end
		if smooth and animate then
			tween = TweenService:Create(window, TweenInfo.new(0.18), { Size = goal })
			tween:Play()
		else
			window.Size = goal
		end
		placeWindow()
		placeIcon()
	end

	local function setOpen(open)
		isOpen = open
		if open then
			minimized = false
			resize(false)
		end
		window.Visible = open
	end

	local minimizeButton
	minimizeButton = button("-", {
		Name = "Minimize", Size = UDim2.fromOffset(40, 36), Position = UDim2.new(1, -90, 0, 5),
	}, titleBar, function()
		minimized = not minimized
		minimizeButton.Text = minimized and "+" or "-"
		resize(true)
	end)
	button("X", {
		Name = "Close", Size = UDim2.fromOffset(40, 36), Position = UDim2.new(1, -45, 0, 5),
	}, titleBar, function()
		setOpen(false)
	end)

	local function draggable(handle, target, onMove)
		local active, origin, startX, startY, moved
		connect(handle.InputBegan, function(input)
			local kind = input.UserInputType
			if kind == Enum.UserInputType.Touch or kind == Enum.UserInputType.MouseButton1 then
				active, moved = input, false
				origin = { x = input.Position.X, y = input.Position.Y }
				startX, startY = target.Position.X.Offset, target.Position.Y.Offset
			end
		end)
		connect(UserInputService.InputChanged, function(input)
			if not active then
				return
			end
			local mouse = active.UserInputType == Enum.UserInputType.MouseButton1
				and input.UserInputType == Enum.UserInputType.MouseMovement
			if input ~= active and not mouse then
				return
			end
			local dx, dy = input.Position.X - origin.x, input.Position.Y - origin.y
			if math.abs(dx) + math.abs(dy) > 8 then
				moved = true
			end
			if moved then
				onMove(startX + dx, startY + dy)
			end
		end)
		connect(UserInputService.InputEnded, function(input)
			if active and (input == active or input.UserInputType == Enum.UserInputType.MouseButton1) then
				active = nil
			end
		end)
		return function()
			local result = moved
			moved = false
			return result
		end
	end

	local iconWasDragged = draggable(icon, icon, function(x, y)
		iconWanted = { x = x, y = y }
		placeIcon()
		iconWanted = { x = icon.Position.X.Offset, y = icon.Position.Y.Offset }
	end)
	draggable(titleBar, window, function(x, y)
		windowWanted = { x = x, y = y }
		placeWindow()
		windowWanted = { x = window.Position.X.Offset, y = window.Position.Y.Offset }
	end)
	connect(icon.Activated, guard(function()
		if not iconWasDragged() then
			setOpen(not isOpen)
		end
	end))
	connect(gui:GetPropertyChangedSignal("AbsoluteSize"), function()
		resize(false)
	end)

	-- Pages ----------------------------------------------------
	local PAGE_NAMES = { "Dashboard", "Admin Settings", "Team Management",
		"Movement Settings", "Security Scanner", "About" }
	local render

	local function select(name)
		currentPage = name
		for key, page in pairs(pages) do
			page.frame.Visible = key == name
			page.tab.BackgroundColor3 = key == name and RED or CARD
		end
	end

	for index, name in ipairs(PAGE_NAMES) do
		local frame = make("ScrollingFrame", {
			Name = name, Visible = false, BackgroundTransparency = 1, BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 1, 0), ScrollBarThickness = 4,
			CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		}, content)
		make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, frame)
		local tab = button(name, {
			Name = "Tab " .. name, Size = UDim2.new(1, -6, 0, 40), LayoutOrder = index, TextSize = 12,
		}, sidebar, function()
			select(name)
		end)
		pages[name] = { frame = frame, tab = tab, rows = {}, connections = {} }
	end

	local function row(pageName, text, callback, color)
		local page = pages[pageName]
		local properties = {
			Size = UDim2.new(1, -8, 0, callback and 40 or 38), LayoutOrder = #page.rows + 1,
		}
		local object
		if callback then
			properties.BackgroundColor3 = color or CARD
			object = button(text, properties, page.frame, callback, page.connections)
		else
			object = make("TextLabel", {
				Text = text, TextColor3 = WHITE, BackgroundTransparency = 1, TextWrapped = true,
				Font = Enum.Font.Gotham, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left,
				Size = properties.Size, LayoutOrder = properties.LayoutOrder,
				AutomaticSize = Enum.AutomaticSize.Y,
			}, page.frame)
		end
		table.insert(page.rows, object)
		return object
	end

	local function clearPages()
		stateRows = {}
		for _, page in pairs(pages) do
			disconnectAll(page.connections)
			for index = #page.rows, 1, -1 do
				page.rows[index]:Destroy()
				page.rows[index] = nil
			end
		end
	end

	-- Server communication -------------------------------------
	local ERRORS = {
		not_authorized = "Tidak diizinkan: kamu bukan admin.",
		rate_limited = "Terlalu cepat. Tunggu sebentar.",
		rejected = "Server menolak: target tidak tersedia atau sudah diterapkan.",
		invalid_request = "Permintaan tidak valid.",
		server_error = "Error di server. Lihat Output.",
	}

	local function request(action, payload)
		if not requestEvent then
			notify("Fitur belum tersedia: Script server belum terhubung.", true)
			return
		end
		nextId = nextId + 1
		local id = nextId
		pending[id] = action
		requestEvent:FireServer(id, action, payload or {})
		task.delay(8, function()
			if pending[id] and not closed then
				pending[id] = nil
				notify("Server tidak merespons: " .. action, true)
			end
		end)
	end

	local function isAdmin()
		return state ~= nil and state.isAdmin == true
	end

	local function localMode()
		if serverStatus ~= "tidak terpasang" then
			return false
		end
		if RunService:IsStudio() then
			return true
		end
		if not CONFIG.standaloneMode then
			return false
		end
		local id = player.UserId
		if game.CreatorType == Enum.CreatorType.User and game.CreatorId == id then
			return true
		end
		for _, adminId in ipairs(CONFIG.adminUserIds) do
			if adminId == id then
				return true
			end
		end
		return false
	end

	local function toggleJump()
		if requestEvent then
			if isAdmin() then
				request("setInfiniteJump", { enabled = not movement.enabled })
			else
				notify("Tidak diizinkan: kamu bukan admin.", true)
			end
		elseif localMode() then
			movement:setEnabled(not movement.enabled)
			render()
		else
			notify("Belum tersedia: akunmu bukan pemilik/admin untuk mode lokal, atau standaloneMode mati.", true)
		end
	end

	local function updateStateRows()
		if movement then
			for _, object in ipairs(stateRows) do
				object.Text = "Status karakter: " .. movement:describe()
			end
		end
	end

	render = function()
		if closed then
			return
		end
		clearPages()
		local permission = "belum diketahui"
		if state then
			permission = state.isAdmin and "admin" or "bukan admin"
		elseif localMode() then
			permission = "mode lokal (tanpa server)"
		end
		local team = player.Team and player.Team.Name or "Tidak ada"
		local jumpText = movement.enabled and "Infinite Jump: ON" or "Infinite Jump: OFF"
		local jumpColor = movement.enabled and GREEN or CARD

		row("Dashboard", "Server: " .. serverStatus)
		row("Dashboard", "Izin: " .. permission)
		row("Dashboard", "Tim: " .. team)
		table.insert(stateRows, row("Dashboard", ""))
		row("Dashboard", jumpText, toggleJump, jumpColor)
		row("Dashboard", "Muat ulang data", function()
			request("getState")
		end)

		row("Admin Settings", "Notifikasi biasa: " .. (notifications and "ON" or "OFF"), function()
			notifications = not notifications
			render()
		end)
		row("Admin Settings", "Animasi: " .. (animate and "ON" or "OFF"), function()
			animate = not animate
			render()
		end)
		local seconds = isAdmin() and state.autoClose or 0
		row("Admin Settings", "Pintu tutup otomatis: " .. tostring(seconds) .. " detik", function()
			request("setAutoClose", { seconds = seconds == 0 and 5 or 0 })
		end)
		local owned = {}
		if isAdmin() then
			for _, name in ipairs(state.inventory) do
				owned[name] = true
			end
		end
		for _, name in ipairs(CONFIG.items) do
			local has = owned[name]
			row("Admin Settings", (has and "Hapus " or "Beri ") .. name, function()
				request(has and "removeItem" or "giveItem", { item = name })
			end)
		end
		if isAdmin() and #state.doors > 0 then
			for _, door in ipairs(state.doors) do
				row("Admin Settings", (door.open and "Tutup pintu " or "Buka pintu ") .. door.name, function()
					request("setDoor", { door = door.name, open = not door.open })
				end)
			end
		else
			row("Admin Settings", "Kontrol pintu", function()
				notify("Belum tersedia: butuh server, izin admin, dan Part bertag " .. CONFIG.doorTag, true)
			end)
		end
		if isAdmin() then
			row("Admin Settings", "Admin online: " .. table.concat(state.admins, ", "))
			row("Admin Settings", "Log (terbaru di atas):")
			for _, line in ipairs(state.logs) do
				row("Admin Settings", line)
			end
		end

		row("Team Management", "Tim saat ini: " .. team)
		local teams = CONFIG.teams
		if isAdmin() then
			teams = state.teams
		end
		if #teams == 0 then
			row("Team Management", "Belum ada tim yang dikonfigurasi di layanan Teams.")
		end
		for _, name in ipairs(teams) do
			row("Team Management", "Gabung " .. name, function()
				request("changeTeam", { team = name })
			end)
		end

		row("Movement Settings", jumpText, toggleJump, jumpColor)
		table.insert(stateRows, row("Movement Settings", ""))
		row("Movement Settings", "Reset pengaturan gerakan", function()
			if requestEvent then
				request("resetMovement")
			else
				movement:setEnabled(false)
				render()
				notify("Infinite Jump dimatikan.")
			end
		end)

		row("Security Scanner", "Pemeriksaan terbatas, hanya membaca objek yang terlihat client.")
		row("Security Scanner", "Jalankan scan", function()
			scanResults = SecurityScanner.scan(ReplicatedStorage, CollectionService:GetTagged(CONFIG.doorTag))
			render()
			notify("Scan selesai: " .. tostring(#scanResults) .. " temuan.")
		end)
		if scanResults then
			if #scanResults == 0 then
				row("Security Scanner", "Tidak ada temuan. Ini bukan bukti game aman.")
			end
			for _, finding in ipairs(scanResults) do
				row("Security Scanner", finding)
			end
		end

		row("About", "Prison Admin V2, versi " .. VERSION)
		row("About", "Untuk experience Roblox milik sendiri. Izin admin diperiksa di server.")
		row("About", "Ketuk ikon perisai untuk membuka atau menyembunyikan menu.")
		row("About", "Sembunyikan menu", function()
			setOpen(false)
		end)
		updateStateRows()
	end

	local function shutdown()
		if closed then
			return
		end
		closed = true
		pending = {}
		if tween then
			tween:Cancel()
		end
		movement:destroy()
		for _, page in pairs(pages) do
			disconnectAll(page.connections)
		end
		disconnectAll(connections)
		gui:Destroy()
	end

	movement = Movement.new(player, UserInputService, os.clock, updateStateRows)
	connect(script.Destroying, shutdown)
	connect(player:GetPropertyChangedSignal("Team"), function()
		render()
	end)
	connect(player:GetAttributeChangedSignal(JUMP_ATTRIBUTE), function()
		movement:setEnabled(player:GetAttribute(JUMP_ATTRIBUTE) == true)
		render()
	end)

	resize(false)
	render()
	select(currentPage)
	setOpen(true)

	-- The GUI is already visible; connect to the server without blocking it.
	task.spawn(function()
		local remotes = ReplicatedStorage:WaitForChild(REMOTES_NAME, 10)
		if closed then
			return
		end
		local outgoing = remotes and remotes:WaitForChild("Request", 5)
		local incoming = remotes and remotes:WaitForChild("Response", 5)
		if closed then
			return
		end
		if not outgoing or not incoming then
			serverStatus = "tidak terpasang"
			render()
			notify("Script server tidak ditemukan. Fitur admin belum tersedia.", true)
			return
		end
		connect(incoming.OnClientEvent, function(id, ok, data)
			local action = pending[id]
			if not action then
				return
			end
			pending[id] = nil
			if ok then
				state = data
				movement:setEnabled(player:GetAttribute(JUMP_ATTRIBUTE) == true)
				render()
				if action ~= "getState" then
					notify("Berhasil: " .. action)
				end
			else
				notify(ERRORS[data] or ("Gagal: " .. tostring(data)), true)
			end
		end)
		requestEvent = outgoing
		serverStatus = "terhubung"
		render()
		request("getState")
	end)
end

-- START --------------------------------------------------------
local ok, problem = pcall(function()
	if RunService:IsServer() then
		startServer()
	else
		startClient()
	end
end)
if not ok then
	warn("PrisonAdmin gagal dijalankan: " .. tostring(problem))
end
