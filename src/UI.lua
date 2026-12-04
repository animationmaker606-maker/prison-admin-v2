-- Small UI toolkit: draggable window, tabs, rows, status line, cleanup.
local UI = {}
UI.__index = UI

local BACKGROUND = Color3.fromRGB(28, 28, 31)
local SURFACE = Color3.fromRGB(45, 45, 50)
local ACCENT = Color3.fromRGB(196, 43, 48)
local TEXT = Color3.fromRGB(240, 240, 242)
local STATUS = {
	ok = Color3.fromRGB(80, 200, 120),
	error = Color3.fromRGB(255, 105, 105),
	info = Color3.fromRGB(180, 180, 186),
}
local WIDTH, HEIGHT, BAR = 320, 340, 44

local function make(class, properties, parent)
	local object = Instance.new(class)
	for key, value in pairs(properties) do
		object[key] = value
	end
	object.Parent = parent
	return object
end

local function round(object)
	make("UICorner", { CornerRadius = UDim.new(0, 8) }, object)
end

local function disconnectAll(list)
	for index = #list, 1, -1 do
		list[index]:Disconnect()
		list[index] = nil
	end
end

local function button(text, properties, parent)
	local object = make("TextButton", {
		Text = text,
		TextColor3 = TEXT,
		BackgroundColor3 = SURFACE,
		BorderSizePixel = 0,
		Font = Enum.Font.GothamMedium,
		TextSize = 14,
		Selectable = false,
	}, parent)
	for key, value in pairs(properties) do
		object[key] = value
	end
	round(object)
	return object
end

local function label(text, properties, parent)
	local object = make("TextLabel", {
		Text = text,
		TextColor3 = TEXT,
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		TextSize = 13,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, parent)
	for key, value in pairs(properties) do
		object[key] = value
	end
	return object
end

function UI.new(playerGui, services, onClose)
	local self = setmetatable({
		services = services,
		connections = {},
		pages = {},
		tabCount = 0,
		minimized = false,
		animate = true,
	}, UI)

	self.gui = make("ScreenGui", { Name = "PrisonAdminGui", ResetOnSpawn = false }, playerGui)
	self.window = make("Frame", {
		Name = "Window",
		Size = UDim2.fromOffset(WIDTH, HEIGHT),
		Position = UDim2.fromOffset(12, 12),
		BackgroundColor3 = BACKGROUND,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Active = true,
	}, self.gui)
	round(self.window)
	self.scale = make("UIScale", { Scale = 1 }, self.window)

	local bar = make("Frame", {
		Name = "TitleBar",
		Size = UDim2.new(1, 0, 0, BAR),
		BackgroundColor3 = ACCENT,
		BorderSizePixel = 0,
		Active = true,
	}, self.window)
	self.bar = bar
	label("PRISON ADMIN V2", {
		Size = UDim2.new(1, -108, 1, 0),
		Position = UDim2.fromOffset(12, 0),
		Font = Enum.Font.GothamBold,
	}, bar)
	self.minimizeButton = button("-", {
		Size = UDim2.fromOffset(40, 36), Position = UDim2.new(1, -88, 0, 4),
	}, bar)
	self.closeButton = button("X", {
		Size = UDim2.fromOffset(40, 36), Position = UDim2.new(1, -44, 0, 4),
	}, bar)

	self.tabBar = make("Frame", {
		Size = UDim2.new(1, -8, 0, 36), Position = UDim2.fromOffset(4, BAR + 4),
		BackgroundTransparency = 1,
	}, self.window)
	make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 3),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, self.tabBar)
	self.status = label("Connecting...", {
		Size = UDim2.new(1, -16, 0, 28), Position = UDim2.new(0, 8, 1, -30),
		TextColor3 = STATUS.info,
	}, self.window)

	self:connect(self.minimizeButton.Activated, function()
		self:setMinimized(not self.minimized)
	end)
	self:connect(self.closeButton.Activated, onClose)
	self:enableDragging()
	self:fit()
	self:connect(services.camera:GetPropertyChangedSignal("ViewportSize"), function()
		self:fit()
	end)
	return self
end

function UI:connect(signal, callback)
	table.insert(self.connections, signal:Connect(callback))
end

