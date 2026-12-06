--[[
	Prison Life · Admin Panel v4.1 "Stealth" (full)
	Delta / Android friendly

	loadstring(game:HttpGet("URL_RAW_KAMU"))()
]]

---------------------------------------------------------------------
-- BOOTSTRAP + PURGE
---------------------------------------------------------------------
if type(getgenv().PrisonPanelUnload) == "function" then
	pcall(getgenv().PrisonPanelUnload)
end

local cloneref     = cloneref or function(o) return o end
local checkcaller  = checkcaller or function() return false end
local hookmm       = hookmetamethod

local Players      = cloneref(game:GetService("Players"))
local RunService   = cloneref(game:GetService("RunService"))
local UIS          = cloneref(game:GetService("UserInputService"))
local Workspace    = cloneref(game:GetService("Workspace"))
local RS           = cloneref(game:GetService("ReplicatedStorage"))
local Teams        = cloneref(game:GetService("Teams"))
local TweenService = cloneref(game:GetService("TweenService"))
local CoreGui      = cloneref(game:GetService("CoreGui"))

local LocalPlayer = Players.LocalPlayer
local Camera      = Workspace.CurrentCamera

local function rstr(n)
	local s = ""
	for _ = 1, n do s = s .. string.char(math.random(97, 122)) end
	return s
end
local GUI_NAME = rstr(14)

---------------------------------------------------------------------
-- TEMA
---------------------------------------------------------------------
local T = {
	base    = Color3.fromRGB(10, 12, 17),
	surface = Color3.fromRGB(17, 20, 27),
	card    = Color3.fromRGB(21, 25, 34),
	card2   = Color3.fromRGB(27, 32, 43),
	line    = Color3.fromRGB(36, 42, 56),
	text    = Color3.fromRGB(232, 237, 247),
	muted   = Color3.fromRGB(122, 133, 156),
	dim     = Color3.fromRGB(72, 81, 100),
	accent  = Color3.fromRGB(92, 140, 255),
	accent2 = Color3.fromRGB(158, 108, 255),
	ok      = Color3.fromRGB(53, 208, 127),
	bad     = Color3.fromRGB(255, 90, 110),
	warn    = Color3.fromRGB(240, 180, 70)
}
local F  = Enum.Font.GothamMedium
local FB = Enum.Font.GothamBold

---------------------------------------------------------------------
-- UTIL
---------------------------------------------------------------------
local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do
		if k ~= "Parent" then o[k] = v end
	end
	o.Parent = parent or props.Parent
	return o
end

local function corner(o, r) return new("UICorner", {CornerRadius = UDim.new(0, r)}, o) end
local function stroke(o, c, t) return new("UIStroke", {Color = c, Thickness = t or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = 0.35}, o) end
local function grad(o, c1, c2, rot) return new("UIGradient", {Color = ColorSequence.new(c1, c2), Rotation = rot or 0}, o) end

local function tween(o, t, goal, style, dir)
	local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), goal)
	tw:Play()
	return tw
end

local function ripple(btn)
	local r = new("Frame", {
		Size = UDim2.fromOffset(0, 0), AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.72
	}, btn)
	corner(r, 999)
	local s = math.max(btn.AbsoluteSize.X, btn.AbsoluteSize.Y) * 2.2
	tween(r, 0.5, {Size = UDim2.fromOffset(s, s), BackgroundTransparency = 1})
	task.delay(0.55, function() r:Destroy() end)
end

local function press(o)
	local sc = o:FindFirstChildOfClass("UIScale") or new("UIScale", {Scale = 1}, o)
	tween(sc, 0.09, {Scale = 0.95})
	task.delay(0.1, function() tween(sc, 0.18, {Scale = 1}, Enum.EasingStyle.Back) end)
end

local function drag(frame, handle)
	handle = handle or frame
	local active, start, origin
	handle.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			active, start, origin = true, i.Position, frame.Position
			i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End then active = false end
			end)
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if not active then return end
		if i.UserInputType ~= Enum.UserInputType.MouseMovement and i.UserInputType ~= Enum.UserInputType.Touch then return end
		local vp = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
		local d = i.Position - start
		frame.Position = UDim2.new(
			origin.X.Scale, math.clamp(origin.X.Offset + d.X, 0, vp.X - frame.AbsoluteSize.X),
			origin.Y.Scale, math.clamp(origin.Y.Offset + d.Y, 0, vp.Y - frame.AbsoluteSize.Y)
		)
	end)
end

local function getChar() return LocalPlayer.Character end
local function getHRP()
	local c = getChar()
	return c and c:FindFirstChild("HumanoidRootPart")
end
local function getHum()
	local c = getChar()
	return c and c:FindFirstChildOfClass("Humanoid")
end
local function isLocalHumanoid(o)
	local ok, res = pcall(function()
		local c = LocalPlayer.Character
		return c ~= nil and o:IsA("Humanoid") and o.Parent == c
	end)
	return ok and res == true
end

---------------------------------------------------------------------
-- STATE
---------------------------------------------------------------------
local Stealth = { Speed = false, SpeedVal = 50, Jump = false, JumpVal = 50, Silent = false }
local oldIndex, oldNewIndex
local hooksInstalled = false
local silentCache = nil
local shotUntil = 0

local SilentCfg = { fov = 160, part = "Head", teamChk = true, wallChk = false, pred = 0.10, camSpoof = true }
local AimCfg    = { on = false, always = false, key = Enum.KeyCode.Q, smooth = 5, fov = 140, part = "Head", teamChk = true, wallChk = false, pred = 0.10 }
local aimHeld   = false

---------------------------------------------------------------------
-- TARGETING
---------------------------------------------------------------------
local function isVisible(part, targetChar)
	local rp = RaycastParams.new()
	if not pcall(function() rp.FilterType = Enum.RaycastFilterType.Exclude end) then
		pcall(function() rp.FilterType = Enum.RaycastFilterType.Blacklist end)
	end
	rp.FilterDescendantsInstances = { LocalPlayer.Character, targetChar }
	local origin = Camera.CFrame.Position
	local res = Workspace:Raycast(origin, part.Position - origin, rp)
	return res == nil or res.Instance:IsDescendantOf(targetChar)
end

