-- Permission checks, input validation, rate limiting and logging.
-- Has no Roblox dependencies, so it can be tested outside Studio.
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

return AdminLogic
