-- Minimal Roblox stand-in. It checks our logic, not real engine behavior.
local Mock = { live = 0, delayed = {}, now = 0 }

local function signal()
	local s = { handlers = {} }
	function s:Connect(fn)
		local connection = { Connected = true }
		s.handlers[connection] = fn
		Mock.live = Mock.live + 1
		function connection:Disconnect()
			if connection.Connected then
				connection.Connected = false
				s.handlers[connection] = nil
				Mock.live = Mock.live - 1
			end
		end
		return connection
	end
	function s:Fire(...)
		local list = {}
		for _, fn in pairs(s.handlers) do
			list[#list + 1] = fn
		end
		for _, fn in ipairs(list) do
			fn(...)
		end
	end
	return s
end
Mock.signal = signal

local SIGNALS = { "Activated", "InputBegan", "InputChanged", "InputEnded", "JumpRequest",
	"CharacterAdded", "CharacterRemoving", "StateChanged", "Died", "Destroying",
	"PlayerRemoving", "OnServerEvent", "OnClientEvent" }
local PARENTS = { Tool = true, BasePart = true }

function Mock.instance(class, name)
	local data = { ClassName = class, Name = name or class }
	local children, attributes, changed = {}, {}, {}
	for _, key in ipairs(SIGNALS) do
		data[key] = signal()
	end
	local object = setmetatable({}, {
		__index = data,
		__newindex = function(self, key, value)
			if key == "Parent" then
				local old = data.Parent
				if old then
					for i, child in ipairs(old:GetChildren()) do
						if child == self then
							table.remove(old._children, i)
							break
						end
					end
				end
				if value then
					table.insert(value._children, self)
				end
			end
			data[key] = value
		end,
	})
	data._children = children
	function data:GetChildren()
		local copy = {}
		for i, child in ipairs(children) do
			copy[i] = child
		end
		return copy
	end
	function data:GetDescendants()
		local list = {}
		for _, child in ipairs(children) do
			list[#list + 1] = child
			for _, deeper in ipairs(child:GetDescendants()) do
				list[#list + 1] = deeper
			end
		end
		return list
	end
	function data:FindFirstChild(wanted)
		for _, child in ipairs(children) do
			if child.Name == wanted then
				return child
			end
		end
	end
	data.WaitForChild = data.FindFirstChild
	function data:FindFirstChildOfClass(wanted)
		for _, child in ipairs(children) do
			if child.ClassName == wanted then
				return child
			end
		end
	end
	function data:IsA(wanted)
		return data.ClassName == wanted
	end
	function data:IsDescendantOf(ancestor)
		local current = data.Parent
		while current do
			if current == ancestor then
				return true
			end
			current = current.Parent
		end
		return false
	end
	function data:GetFullName()
		return data.Name
	end
	function data:Destroy()
		for _, child in ipairs(data:GetChildren()) do
			child:Destroy()
		end
		object.Parent = nil
		data.destroyed = true
	end
	function data:GetAttribute(key)
		return attributes[key]
	end
	function data:GetAttributeChangedSignal(key)
		changed[key] = changed[key] or signal()
		return changed[key]
	end
	function data:SetAttribute(key, value)
		if attributes[key] ~= value then
			attributes[key] = value
			if changed[key] then
				changed[key]:Fire()
			end
		end
	end
	function data:GetPropertyChangedSignal(key)
		changed["prop" .. key] = changed["prop" .. key] or signal()
		return changed["prop" .. key]
	end
	return object
end

function Mock.humanoid()
	local h = Mock.instance("Humanoid")
	h.Health, h.JumpPower, h.JumpHeight, h.UseJumpPower, h.WalkSpeed = 100, 50, 7.2, true, 16
	h.state, h.jumps = "Freefall", 0
	function h:GetState() return h.state end
	function h:GetStateEnabled() return true end
	function h:ChangeState(state) h.state, h.jumps = state, h.jumps + 1 end
	return h
end

function Mock.character()
	local character = Mock.instance("Model")
	Mock.humanoid().Parent = character
	return character
end

local function udim(scale, offset)
	return { Scale = scale or 0, Offset = offset or 0 }
end

function Mock.install()
	_G.Enum = setmetatable({}, { __index = function(root, group)
		local values = setmetatable({}, { __index = function(t, key)
			t[key] = key
			return key
		end })
		root[group] = values
		return values
	end })
	_G.UDim = { new = udim }
	_G.UDim2 = {
		new = function(a, b, c, d) return { X = udim(a, b), Y = udim(c, d) } end,
		fromOffset = function(x, y) return { X = udim(0, x), Y = udim(0, y) } end,
	}
	_G.Color3 = { fromRGB = function(r, g, b) return { r, g, b } end }
	_G.TweenInfo = { new = function() return {} end }
	_G.Instance = { new = function(class) return Mock.instance(class) end }
	_G.task = {
		spawn = function(fn) fn() end,
		delay = function(_, fn) table.insert(Mock.delayed, fn) end,
	}
	_G.warn = print
end

return Mock
