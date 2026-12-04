-- Authoritative server. Place in ServerScriptService beside AdminLogic and AdminConfig.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local StarterPlayer = game:GetService("StarterPlayer")
local Teams = game:GetService("Teams")

local Config = require(script.Parent:WaitForChild("AdminConfig"))
local AdminLogic = require(script.Parent:WaitForChild("AdminLogic"))

local JUMP_ATTRIBUTE = "PA_InfiniteJump"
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
	for _, door in ipairs(CollectionService:GetTagged(Config.doorTag)) do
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
	for _, name in ipairs(Config.teams) do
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
	for _, door in ipairs(CollectionService:GetTagged(Config.doorTag)) do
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

local remotes = Instance.new("Folder")
remotes.Name = "PrisonAdminRemotes"
local request = Instance.new("RemoteEvent")
request.Name = "Request"
request.Parent = remotes
local response = Instance.new("RemoteEvent")
response.Name = "Response"
response.Parent = remotes
remotes.Parent = ReplicatedStorage

local logic = AdminLogic.new(Config, world, os.clock)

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