-- Shrinks the window on small screens and keeps it visible.
function UI:fit()
	local view = self.services.camera.ViewportSize
	local scale = math.min(1, (view.X - 24) / WIDTH, (view.Y - 80) / HEIGHT)
	self.scale.Scale = math.max(0.6, scale)
	self:moveTo(self.window.Position.X.Offset, self.window.Position.Y.Offset)
end

function UI:moveTo(x, y)
	local view = self.services.camera.ViewportSize
	local scale = self.scale.Scale
	x = math.max(0, math.min(x, view.X - WIDTH * scale))
	y = math.max(0, math.min(y, view.Y - BAR * scale - 60))
	self.window.Position = UDim2.fromOffset(x, y)
end

function UI:enableDragging()
	local input = self.services.userInput
	local active, origin, start
	self:connect(self.bar.InputBegan, function(object)
		local kind = object.UserInputType
		if kind == Enum.UserInputType.Touch or kind == Enum.UserInputType.MouseButton1 then
			active, origin, start = object, object.Position, self.window.Position
		end
	end)
	self:connect(input.InputChanged, function(object)
		if not active then
			return
		end
		local mouse = active.UserInputType == Enum.UserInputType.MouseButton1
			and object.UserInputType == Enum.UserInputType.MouseMovement
		if object == active or mouse then
			self:moveTo(start.X.Offset + object.Position.X - origin.X,
				start.Y.Offset + object.Position.Y - origin.Y)
		end
	end)
	self:connect(input.InputEnded, function(object)
		if active and (object == active or object.UserInputType == active.UserInputType
			and object.UserInputType == Enum.UserInputType.MouseButton1) then
			active = nil
		end
	end)
end

function UI:setMinimized(minimized)
	self.minimized = minimized
	local height = HEIGHT
	if minimized then
		height = BAR
	end
	local size = UDim2.fromOffset(WIDTH, height)
	self.minimizeButton.Text = minimized and "+" or "-"
	if self.tween then
		self.tween:Cancel()
	end
	if self.animate then
		self.tween = self.services.tween:Create(self.window,
			TweenInfo.new(0.2, Enum.EasingStyle.Quad), { Size = size })
		self.tween:Play()
	else
		self.window.Size = size
	end
end

function UI:addPage(name)
	local frame = make("ScrollingFrame", {
		Name = name,
		Size = UDim2.new(1, -16, 1, -(BAR + 78)),
		Position = UDim2.fromOffset(8, BAR + 46),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 4,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Visible = false,
	}, self.window)
	make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, frame)
	local page = { frame = frame, rows = {}, connections = {}, order = 0 }
	self.tabCount = self.tabCount + 1
	page.tab = button(name, {
		Size = UDim2.new(0.2, -3, 1, 0), TextSize = 11, LayoutOrder = self.tabCount,
	}, self.tabBar)
	self.pages[name] = page
	self:connect(page.tab.Activated, function()
		self:select(name)
	end)
	return page
end

function UI:select(name)
	for key, page in pairs(self.pages) do
		page.frame.Visible = key == name
		page.tab.BackgroundColor3 = key == name and ACCENT or SURFACE
	end
	local frame = self.pages[name].frame
	if self.animate then
		frame.Position = UDim2.fromOffset(24, BAR + 46)
		self.services.tween:Create(frame, TweenInfo.new(0.18),
			{ Position = UDim2.fromOffset(8, BAR + 46) }):Play()
	end
end

function UI:addRow(page, text, callback)
	page.order = page.order + 1
	local properties = { Size = UDim2.new(1, -8, 0, 40), LayoutOrder = page.order, TextWrapped = true }
	local row
	if callback then
		row = button(text, properties, page.frame)
		table.insert(page.connections, row.Activated:Connect(callback))
	else
		properties.Size = UDim2.new(1, -8, 0, 30)
		row = label(text, properties, page.frame)
	end
	table.insert(page.rows, row)
	return row
end

function UI:clear(page)
	disconnectAll(page.connections)
	for index = #page.rows, 1, -1 do
		page.rows[index]:Destroy()
		page.rows[index] = nil
	end
end

function UI:setStatus(text, kind)
	self.status.Text = text
	self.status.TextColor3 = STATUS[kind or "info"]
end

function UI:destroy()
	if self.tween then
		self.tween:Cancel()
	end
	for _, page in pairs(self.pages) do
		self:clear(page)
	end
	disconnectAll(self.connections)
	self.gui:Destroy()
end

return UI