local function bestTarget(fov, cfg)
	local center = Camera.ViewportSize / 2
	local best, bestDist = nil, math.huge
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character then
			local hum = plr.Character:FindFirstChildOfClass("Humanoid")
			local part = plr.Character:FindFirstChild(cfg.part) or plr.Character:FindFirstChild("HumanoidRootPart")
			if hum and hum.Health > 0 and part then
				local blocked = cfg.teamChk and plr.Team ~= nil and plr.Team == LocalPlayer.Team
				if not blocked then
					local sp, onScreen = Camera:WorldToViewportPoint(part.Position)
					if onScreen then
						local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
						if d <= fov and d < bestDist then
							if not cfg.wallChk or isVisible(part, plr.Character) then
								best = { plr = plr, part = part, pos = part.Position + part.AssemblyLinearVelocity * (cfg.pred or 0) }
								bestDist = d
							end
						end
					end
				end
			end
		end
	end
	return best
end

---------------------------------------------------------------------
-- HOOKS
---------------------------------------------------------------------
local function installHooks()
	if hooksInstalled or not hookmm then return end
	hooksInstalled = true

	pcall(function()
		oldNewIndex = hookmm(game, "__newindex", function(self, key, val)
			if not checkcaller() then
				if Stealth.Speed and key == "WalkSpeed" and isLocalHumanoid(self) then
					return oldNewIndex(self, key, Stealth.SpeedVal)
				end
				if Stealth.Jump and (key == "JumpPower" or key == "JumpHeight") and isLocalHumanoid(self) then
					return oldNewIndex(self, key, Stealth.JumpVal)
				end
			end
			return oldNewIndex(self, key, val)
		end)
	end)

	pcall(function()
		oldIndex = hookmm(game, "__index", function(self, key)
			if not checkcaller() then
				if Stealth.Speed and key == "WalkSpeed" and isLocalHumanoid(self) then
					return 16
				end
				if Stealth.Jump and (key == "JumpPower" or key == "JumpHeight") and isLocalHumanoid(self) then
					return 50
				end
				if Stealth.Silent and tick() < shotUntil and silentCache then
					local okM, isM = pcall(function() return self:IsA("Mouse") end)
					if okM and isM then
						if key == "Hit" then return CFrame.new(silentCache.pos) end
						if key == "UnitRay" then return Ray.new(Camera.CFrame.Position, (silentCache.pos - Camera.CFrame.Position).Unit) end
						if key == "Target" then return silentCache.part end
					end
					if SilentCfg.camSpoof then
						local okC, isC = pcall(function() return self:IsA("Camera") end)
						if okC and isC and key == "CFrame" then
							return CFrame.lookAt(self.CFrame.Position, silentCache.pos)
						end
					end
				end
			end
			return oldIndex(self, key)
		end)
	end)
end
installHooks()

---------------------------------------------------------------------
-- GUI ROOT
---------------------------------------------------------------------
local parentGui = CoreGui
pcall(function()
	if not CoreGui then parentGui = LocalPlayer:WaitForChild("PlayerGui") end
end)

local gui = new("ScreenGui", {
	Name = GUI_NAME, ResetOnSpawn = false, IgnoreGuiInset = true,
	DisplayOrder = 9999, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = parentGui
})

---------------------------------------------------------------------
-- NOTIF
---------------------------------------------------------------------
local notifStack = new("Frame", {
	Size = UDim2.fromOffset(270, 0), Position = UDim2.new(1, -290, 0, 18),
	BackgroundTransparency = 1, Parent = gui
})
new("UIListLayout", { Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder }, notifStack)

local function notify(text, kind)
	local col = (kind == "ok" and T.ok) or (kind == "bad" and T.bad) or (kind == "warn" and T.warn) or T.accent
	local card = new("Frame", { Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = T.card, BackgroundTransparency = 1 }, notifStack)
	corner(card, 10); stroke(card, T.line, 1)
	local bar = new("Frame", { Size = UDim2.fromOffset(3, 18), Position = UDim2.fromOffset(10, 10), BackgroundColor3 = col }, card)
	corner(bar, 2); grad(bar, col, col:Lerp(Color3.new(1, 1, 1), 0.35), 90)
	local lbl = new("TextLabel", {
		Size = UDim2.new(1, -30, 1, 0), Position = UDim2.fromOffset(22, 0), BackgroundTransparency = 1,
		Font = F, TextSize = 12, TextColor3 = T.text, TextTransparency = 1, Text = text,
		TextXAlignment = Enum.TextXAlignment.Left
	}, card)
	local x = card.Position
	card.Position = UDim2.new(x.X.Scale, x.X.Offset + 40, x.Y.Scale, x.Y.Offset)
	tween(card, 0.22, { BackgroundTransparency = 0, Position = x }, Enum.EasingStyle.Quart)
	tween(lbl, 0.22, { TextTransparency = 0 })
	task.delay(2.6, function()
		tween(card, 0.22, { BackgroundTransparency = 1 })
		tween(lbl, 0.22, { TextTransparency = 1 })
		task.wait(0.26); card:Destroy()
	end)
end

---------------------------------------------------------------------
-- IKON
---------------------------------------------------------------------
local iconWrap = new("CanvasGroup", {
	Size = UDim2.fromOffset(54, 54), Position = UDim2.new(0, 26, 0, 130),
	BackgroundTransparency = 1, Parent = gui
})
local glow = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = T.accent, BackgroundTransparency = 0.75 }, iconWrap)
corner(glow, 999); grad(glow, T.accent, T.accent2, 45)

local icon = new("TextButton", {
	Size = UDim2.fromScale(1, 1), BackgroundColor3 = T.surface, Text = "◈",
	Font = FB, TextSize = 22, TextColor3 = T.text, AutoButtonColor = false, ClipsDescendants = true
}, iconWrap)
corner(icon, 999)
local iconRing = new("UIStroke", { Color = T.accent, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = 0.15 }, icon)
grad(iconRing, T.accent, T.accent2, 45)

local iconDot = new("Frame", { Size = UDim2.fromOffset(9, 9), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -6, 0, 6), BackgroundColor3 = T.bad }, icon)
corner(iconDot, 999); stroke(iconDot, T.surface, 1.5)
drag(iconWrap, icon)

task.spawn(function()
	while iconWrap.Parent do
		tween(glow, 1.8, { BackgroundTransparency = 0.92 }, Enum.EasingStyle.Sine)
		tween(iconRing, 1.8, { Transparency = 0.55 }, Enum.EasingStyle.Sine)
		task.wait(1.9)
		tween(glow, 1.8, { BackgroundTransparency = 0.75 }, Enum.EasingStyle.Sine)
		tween(iconRing, 1.8, { Transparency = 0.15 }, Enum.EasingStyle.Sine)
		task.wait(1.9)
	end
end)

