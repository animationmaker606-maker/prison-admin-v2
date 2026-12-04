-- Infinite Jump controller. Uses JumpRequest, so it covers touch, keyboard and gamepad.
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

return Movement
