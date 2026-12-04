-- Run from the project root:  lua tests/run.lua   (or: texlua tests/run.lua)
package.path = "./tests/?.lua;" .. package.path
local Mock = require("mock_roblox")
Mock.install()
local load_ = loadfile

local passed, failed = 0, 0
local function test(name, fn)
	local ok, err = pcall(fn)
	if ok then
		passed = passed + 1
	else
		failed = failed + 1
		print("FAIL " .. name .. ": " .. tostring(err))
	end
end
local function eq(actual, expected)
	if actual ~= expected then
		error("expected " .. tostring(expected) .. ", got " .. tostring(actual), 2)
	end
end

local FILES = {
	"src/AdminPanel.client.lua", "src/Movement.lua", "src/UI.lua", "src/TeamManagement.lua",
	"src/SecurityScanner.lua", "server/AdminService.server.lua", "server/AdminLogic.lua",
	"server/AdminConfig.lua",
}
for _, path in ipairs(FILES) do
	test("parses " .. path, function()
		assert(load_(path))
	end)
end

local AdminLogic = dofile("server/AdminLogic.lua")
local Movement = dofile("src/Movement.lua")

local function fixture()
	local calls = {}
	local world = {
		isStudio = function() return false end,
		isCreator = function(id) return id == 1 end,
		players = function() return { { userId = 1, name = "Owner" }, { userId = 2, name = "Guest" } } end,
		teams = function() return { "Guards" } end,
		currentTeam = function() return "None" end,
		getInfiniteJump = function() return false end,
		inventory = function() return {} end,
		doors = function() return {} end,
	}
	for _, name in ipairs({ "setInfiniteJump", "resetMovement", "setTeam", "giveItem", "removeItem", "setDoor" }) do
		world[name] = function()
			calls[#calls + 1] = name
			return true
		end
	end
	local config = dofile("server/AdminConfig.lua")
	local logic = AdminLogic.new(config, world, function() return Mock.now end)
	return logic, calls, config, world
end

test("non-admin cannot run privileged actions", function()
	local logic, calls = fixture()
	for _, case in ipairs({
		{ "setInfiniteJump", { enabled = true } }, { "resetMovement", {} },
		{ "changeTeam", { team = "Guards" } }, { "giveItem", { item = "TestKeycard" } },
		{ "removeItem", { item = "TestKeycard" } }, { "setDoor", { door = "A", open = true } },
		{ "setAutoClose", { seconds = 5 } },
	}) do
		local ok, why = logic:handle(2, case[1], case[2])
		eq(ok, false)
		eq(why, "not_authorized")
		Mock.now = Mock.now + 1
	end
	eq(#calls, 0)
end)

test("non-admin state leaks nothing", function()
	local logic = fixture()
	local ok, data = logic:handle(2, "getState", {})
	eq(ok, true)
	eq(data.isAdmin, false)
	eq(data.logs, nil)
	eq(data.admins, nil)
end)

test("spoofed admin fields are rejected", function()
	local logic, calls = fixture()
	local ok, why = logic:handle(2, "giveItem", { item = "TestKeycard", isAdmin = true })
	eq(ok, false)
	eq(why, "invalid_request")
	eq(#calls, 0)
end)

test("malformed and out-of-range input", function()
	local logic, calls = fixture()
	for _, case in ipairs({
		{ 5, {} }, { "nope", {} }, { "getState", "x" }, { "setInfiniteJump", { enabled = "yes" } },
		{ "setAutoClose", { seconds = 0 / 0 } }, { "setAutoClose", { seconds = math.huge } },
		{ "setAutoClose", { seconds = 61 } }, { "giveItem", { item = "Rifle" } },
		{ "changeTeam", { team = string.rep("a", 51) } },
	}) do
		eq(logic:handle(1, case[1], case[2]), false)
		Mock.now = Mock.now + 1
	end
	eq(#calls, 0)
end)

test("admin allowed, allowlist works, Studio flag limited to Studio", function()
	local logic, calls, config, world = fixture()
	eq(logic:handle(1, "giveItem", { item = "TestKeycard" }), true)
	eq(calls[1], "giveItem")
	eq(logic:isAdmin(2), false)
	config.adminUserIds = { 2 }
	eq(logic:isAdmin(2), true)
	config.adminUserIds, config.studioEveryoneIsAdmin = {}, true
	eq(logic:isAdmin(2), false)
	world.isStudio = function() return true end
	eq(logic:isAdmin(2), true)
end)

test("rate limit and bounded logs", function()
	local logic, _, config = fixture()
	for _ = 1, config.rateBurst do
		eq(logic:handle(1, "getState", {}), true)
	end
	local _, why = logic:handle(1, "getState", {})
	eq(why, "rate_limited")
	for _ = 1, 300 do
		Mock.now = Mock.now + 1
		logic:handle(2, "resetMovement", {})
	end
	eq(#logic.logs, config.maxLogs)
end)

local function movementFixture()
	local player = Mock.instance("Player")
	player.Character = Mock.character()
	local input = Mock.instance("UserInputService")
	local m = Movement.new(player, input, function() return Mock.now end)
	return m, player, input
end

test("infinite jump conditions", function()
	local m, _, input = movementFixture()
	local h = m.humanoid
	Mock.now = 100
	input.JumpRequest:Fire()
	eq(h.jumps, 0) -- off
	m:setEnabled(true)
	input.JumpRequest:Fire()
	eq(h.jumps, 1)
	input.JumpRequest:Fire()
	eq(h.jumps, 1) -- debounced
	Mock.now = 101
	h.state = "Running"
	eq(m:tryJump(), false)
	h.state, h.JumpPower = "Freefall", 0
	eq(m:tryJump(), false)
	h.JumpPower, h.Health = 50, 0
	eq(m:tryJump(), false)
	h.Health = 100
	h.StateChanged:Fire("Running", "Jumping") -- a ground jump just began
	eq(m:tryJump(), false)
	m:destroy()
end)

test("respawn does not accumulate connections; destroy releases all", function()
	local before = Mock.live
	local m, player = movementFixture()
	m:setEnabled(true)
	local bound = Mock.live
	for _ = 1, 25 do
		player.CharacterRemoving:Fire()
		eq(m.humanoid, nil)
		player.Character = Mock.character()
		player.CharacterAdded:Fire(player.Character)
		eq(Mock.live, bound)
	end
	Mock.now = Mock.now + 10
	eq(m:tryJump(), true)
	m.humanoid.Died:Fire()
	eq(m.humanoid, nil)
	m:destroy()
	eq(Mock.live, before)
end)

-- End to end: real client and server scripts against the mock.
local function boot(isOwner)
	Mock.delayed = {}
	local services = {}
	for _, name in ipairs({ "Players", "ReplicatedStorage", "CollectionService", "RunService",
		"StarterPlayer", "Teams", "UserInputService", "TweenService" }) do
		services[name] = Mock.instance(name)
	end
	local player = Mock.instance("Player", "Dev")
	player.UserId = isOwner and 1 or 2
	player.Character = Mock.character()
	Mock.instance("PlayerGui").Parent = player
	Mock.instance("Backpack").Parent = player
	services.Players.LocalPlayer = player
	function services.Players:GetPlayerByUserId() return player end
	function services.Players:GetPlayers() return { player } end
	local team = Mock.instance("Team", "Guards")
	function services.Teams:GetTeams() return { team } end
	function services.RunService:IsStudio() return true end
	local workspace_ = Mock.instance("Workspace")
	workspace_.CurrentCamera = Mock.instance("Camera")
	workspace_.CurrentCamera.ViewportSize = { X = 800, Y = 400 }
	local door = Mock.instance("BasePart", "DoorA")
	door.Transparency, door.CanCollide, door.Anchored = 0, true, true
	door.Parent = workspace_
	function services.CollectionService:GetTagged() return { door } end
	function services.TweenService:Create(object, _, goal)
		return { Play = function() for k, v in pairs(goal) do object[k] = v end end, Cancel = function() end }
	end
	_G.workspace = workspace_
	_G.game = { CreatorType = "User", CreatorId = 1, GetService = function(_, n) return services[n] end }

	local originalNew = Instance.new
	Instance.new = function(class)
		local object = originalNew(class)
		if class == "RemoteEvent" then
			getmetatable(object).__index.FireServer = function(_, ...) object.OnServerEvent:Fire(player, ...) end
			getmetatable(object).__index.FireClient = function(_, _, ...) object.OnClientEvent:Fire(...) end
		end
		return object
	end

	local function run(path, folder)
		local script_ = Mock.instance("Script")
		script_.Parent = folder
		local env = setmetatable({
			script = script_,
			require = function(module) return dofile(module.path) end,
		}, { __index = _G })
		assert(load_(path, "t", env))()
		return script_
	end
	local function folder(dir, names)
		local f = Mock.instance("Folder")
		for _, name in ipairs(names) do
			local module = Mock.instance("ModuleScript", name)
			module.path = dir .. "/" .. name .. ".lua"
			module.Parent = f
		end
		return f
	end
	run("server/AdminService.server.lua", folder("server", { "AdminConfig", "AdminLogic" }))
	local before = Mock.live
	local client = run("src/AdminPanel.client.lua",
		folder("src", { "Movement", "UI", "TeamManagement", "SecurityScanner" }))
	Instance.new = originalNew
	local gui = player:FindFirstChild("PlayerGui"):FindFirstChild("PrisonAdminGui")
	local function find(text, root)
		for _, object in ipairs((root or gui):GetDescendants()) do
			if object.Text == text then
				return object
			end
		end
	end
	local function tap(text)
		Mock.now = Mock.now + 2
		assert(find(text), "missing control: " .. text).Activated:Fire()
	end
	return { player = player, gui = gui, find = find, tap = tap, door = door, team = team,
		client = client, before = before, services = services }
end

test("UI flow for an admin", function()
	local g = boot(true)
	g.tap("Infinite Jump: OFF")
	eq(g.player:GetAttribute("PA_InfiniteJump"), true)
	assert(g.find("Infinite Jump: ON"))
	g.tap("Reset movement settings")
	eq(g.player:GetAttribute("PA_InfiniteJump"), false)
	g.tap("Join Guards")
	eq(g.player.Team, g.team)
	g.tap("Give TestKeycard")
	assert(g.player:FindFirstChildOfClass("Backpack"):FindFirstChild("TestKeycard"))
	g.tap("Remove TestKeycard")
	eq(g.player:FindFirstChildOfClass("Backpack"):FindFirstChild("TestKeycard"), nil)
	g.tap("Open DoorA")
	eq(g.door.CanCollide, false)
	g.tap("Close DoorA")
	eq(g.door.CanCollide, true)
	eq(g.door.Transparency, 0)
	g.tap("Run security scan")
	assert(g.find("No findings from these limited checks."))
	g.tap("World")
	eq(g.gui:FindFirstChild("Window"):FindFirstChild("World").Visible, true)
end)

test("minimize, drag, close and cleanup", function()
	local g = boot(true)
	local window = g.gui:FindFirstChild("Window")
	g.tap("-")
	eq(window.Size.Y.Offset, 44)
	g.tap("+")
	eq(window.Size.Y.Offset, 340)
	local touch = { UserInputType = "Touch", Position = { X = 0, Y = 0 } }
	window:FindFirstChild("TitleBar").InputBegan:Fire(touch)
	touch.Position = { X = 5000, Y = 5000 }
	g.services.UserInputService.InputChanged:Fire(touch)
	assert(window.Position.X.Offset <= 800 and window.Position.Y.Offset <= 400)
	g.services.UserInputService.InputEnded:Fire(touch)
	g.tap("X")
	eq(g.gui.destroyed, true)
	eq(Mock.live, g.before)
end)

test("repeated re-rendering does not leak", function()
	local g = boot(true)
	g.tap("Refresh")
	local count = Mock.live
	for _ = 1, 10 do
		g.tap("Refresh inventory")
	end
	-- Log rows are labels, so connection count must stay flat.
	eq(Mock.live, count)
	g.client.Destroying:Fire()
	eq(Mock.live, g.before)
end)

test("UI for a non-admin exposes no controls", function()
	local g = boot(false)
	assert(g.find("Not authorized."))
	eq(g.find("Give TestKeycard"), nil)
end)

print(passed .. " passed, " .. failed .. " failed")
os.exit(failed == 0 and 0 or 1)