---------------------------------------------------------------------
-- JENDELA
---------------------------------------------------------------------
local win = new("CanvasGroup", {
	Size = UDim2.fromOffset(556, 318), Position = UDim2.new(0, 96, 0, 130),
	BackgroundTransparency = 1, Visible = false, Parent = gui
})
local winScale = new("UIScale", { Scale = 0.9 }, win)
new("UIAspectRatioConstraint", { AspectRatio = 16 / 9, AspectType = Enum.AspectType.FitWithinMaxSize }, win)

local shell = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = T.base, ClipsDescendants = true }, win)
corner(shell, 14); stroke(shell, T.line, 1)

local header = new("Frame", { Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1 }, shell)
drag(win, header)

local logo = new("Frame", { Size = UDim2.fromOffset(24, 24), Position = UDim2.fromOffset(14, 11), BackgroundColor3 = T.accent }, header)
corner(logo, 7); grad(logo, T.accent, T.accent2, 45)
new("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = FB, TextSize = 13, TextColor3 = Color3.new(1, 1, 1), Text = "P" }, logo)

new("TextLabel", {
	Size = UDim2.fromOffset(160, 16), Position = UDim2.fromOffset(46, 8), BackgroundTransparency = 1,
	Font = FB, TextSize = 12.5, TextColor3 = T.text, Text = "PRISON LIFE",
	TextXAlignment = Enum.TextXAlignment.Left
}, header)
new("TextLabel", {
	Size = UDim2.fromOffset(160, 12), Position = UDim2.fromOffset(46, 24), BackgroundTransparency = 1,
	Font = F, TextSize = 10, TextColor3 = T.dim, Text = "stealth build", TextXAlignment = Enum.TextXAlignment.Left
}, header)

local keyChip = new("Frame", { Size = UDim2.fromOffset(58, 18), Position = UDim2.new(1, -132, 0, 14), BackgroundColor3 = T.card }, header)
corner(keyChip, 5); stroke(keyChip, T.line, 1)
new("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = FB, TextSize = 9, TextColor3 = T.muted, Text = "R-SHIFT" }, keyChip)

local closeBtn = new("TextButton", {
	Size = UDim2.fromOffset(24, 24), Position = UDim2.new(1, -36, 0, 11), BackgroundColor3 = T.card,
	Text = "×", Font = FB, TextSize = 15, TextColor3 = T.muted, AutoButtonColor = false, ClipsDescendants = true
}, header)
corner(closeBtn, 7); stroke(closeBtn, T.line, 1)
closeBtn.MouseEnter:Connect(function() tween(closeBtn, 0.15, { BackgroundColor3 = T.bad, TextColor3 = T.text }) end)
closeBtn.MouseLeave:Connect(function() tween(closeBtn, 0.15, { BackgroundColor3 = T.card, TextColor3 = T.muted }) end)

local rail = new("Frame", { Size = UDim2.fromOffset(48, 0), Position = UDim2.fromOffset(10, 50), BackgroundTransparency = 1 }, shell)
new("UIListLayout", { Padding = UDim.new(0, 6), HorizontalAlignment = Enum.HorizontalAlignment.Center }, rail)

local indicator = new("Frame", { Size = UDim2.fromOffset(2, 18), Position = UDim2.fromOffset(4, 60), BackgroundColor3 = T.accent }, shell)
corner(indicator, 2); grad(indicator, T.accent, T.accent2, 90)

local statusBar = new("Frame", { Size = UDim2.new(1, 0, 0, 20), Position = UDim2.new(0, 0, 1, -20), BackgroundColor3 = T.surface, BackgroundTransparency = 0.4 }, shell)
local statusDot = new("Frame", { Size = UDim2.fromOffset(5, 5), Position = UDim2.fromOffset(12, 8), BackgroundColor3 = T.ok }, statusBar)
corner(statusDot, 999)
local statusLbl = new("TextLabel", {
	Size = UDim2.new(1, -40, 1, 0), Position = UDim2.fromOffset(22, 0), BackgroundTransparency = 1,
	Font = F, TextSize = 9.5, TextColor3 = T.dim, Text = "idle", TextXAlignment = Enum.TextXAlignment.Left
}, statusBar)
new("TextLabel", {
	Size = UDim2.fromOffset(50, 20), Position = UDim2.new(1, -58, 0, 0), BackgroundTransparency = 1,
	Font = FB, TextSize = 9, TextColor3 = T.dim, Text = "v4.1", TextXAlignment = Enum.TextXAlignment.Right
}, statusBar)

local function setStatus(text, kind)
	statusLbl.Text = text
	statusDot.BackgroundColor3 = (kind == "ok" and T.ok) or (kind == "bad" and T.bad) or (kind == "warn" and T.warn) or T.accent
end

---------------------------------------------------------------------
-- FOV CIRCLE
---------------------------------------------------------------------
local fovHolder = new("Frame", {
	Size = UDim2.fromOffset(0, 0), AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, Visible = false, ZIndex = 5
}, gui)
local fovRing = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, fovHolder)
corner(fovRing, 999)
new("UIStroke", { Color = T.accent, Thickness = 1.4, Transparency = 0.35 }, fovRing)

local function setFovCircle(radius, visible)
	if not visible then fovHolder.Visible = false return end
	fovHolder.Visible = true
	fovHolder.Size = UDim2.fromOffset(radius * 2, radius * 2)
end

---------------------------------------------------------------------
-- TAB SYSTEM
---------------------------------------------------------------------
local tabs, pages, order = {}, {}, {}
local currentTab
local openHook = function() end

local function selectTab(name)
	if currentTab == name or not pages[name] then return end
	currentTab = name
	for n, p in pairs(pages) do
		if n == name then
			p.Visible = true
			p.GroupTransparency = 1
			p.Position = UDim2.fromOffset(74, 50)
			tween(p, 0.22, { GroupTransparency = 0, Position = UDim2.fromOffset(60, 50) })
		else
			local tw = tween(p, 0.14, { GroupTransparency = 1 })
			tw.Completed:Connect(function()
				if currentTab ~= n then p.Visible = false end
			end)
		end
	end
	for n, b in pairs(tabs) do
		local on = n == name
		tween(b, 0.16, {
			BackgroundColor3 = on and T.card2 or T.surface,
			BackgroundTransparency = on and 0 or 1,
			TextColor3 = on and T.text or T.dim
		})
	end
	local btn = tabs[name]
	if btn then
		local y = btn.AbsolutePosition.Y - rail.AbsolutePosition.Y + 50 + (btn.AbsoluteSize.Y - 18) / 2
		tween(indicator, 0.22, { Position = UDim2.fromOffset(4, y) }, Enum.EasingStyle.Quart)
	end
end

local UI = {}

function UI:CreateTab(name, glyph)
	local btn = new("TextButton", {
		Size = UDim2.fromOffset(38, 38), BackgroundColor3 = T.surface, Text = glyph, Font = FB,
		TextSize = 16, TextColor3 = T.dim, BackgroundTransparency = 1, AutoButtonColor = false,
		ClipsDescendants = true, LayoutOrder = #order + 1
	}, rail)
	corner(btn, 10)

	local page = new("CanvasGroup", {
		Size = UDim2.new(1, -70, 1, -76), Position = UDim2.fromOffset(60, 50),
		BackgroundTransparency = 1, Visible = false, GroupTransparency = 1
	}, shell)
	local scroll = new("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 3, ScrollBarImageColor3 = T.line
	}, page)
	new("UIListLayout", { Padding = UDim.new(0, 7) }, scroll)
	new("UIPadding", { PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 10) }, scroll)

	tabs[name], pages[name] = btn, page
	table.insert(order, name)

	btn.MouseEnter:Connect(function()
		if currentTab ~= name then tween(btn, 0.15, { BackgroundTransparency = 0, BackgroundColor3 = T.card, TextColor3 = T.muted }) end
	end)
	btn.MouseLeave:Connect(function()
		if currentTab ~= name then tween(btn, 0.15, { BackgroundTransparency = 1, TextColor3 = T.dim }) end
	end)
	btn.MouseButton1Click:Connect(function() selectTab(name) end)
	return scroll
end

function UI:Section(parent, title)
	local f = new("Frame", { Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1 }, parent)
	new("TextLabel", {
		Size = UDim2.new(1, -6, 1, 0), BackgroundTransparency = 1, Font = FB,
		TextSize = 9.5, TextColor3 = T.dim, Text = string.upper(title), TextXAlignment = Enum.TextXAlignment.Left
	}, f)
	return f
end

function UI:Toggle(parent, text, default, cb)
	local card = new("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = T.card }, parent)
	corner(card, 9); stroke(card, T.line, 1)
	local lbl = new("TextLabel", {
		Size = UDim2.new(1, -66, 1, 0), Position = UDim2.fromOffset(11, 0), BackgroundTransparency = 1,
		Font = F, TextSize = 11.5, TextColor3 = T.muted, Text = text, TextXAlignment = Enum.TextXAlignment.Left
	}, card)
	local pill = new("Frame", { Size = UDim2.fromOffset(36, 20), Position = UDim2.new(1, -48, 0.5, -10), BackgroundColor3 = T.card2 }, card)
	corner(pill, 10)
	local knob = new("Frame", { Size = UDim2.fromOffset(14, 14), Position = UDim2.fromOffset(3, 3), BackgroundColor3 = T.dim }, pill)
	corner(knob, 7)

	local on = default or false
	local function render()
		tween(pill, 0.2, { BackgroundColor3 = on and T.ok or T.card2 }, Enum.EasingStyle.Quart)
		tween(knob, 0.24, { Position = UDim2.fromOffset(on and 19 or 3, 3) }, Enum.EasingStyle.Back)
		tween(lbl, 0.16, { TextColor3 = on and T.text or T.muted })
	end
	local hit = new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "" }, card)
	hit.MouseButton1Click:Connect(function()
		on = not on
		render(); press(card)
		if cb then cb(on) end
	end)
	render()
	return card
end

function UI:Stepper(parent, label, default, step, min, max, cb)
	local card = new("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = T.card }, parent)
	corner(card, 9); stroke(card, T.line, 1)
	local val = default
	local lbl = new("TextLabel", {
		Size = UDim2.new(1, -84, 1, 0), Position = UDim2.fromOffset(11, 0), BackgroundTransparency = 1,
		Font = F, TextSize = 11.5, TextColor3 = T.text, Text = label .. ":  " .. tostring(val),
		TextXAlignment = Enum.TextXAlignment.Left
	}, card)
	local function mkBtn(txt, x, col, delta)
		local b = new("TextButton", {
			Size = UDim2.fromOffset(26, 22), Position = UDim2.new(1, x, 0.5, -11), BackgroundColor3 = T.card2,
			Text = txt, Font = FB, TextSize = 12, TextColor3 = T.muted, AutoButtonColor = false, ClipsDescendants = true
		}, card)
		corner(b, 6); stroke(b, T.line, 1)
		b.MouseEnter:Connect(function() tween(b, 0.14, { BackgroundColor3 = col, TextColor3 = Color3.new(1, 1, 1) }) end)
		b.MouseLeave:Connect(function() tween(b, 0.14, { BackgroundColor3 = T.card2, TextColor3 = T.muted }) end)
		b.MouseButton1Click:Connect(function()
			val = math.clamp(val + delta, min, max)
			lbl.Text = label .. ":  " .. tostring(val)
			press(b)
			if cb then cb(val) end
		end)
	end
	mkBtn("−", -62, T.bad, -step)
	mkBtn("+", -32, T.ok, step)
	return card
end

function UI:Button(parent, text, color, cb)
	local col = color or T.accent
	local b = new("TextButton", {
		Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = T.card, Text = "", Font = F,
		TextSize = 11.5, TextColor3 = T.muted, AutoButtonColor = false, ClipsDescendants = true
	}, parent)
	corner(b, 9); stroke(b, T.line, 1)
	local sweep = new("Frame", { Size = UDim2.new(1, 0, 1, 0), Position = UDim2.fromOffset(-300, 0), BackgroundColor3 = col, BackgroundTransparency = 0.82 }, b)
	grad(sweep, col, col:Lerp(Color3.new(1, 1, 1), 0.25), 0)
	local lbl = new("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = F, TextSize = 11.5, TextColor3 = T.muted, Text = text }, b)

	b.MouseEnter:Connect(function()
		sweep.Position = UDim2.fromOffset(-b.AbsoluteSize.X, 0)
		tween(sweep, 0.35, { Position = UDim2.fromOffset(0, 0) })
		tween(lbl, 0.16, { TextColor3 = T.text })
		tween(b, 0.16, { BackgroundColor3 = T.card2 })
	end)
	b.MouseLeave:Connect(function()
		tween(sweep, 0.3, { Position = UDim2.fromOffset(b.AbsoluteSize.X, 0) })
		tween(lbl, 0.16, { TextColor3 = T.muted })
		tween(b, 0.16, { BackgroundColor3 = T.card })
	end)
	b.MouseButton1Click:Connect(function()
		press(b); ripple(b)
		if cb then cb() end
	end)
	return b
end

function UI:Textbox(parent, placeholder, cb)
	local box = new("TextBox", {
		Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = T.card, Font = F, TextSize = 11.5,
		TextColor3 = T.text, Text = "", PlaceholderText = placeholder, PlaceholderColor3 = T.dim,
		ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left
	}, parent)
	corner(box, 9)
	local st = stroke(box, T.line, 1)
	new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, box)
	box.Focused:Connect(function()
		tween(st, 0.16, { Color = T.accent, Transparency = 0 })
		tween(box, 0.16, { BackgroundColor3 = T.card2 })
	end)
	box.FocusLost:Connect(function(enter)
		tween(st, 0.16, { Color = T.line, Transparency = 0.35 })
		tween(box, 0.16, { BackgroundColor3 = T.card })
		if cb then cb(box.Text, enter) end
	end)
	return box
end

---------------------------------------------------------------------
-- OPEN / CLOSE
---------------------------------------------------------------------
local opened = false
local function setOpen(v)
	opened = v
	if v then
		win.Visible = true
		winScale.Scale = 0.9
		win.GroupTransparency = 1
		win.Position = UDim2.new(0, 96, 0, 130)
		tween(winScale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
		tween(win, 0.22, { GroupTransparency = 0 })
		tween(win, 0.3, { Position = UDim2.new(0, 96, 0, 118) }, Enum.EasingStyle.Quart)
		for i, name in ipairs(order) do
			local b = tabs[name]
			b.TextTransparency = 1
			task.delay(0.03 * i, function() tween(b, 0.22, { TextTransparency = 0 }) end)
		end
		if not currentTab and order[1] then selectTab(order[1]) end
		setStatus("ready", "ok")
		openHook()
	else
		tween(winScale, 0.16, { Scale = 0.92 })
		local tw = tween(win, 0.16, { GroupTransparency = 1 })
		tw.Completed:Connect(function() win.Visible = false end)
		setStatus("idle")
	end
end

icon.MouseButton1Click:Connect(function()
	setOpen(not opened)
	press(icon); ripple(icon)
	tween(iconDot, 0.2, { BackgroundColor3 = opened and T.ok or T.bad })
end)
closeBtn.MouseButton1Click:Connect(function() setOpen(false) end)

UIS.InputBegan:Connect(function(i, gp)
	if gp then return end
	if i.KeyCode == Enum.KeyCode.RightShift then
		setOpen(not opened)
		tween(iconDot, 0.2, { BackgroundColor3 = opened and T.ok or T.bad })
	elseif i.KeyCode == Enum.KeyCode.Escape and opened then
		setOpen(false)
	end
end)

---------------------------------------------------------------------
-- WRAPPERS
---------------------------------------------------------------------
local function addToggle(parent, text, cb) return UI:Toggle(parent, text, false, cb) end
local function addStepper(parent, label, def, step, min, max, cb) return UI:Stepper(parent, label, def, step, min, max, cb) end
local function addButton(parent, text, color, cb) return UI:Button(parent, text, color, cb) end

local glyphs = { Gerakan = "◈", Combat = "✜", Teleport = "⌖", ["Ambil Item"] = "▤", ["Pilih Tim"] = "⚑", Stealth = "◐" }
local function createTab(name) return UI:CreateTab(name, glyphs[name] or "•") end

local MovePage    = createTab("Gerakan")
local CombatPage  = createTab("Combat")
local TeleportPage = createTab("Teleport")
local ItemPage    = createTab("Ambil Item")
local TeamPage    = createTab("Pilih Tim")
local StealthPage = createTab("Stealth")

selectTab("Gerakan")

---------------------------------------------------------------------
-- GERAKAN
---------------------------------------------------------------------
local speedLoop, walkSpeed = nil, 50

local function applySpeed()
	local hum = getHum()
	if hum then hum.WalkSpeed = walkSpeed end
end

addToggle(MovePage, "Lari Cepat (anti-reset)", function(state)
	Stealth.Speed = state
	if state then
		applySpeed()
		if not speedLoop then
			speedLoop = RunService.Heartbeat:Connect(function()
				local hum = getHum()
				if hum and hum.WalkSpeed ~= walkSpeed then hum.WalkSpeed = walkSpeed end
			end)
		end
		setStatus("speed: on", "ok")
	else
		if speedLoop then speedLoop:Disconnect() speedLoop = nil end
		local hum = getHum()
		if hum then hum.WalkSpeed = 16 end
		setStatus("speed: off")
	end
end)

addStepper(MovePage, "Kecepatan Lari", walkSpeed, 10, 16, 250, function(v)
	walkSpeed = v
	applySpeed()
end)

local jumpPower = 50
addToggle(MovePage, "Lompat Tinggi (anti-reset)", function(state)
	Stealth.Jump = state
	local hum = getHum()
	if hum then hum.JumpPower = state and jumpPower or 50 end
	setStatus(state and "jump: on" or "jump: off", state and "ok" or nil)
end)

addStepper(MovePage, "Tinggi Lompat", jumpPower, 10, 50, 400, function(v)
	jumpPower = v
	local hum = getHum()
	if hum and Stealth.Jump then hum.JumpPower = v end
end)

local infJumpConn = nil
addToggle(MovePage, "Infinite Jump", function(state)
	if state then
		infJumpConn = UIS.JumpRequest:Connect(function()
			local hum = getHum()
			if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
		end)
	else
		if infJumpConn then infJumpConn:Disconnect() infJumpConn = nil end
	end
end)

local noclipConn, noclipSaved = nil, {}
addToggle(MovePage, "Tembus Dinding (Noclip)", function(state)
	if state then
		noclipSaved = {}
		noclipConn = RunService.Stepped:Connect(function()
			local char = getChar()
			if not char then return end
			for _, part in ipairs(char:GetDescendants()) do
				if part:IsA("BasePart") and part.CanCollide then
					noclipSaved[part] = true
					part.CanCollide = false
				end
			end
		end)
		setStatus("noclip: on", "ok")
	else
		if noclipConn then noclipConn:Disconnect() noclipConn = nil end
		local char = getChar()
		if char then
			for _, part in ipairs(char:GetDescendants()) do
				if part:IsA("BasePart") and noclipSaved[part] then part.CanCollide = true end
			end
		end
		noclipSaved = {}
		setStatus("noclip: off")
	end
end)

local flyConn, flyGyro, flyVel, flySpeed = nil, nil, nil, 60
addToggle(MovePage, "Terbang (Fly)", function(state)
	local hrp, hum = getHRP(), getHum()
	if state and hrp and hum then
		hum.PlatformStand = true
		flyGyro = Instance.new("BodyGyro", hrp)
		flyGyro.P = 9e4
		flyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
		flyGyro.CFrame = hrp.CFrame
		flyVel = Instance.new("BodyVelocity", hrp)
		flyVel.Velocity = Vector3.zero
		flyVel.MaxForce = Vector3.new(9e9, 9e9, 9e9)
		flyConn = RunService.RenderStepped:Connect(function()
			if not hrp or not hum or not hrp.Parent then return end
			flyGyro.CFrame = Camera.CFrame
			local md = hum.MoveDirection
			if md.Magnitude > 0 then
				local look = Camera.CFrame.LookVector
				local right = Camera.CFrame.RightVector
				local flat = Vector3.new(look.X, 0, look.Z).Unit
				local dir = (look * md:Dot(flat)) + (right * md:Dot(right))
				flyVel.Velocity = dir.Unit * flySpeed
			else
				flyVel.Velocity = Vector3.zero
			end
		end)
		setStatus("fly: on", "ok")
	else
		if flyConn then flyConn:Disconnect() flyConn = nil end
		if flyGyro then flyGyro:Destroy() flyGyro = nil end
		if flyVel then flyVel:Destroy() flyVel = nil end
		if hum then hum.PlatformStand = false end
		setStatus("fly: off")
	end
end)
addStepper(MovePage, "Kecepatan Terbang", flySpeed, 15, 15, 300, function(v) flySpeed = v end)

---------------------------------------------------------------------
-- COMBAT: AIMBOT + SILENT AIM
---------------------------------------------------------------------
UI:Section(CombatPage, "Aimbot")

local aimKeyBtn
addToggle(CombatPage, "Aimbot (tahan tombol)", function(state)
	AimCfg.on = state
	if state then
		setStatus("aimbot: on", "ok")
		setFovCircle(AimCfg.fov, true)
	else
		aimHeld = false
		setStatus("aimbot: off")
		setFovCircle(0, false)
	end
end)

addToggle(CombatPage, "Aimbot Selalu Aktif", function(state)
	AimCfg.always = state
end)

addButton(CombatPage, "Tombol Aim: Q (ketuk untuk ganti)", T.accent2, function()
	local b = aimKeyBtn
	if b then b.Text = "Tekan tombol apa pun..." end
	local conn
	conn = UIS.InputBegan:Connect(function(i, gp)
		if gp then return end
		if i.UserInputType == Enum.UserInputType.Keyboard then
			AimCfg.key = i.KeyCode
			if b then b.Text = "Tombol Aim: " .. i.KeyCode.Name end
			conn:Disconnect()
			notify("Aim: " .. i.KeyCode.Name, "ok")
		end
	end)
end)

addStepper(CombatPage, "FOV Aimbot", AimCfg.fov, 20, 40, 600, function(v)
	AimCfg.fov = v
	if AimCfg.on then setFovCircle(v, true) end
end)

addStepper(CombatPage, "Kehalusan (1 = kasar)", AimCfg.smooth, 1, 1, 20, function(v) AimCfg.smooth = v end)
addStepper(CombatPage, "Prediksi", math.floor(AimCfg.pred * 100), 1, 0, 40, function(v) AimCfg.pred = v / 100 end)

addToggle(CombatPage, "Tembak Kepala (Head)", function(state)
	AimCfg.part = state and "Head" or "HumanoidRootPart"
end)
addToggle(CombatPage, "Abaikan Satu Tim", function(state) AimCfg.teamChk = state end)
addToggle(CombatPage, "Hanya Target Terlihat (wall check)", function(state) AimCfg.wallChk = state end)

UI:Section(CombatPage, "Silent Aim")
addToggle(CombatPage, "Silent Aim (hitreg server)", function(state)
	Stealth.Silent = state
	setStatus(state and "silent: on" or "silent: off", state and "ok" or nil)
end)
addStepper(CombatPage, "FOV Silent", SilentCfg.fov, 20, 40, 800, function(v) SilentCfg.fov = v end)
addStepper(CombatPage, "Prediksi Silent", math.floor(SilentCfg.pred * 100), 1, 0, 40, function(v) SilentCfg.pred = v / 100 end)
addToggle(CombatPage, "Spoof Kamera (lebih akurat)", function(state) SilentCfg.camSpoof = state end)
addToggle(CombatPage, "Silent: Abaikan Satu Tim", function(state) SilentCfg.teamChk = state end)
addToggle(CombatPage, "Silent: Wall Check", function(state) SilentCfg.wallChk = state end)

UI:Section(CombatPage, "Hitbox")
local hitboxSaved = {}
addToggle(CombatPage, "Perbesar Hitbox (Head)", function(state)
	local char = getChar()
	if not char then return end
	if state then
		local head = char:FindFirstChild("Head")
		if head then
			hitboxSaved[head] = head.Size
			pcall(function() head.Size = Vector3.new(7, 7, 7) end)
		end
	else
		for part, size in pairs(hitboxSaved) do
			pcall(function() part.Size = size end)
		end
		hitboxSaved = {}
	end
end)

-- engine aimbot
RunService.RenderStepped:Connect(function(dt)
	-- cache silent target
	silentCache = nil
	if Stealth.Silent then
		silentCache = bestTarget(SilentCfg.fov, SilentCfg)
	end

	-- camera aimbot
	if AimCfg.on and (AimCfg.always or aimHeld) then
		local t = bestTarget(AimCfg.fov, AimCfg)
		if t then
			local goal = CFrame.lookAt(Camera.CFrame.Position, t.pos)
			local alpha = math.clamp(1 / (1 + AimCfg.smooth * 0.6), 0.03, 1)
			Camera.CFrame = Camera.CFrame:Lerp(goal, alpha)
		end
	end

	-- posisi fov circle
	if fovHolder.Visible then
		fovHolder.Position = UDim2.fromScale(0.5, 0.5)
	end
end)

UIS.InputBegan:Connect(function(i, gp)
	if gp then return end
	if i.UserInputType == Enum.UserInputType.Keyboard and i.KeyCode == AimCfg.key then
		aimHeld = true
	elseif i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		shotUntil = tick() + 0.15
	end
end)

UIS.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.Keyboard and i.KeyCode == AimCfg.key then
		aimHeld = false
	end
end)

Players.LocalPlayer.CharacterAdded:Connect(function()
	aimHeld = false
	task.wait(0.5)
	if Stealth.Speed then applySpeed() end
end)

---------------------------------------------------------------------
-- TELEPORT
---------------------------------------------------------------------
UI:Section(TeleportPage, "Target")
local PlayerInput = UI:Textbox(TeleportPage, "Nama player, kosong = random")

local function resolveTarget()
	local input = PlayerInput.Text:lower()
	if input == "" or input == "random" then
		local pool = {}
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
				table.insert(pool, p)
			end
		end
		return #pool > 0 and pool[math.random(1, #pool)] or nil
	end
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer and (p.Name:lower():find(input) or p.DisplayName:lower():find(input)) then
			return p
		end
	end
	return nil
end

local function teleportTo(cf, mode)
	local hrp = getHRP()
	if not hrp then return false end
	if mode == "void" then
		hrp.CFrame = hrp.CFrame + Vector3.new(0, 22, 0)
		task.wait(0.06)
		hrp.CFrame = cf
	elseif mode == "tween" then
		local start = hrp.CFrame
		local dur = math.clamp((start.Position - cf.Position).Magnitude / 420, 0.08, 0.9)
		local val = Instance.new("CFrameValue")
		val.Value = start
		local conn = val:GetPropertyChangedSignal("Value"):Connect(function()
			if hrp and hrp.Parent then hrp.CFrame = val.Value end
		end)
		local tw = TweenService:Create(val, TweenInfo.new(dur, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { Value = cf })
		tw:Play()
		tw.Completed:Wait()
		conn:Disconnect()
		val:Destroy()
	else
		hrp.CFrame = cf
	end
	return true
end

UI:Section(TeleportPage, "Aksi")
addButton(TeleportPage, "Teleport ke Player (void)", T.accent, function()
	local t = resolveTarget()
	local hrp = t and t.Character and t.Character:FindFirstChild("HumanoidRootPart")
	if hrp and teleportTo(hrp.CFrame * CFrame.new(0, 2, 3), "void") then
		notify("Ke " .. t.Name, "ok")
	else
		notify("Target tidak ditemukan", "bad")
	end
end)

addButton(TeleportPage, "Teleport Halus (tween)", Color3.fromRGB(45, 165, 120), function()
	local t = resolveTarget()
	local hrp = t and t.Character and t.Character:FindFirstChild("HumanoidRootPart")
	if hrp and teleportTo(hrp.CFrame * CFrame.new(0, 2, 3), "tween") then
		notify("Tween ke " .. t.Name, "ok")
	else
		notify("Target tidak ditemukan", "bad")
	end
end)

local function tweenCarModel(model, cf, speed)
	local cur = model:GetPivot()
	local dur = math.clamp((cur.Position - cf.Position).Magnitude / (speed or 180), 0.15, 2.5)
	local val = Instance.new("CFrameValue")
	val.Value = cur
	local conn = val:GetPropertyChangedSignal("Value"):Connect(function()
		if model and model.Parent then model:PivotTo(val.Value) end
	end)
	local tw = TweenService:Create(val, TweenInfo.new(dur, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { Value = cf })
	tw:Play(); tw.Completed:Wait()
	conn:Disconnect(); val:Destroy()
end

local function findEmptyCar()
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if obj:IsA("VehicleSeat") and not obj.Occupant then
			local model = obj:FindFirstAncestorOfClass("Model")
			if model then
				for _, s in ipairs(model:GetDescendants()) do
					if s:IsA("Seat") and not s:IsA("VehicleSeat") and not s.Occupant then
						return model
					end
				end
			end
		end
	end
end

addButton(TeleportPage, "Tarik Mobil ke Sini", Color3.fromRGB(215, 125, 45), function()
	local hrp = getHRP()
	if not hrp then return end
	local car = findEmptyCar()
	if car then
		tweenCarModel(car, hrp.CFrame * CFrame.new(0, 3, -10), 220)
		notify("Mobil ditarik", "ok")
	else
		notify("Mobil tidak ada", "bad")
	end
end)

---------------------------------------------------------------------
-- AMBIL ITEM
---------------------------------------------------------------------
UI:Section(ItemPage, "Pencarian")
local ItemSearchBox = UI:Textbox(ItemPage, "Filter item...")

local function bringItem(obj)
	local hrp = getHRP()
	if not hrp or not obj or not obj.Parent then return end
	if obj:IsA("Tool") then
		if not obj:IsDescendantOf(Workspace) then
			pcall(function() obj:Clone().Parent = LocalPlayer:WaitForChild("Backpack") end)
			return
		end
		local handle = obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart")
		if handle then
			handle.CFrame = hrp.CFrame
			if firetouchinterest then
				pcall(function()
					firetouchinterest(hrp, handle, 0)
					firetouchinterest(hrp, handle, 1)
				end)
			end
		end
	elseif obj:IsA("ProximityPrompt") or obj:IsA("ClickDetector") then
		local pp = obj.Parent:IsA("BasePart") and obj.Parent or obj.Parent:FindFirstChildWhichIsA("BasePart")
		if pp then
			local old = hrp.CFrame
			hrp.CFrame = pp.CFrame * CFrame.new(0, 2, 0)
			task.wait(0.12)
			if obj:IsA("ProximityPrompt") and fireproximityprompt then pcall(fireproximityprompt, obj) end
			if obj:IsA("ClickDetector") and fireclickdetector then pcall(fireclickdetector, obj) end
			task.wait(0.12)
			hrp.CFrame = old
		end
	end
end

local ItemHolder = new("Frame", { Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1, LayoutOrder = 10 }, ItemPage)
ItemHolder.AutomaticSize = Enum.AutomaticSize.Y
new("UIListLayout", { Padding = UDim.new(0, 5) }, ItemHolder)

local function refreshItems()
	for _, c in ipairs(ItemHolder:GetChildren()) do
		if c:IsA("TextButton") then c:Destroy() end
	end
	local filter = ItemSearchBox.Text:lower()
	local found = {}
	for _, root in ipairs({ Workspace, RS }) do
		for _, obj in ipairs(root:GetDescendants()) do
			if obj:IsA("Tool") and not Players:GetPlayerFromCharacter(obj.Parent) then
				if filter == "" or obj.Name:lower():find(filter) then
					table.insert(found, { name = obj.Name .. " [" .. root.Name .. "]", inst = obj })
				end
			elseif obj:IsA("ProximityPrompt") and root == Workspace then
				local n = (obj.ObjectText ~= "" and obj.ObjectText) or obj.Parent.Name
				if filter == "" or n:lower():find(filter) then
					table.insert(found, { name = n .. " [Prompt]", inst = obj })
				end
			end
		end
	end
	for _, d in ipairs(found) do
		local b = new("TextButton", {
			Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = T.line, Font = Enum.Font.GothamSemibold,
			TextSize = 11, TextColor3 = Color3.fromRGB(235, 245, 255), Text = "Bring: " .. d.name
		}, ItemHolder)
		corner(b, 6)
		b.MouseButton1Click:Connect(function()
			bringItem(d.inst)
			b.Text = "Diambil: " .. d.name
			b.BackgroundColor3 = Color3.fromRGB(45, 160, 90)
		end)
	end
end

addButton(ItemPage, "Scan Map & Storage", Color3.fromRGB(120, 70, 210), refreshItems)
ItemSearchBox:GetPropertyChangedSignal("Text"):Connect(refreshItems)

---------------------------------------------------------------------
-- TIM
---------------------------------------------------------------------
local function switchTeam(target)
	local name = typeof(target) == "Instance" and target.Name or tostring(target)
	local teamObj = typeof(target) == "Instance" and target or nil
	if not teamObj then
		for _, t in ipairs(Teams:GetTeams()) do
			if t.Name:lower():find(name:lower()) then teamObj = t break end
		end
	end
	local hrp, hum = getHRP(), getHum()
	if name:lower():find("criminal") then
		if teamObj then LocalPlayer.Team = teamObj end
		if hrp and hum then
			local pad
			for _, o in ipairs(Workspace:GetDescendants()) do
				if o:IsA("BasePart") and o.Name:lower():find("crim") then pad = o break end
			end
			hrp.CFrame = pad and (pad.CFrame + Vector3.new(0, 4, 0)) or (hrp.CFrame + Vector3.new(1500, 50, 1500))
			task.wait(0.8)
			hum.Health = 0
		end
		notify("Criminal (auto respawn)", "ok")
		return
	end
	for _, remote in ipairs(RS:GetDescendants()) do
		if remote:IsA("RemoteEvent") or remote:IsA("RemoteFunction") then
			local rn = remote.Name:lower()
			if rn:find("team") or rn:find("role") or rn:find("job") then
				pcall(function()
					if remote:IsA("RemoteEvent") then
						if teamObj then remote:FireServer(teamObj) end
						remote:FireServer(name)
					else
						if teamObj then remote:InvokeServer(teamObj) end
						remote:InvokeServer(name)
					end
				end)
			end
		end
	end
	if teamObj then
		LocalPlayer.Team = teamObj
		LocalPlayer.TeamColor = teamObj.TeamColor
	end
	if hrp then
		for _, o in ipairs(Workspace:GetDescendants()) do
			local matchSpawn = o:IsA("SpawnLocation") and teamObj and o.TeamColor == teamObj.TeamColor
			local matchName = o.Name:lower():find(name:lower())
			if matchSpawn or matchName then
				hrp.CFrame = o.CFrame + Vector3.new(0, 3.5, 0)
				break
			end
		end
	end
	notify("Pindah ke " .. name, "ok")
end

local function buildTeams()
	for _, c in ipairs(TeamPage:GetChildren()) do
		if c:IsA("TextButton") then c:Destroy() end
	end
	local list = Teams:GetTeams()
	if #list > 0 then
		for _, t in ipairs(list) do
			if not t.Name:lower():find("guard") then
				addButton(TeamPage, "Pilih Tim: " .. t.Name, t.TeamColor.Color, function() switchTeam(t) end)
			end
		end
	else
		addButton(TeamPage, "Jadi Criminal (auto respawn)", Color3.fromRGB(200, 60, 60), function() switchTeam("Criminal") end)
		addButton(TeamPage, "Jadi Inmate", Color3.fromRGB(220, 125, 40), function() switchTeam("Inmate") end)
	end
end

UI:Section(TeamPage, "Pilih Tim")
buildTeams()

---------------------------------------------------------------------
-- STEALTH / INFO
---------------------------------------------------------------------
UI:Section(StealthPage, "Status Proteksi")
new("TextLabel", {
	Size = UDim2.new(1, 0, 0, 54), BackgroundColor3 = T.card, Font = F, TextSize = 10.5,
	TextColor3 = T.muted, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
	Text = "  Hook: " .. (hookmm and "aktif" or "tidak tersedia") ..
		"   |   checkcaller: " .. (checkcaller and "ada" or "fallback") ..
		"   |   cloneref: " .. (cloneref and "ada" or "fallback")
}, StealthPage)

UI:Section(StealthPage, "Aksi Cepat")
addButton(StealthPage, "Matikan Semua Fitur", T.warn, function()
	Stealth.Speed, Stealth.Jump, Stealth.Silent = false, false, false
	AimCfg.on, aimHeld = false, false
	setFovCircle(0, false)
	if speedLoop then speedLoop:Disconnect() speedLoop = nil end
	local hum = getHum()
	if hum then
		hum.WalkSpeed = 16
		hum.JumpPower = 50
	end
	notify("Semua fitur dimatikan", "warn")
end)

addButton(StealthPage, "Unload Panel", T.bad, function()
	if type(getgenv().PrisonPanelUnload) == "function" then
		pcall(getgenv().PrisonPanelUnload)
	end
end)

openHook = function()
	refreshItems()
	buildTeams()
end

---------------------------------------------------------------------
-- UNLOAD
---------------------------------------------------------------------
getgenv().PrisonPanelUnload = function()
	pcall(function()
		if speedLoop then speedLoop:Disconnect() end
		if infJumpConn then infJumpConn:Disconnect() end
		if noclipConn then noclipConn:Disconnect() end
		if flyConn then flyConn:Disconnect() end
		if flyGyro then flyGyro:Destroy() end
		if flyVel then flyVel:Destroy() end
		Stealth.Speed, Stealth.Jump, Stealth.Silent = false, false, false
		AimCfg.on, aimHeld = false, false
		local hum = getHum()
		if hum then
			hum.WalkSpeed = 16
			hum.JumpPower = 50
			hum.PlatformStand = false
		end
		pcall(function() gui:Destroy() end)
	end)
end

notify("Panel dimuat", "ok")
setStatus("ready", "ok")