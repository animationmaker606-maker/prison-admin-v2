--=============================================================
--  VENICE HUB :: BLOX FRUITS  v1.2  (full build)
--  GUI layer diadaptasi dari animationmaker606-maker/prison-admin-v2
--  Isi SCRIPT_URL dengan URL raw file ini agar server-hop bisa resume.
--=============================================================
local SCRIPT_URL = ""

if getgenv().VeniceUnload then pcall(getgenv().VeniceUnload) end

local P   = game:GetService("Players")
local RS  = game:GetService("RunService")
local TS  = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local REP = game:GetService("ReplicatedStorage")
local TP  = game:GetService("TeleportService")
local H   = game:GetService("HttpService")
local ST  = game:GetService("Stats")
local VU  = game:GetService("VirtualUser")
local VIM = game:GetService("VirtualInputManager")
local LGT = game:GetService("Lighting")

local lp     = P.LocalPlayer
local unpack = table.unpack or unpack
local new, tw

local function rs(n)
	local s = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
	local o = {}
	for i = 1, n do o[i] = s:sub(math.random(#s), math.random(#s)) end
	return table.concat(o)
end

--=============================================================
--  THEME
--=============================================================
local T = {
	base = Color3.fromRGB(13,14,18), surf = Color3.fromRGB(19,21,26),
	card = Color3.fromRGB(25,28,34), card2 = Color3.fromRGB(33,36,44),
	line = Color3.fromRGB(46,50,60), text = Color3.fromRGB(238,241,246),
	muted = Color3.fromRGB(148,155,168), dim = Color3.fromRGB(98,105,118),
	acc = Color3.fromRGB(124,92,255), acc2 = Color3.fromRGB(56,200,255),
	ok = Color3.fromRGB(72,200,122), bad = Color3.fromRGB(236,88,88),
	warn = Color3.fromRGB(240,182,72),
}
local F, FB = Enum.Font.GothamMedium, Enum.Font.GothamBold

new = function(c, p, par)
	local o = Instance.new(c)
	for k, v in pairs(p or {}) do o[k] = v end
	if par then o.Parent = par end
	return o
end

local function cr(o, r) return new("UICorner", { CornerRadius = UDim.new(0, r or 8) }, o) end
local function sk(o, c, t)
	return new("UIStroke", { Color = c or T.line, Thickness = t or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = 0.35 }, o)
end
local function gr(o, a, b, r)
	return new("UIGradient", { Color = ColorSequence.new(a, b), Rotation = r or 0 }, o)
end

tw = function(o, t, g, s, d)
	local w = TS:Create(o, TweenInfo.new(t, s or Enum.EasingStyle.Quad, d or Enum.EasingDirection.Out), g)
	w:Play()
	return w
end

local function rip(b)
	local p = b:FindFirstChild("__r")
	if p then p:Destroy() end
	local c = new("Frame", { Name = "__r", AnchorPoint = Vector2.new(.5,.5),
		BackgroundColor3 = Color3.new(1,1,1), BackgroundTransparency = .7,
		Size = UDim2.fromOffset(8,8), Position = UDim2.fromScale(.5,.5), ZIndex = b.ZIndex + 3 }, b)
	cr(c, 999)
	tw(c, .5, { Size = UDim2.fromOffset(b.AbsoluteSize.X * 1.7, b.AbsoluteSize.X * 1.7), BackgroundTransparency = 1 })
	task.delay(.55, function() if c then c:Destroy() end end)
end

local function prs(o)
	local s = o:FindFirstChild("__p") or new("UIScale", { Name = "__p" }, o)
	tw(s, .08, { Scale = .94 })
	task.delay(.09, function() tw(s, .22, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out) end)
end

local function drg(f, h)
	local on, sx, sy, st = false, 0, 0, nil
	h.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			on = true; st = f.Position; sx, sy = i.Position.X, i.Position.Y
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if not on then return end
		if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
			local d = i.Position - Vector3.new(sx, sy, 0)
			local np = UDim2.new(st.X.Scale, st.X.Offset + d.X, st.Y.Scale, st.Y.Offset + d.Y)
			local vp = workspace.CurrentCamera.ViewportSize
			f.Position = UDim2.new(0, math.clamp(np.X.Offset, 0, math.max(0, vp.X - f.AbsoluteSize.X)),
				0, math.clamp(np.Y.Offset, 0, math.max(0, vp.Y - f.AbsoluteSize.Y)))
		end
	end)
	UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then on = false end
	end)
end

--=============================================================
--  CONFIG
--=============================================================
local CFG = {
	autoFarm = false, autoAttack = true, autoQuest = false, autoBeli = false,
	autoHaki = false, bringMobs = false, farmRange = 220, attackDelay = .12,
	autoBoss = false, bossName = "(semua HP tinggi)", bossMinHP = 5000, bossRange = 450, bossHop = false,
	autoRaid = false, raidChip = "Flame",
	autoMastery = false, masteryWeapon = "", masterySkills = true, skillInterval = .9,
	weapon = "", autoEquip = false, autoBuySword = false, autoBuyGun = false, autoBuyStyle = false, swords = {},
	detectFruits = {}, autoTweenFruit = false, autoStore = false,
	autoGacha = false, gachaDelay = 2, gachaMinBeli = 500000,
	autoStat = false, statPriority = { "Melee", "Defense", "Sword", "Blox Fruit", "Gun" },
	tweenSpeed = 240, antiAfk = true, walkSpeed = 0, jumpPower = 0,
	fullBright = false, noClip = false, autoChest = false,
	stealth = false, jitter = true, adaptive = true, rateLimit = .09, antiRubber = true,
	fov = true, debug = false,
}

local SAFE = { stealth = false, jitter = true, adaptive = true, rateLimit = .09, antiRubber = true }
local function sm() return SAFE.stealth and 1.8 or 1 end
local function png()
	local o, v = pcall(function() return ST.Network.ServerStatsItem["Data Ping"]:GetValue() end)
	return o and v or 90
end
local function sd(b)
	local d = b * sm()
	if SAFE.adaptive then d = d + math.clamp(png() / 1400, 0, .22) end
	if SAFE.jitter then d = d * (.85 + math.random() * .3) end
	return math.max(d, .04)
end

--=============================================================
--  GAME LAYER
--=============================================================
local function rm()
	local r = REP:FindFirstChild("Remotes")
	return r and r:FindFirstChild("CommF_")
end

local li = {}
local function inv(...)
	local r = rm()
	if not r then return nil end
	local a = { ... }
	local k = tostring(a[1])
	local m = SAFE.rateLimit * sm()
	local n = os.clock()
	if li[k] and (n - li[k]) < m then task.wait(m - (n - li[k])) end
	li[k] = os.clock()
	local o, res = pcall(function() return r:InvokeServer(unpack(a)) end)
	return o and res or nil
end

local function ch() return lp.Character end
local function hu() local c = ch() return c and c:FindFirstChildOfClass("Humanoid") end
local function rt() local c = ch() return c and c:FindFirstChild("HumanoidRootPart") end

local tc, lastTp
local function tto(p, sp)
	local r = rt()
	if not r then return end
	local d = (r.Position - p).Magnitude
	local t = math.clamp(d / math.max(sp or CFG.tweenSpeed, 20), .05, 8) * sm()
	if tc then pcall(function() tc:Cancel() end) end
	local w = TS:Create(r, TweenInfo.new(t, Enum.EasingStyle.Linear), { CFrame = CFrame.new(p) })
	w:Play()
	tc = w
	lastTp = p
end

local function atk()
	local c = ch()
	if not c then return end
	local t = c:FindFirstChildOfClass("Tool")
	if t then pcall(function() t:Activate() end) end
end

local function key(k)
	pcall(function()
		VIM:SendKeyEvent(true, k, false, game)
		task.wait(.04)
		VIM:SendKeyEvent(false, k, false, game)
	end)
end

local function alive(m)
	local h = m:FindFirstChildOfClass("Humanoid")
	return h and h.Health > 0
end

local function enemies(rg)
	local o = {}
	local r = rt()
	if not r then return o end
	local f = workspace:FindFirstChild("Enemies")
	if not f then return o end
	for _, v in ipairs(f:GetChildren()) do
		local h = v:FindFirstChild("HumanoidRootPart")
		if h and alive(v) then
			local d = (h.Position - r.Position).Magnitude
			if d <= rg then table.insert(o, { model = v, hrp = h, dist = d }) end
		end
	end
	table.sort(o, function(a, b) return a.dist < b.dist end)
	return o
end

local function beli()
	local l = lp:FindFirstChild("leaderstats")
	local v = l and l:FindFirstChild("Beli")
	return v and v.Value or 0
end

local function lvl()
	local l = lp:FindFirstChild("leaderstats")
	local v = l and l:FindFirstChild("Level")
	return v and v.Value or 0
end

local function pts()
	for _, s in ipairs({ lp:FindFirstChild("Data"), lp:FindFirstChild("leaderstats") }) do
		if s then
			for _, n in ipairs({ "Points", "StatPoints", "Point" }) do
				local v = s:FindFirstChild(n)
				if v and v:IsA("NumberValue") then return v.Value end
			end
		end
	end
	return 0
end

local function own(n)
	local b = lp:FindFirstChild("Backpack")
	local c = ch()
	if b and b:FindFirstChild(n) then return true end
	if c and c:FindFirstChild(n) then return true end
	return false
end

local function eq(n)
	if n == "" then return end
	local b = lp:FindFirstChild("Backpack")
	local c = ch()
	local t = b and b:FindFirstChild(n)
	if not t and c then t = c:FindFirstChild(n) end
	local h = hu()
	if t and h then pcall(function() h:EquipTool(t) end) end
end

local function npc(pat)
	local f = workspace:FindFirstChild("NPCs")
	if not f then return nil end
	for _, n in ipairs(f:GetChildren()) do
		if n.Name:lower():find(pat:lower(), 1, true) and n:FindFirstChild("HumanoidRootPart") then return n end
	end
	return nil
end

--=============================================================
--  DATA
--=============================================================
local ISL = {
	{ "Starter Island", Vector3.new(1050,22,1450) }, { "Jungle", Vector3.new(-1300,22,450) },
	{ "Pirate Village", Vector3.new(-1150,22,1080) }, { "Desert", Vector3.new(1180,22,1130) },
	{ "Snow Island", Vector3.new(1380,102,-1300) }, { "Marine Fortress", Vector3.new(-4870,22,4380) },
	{ "Skylands", Vector3.new(-4680,780,-1580) }, { "Fountain City", Vector3.new(5210,400,3800) },
	{ "Kingdom of Rose", Vector3.new(-300,62,6500) }, { "Cursed Ship", Vector3.new(900,128,32800) },
	{ "Port Town", Vector3.new(300,32,3400) }, { "Haunted Castle", Vector3.new(-9400,200,6100) },
	{ "Castle on the Sea", Vector3.new(-5080,320,-3150) }, { "Hydra Island", Vector3.new(5600,1000,1500) },
}
local SW = {
	{ "Katana", 1000, 1, "Sword Dealer" }, { "Cutlass", 1000, 1, "Sword Dealer" },
	{ "Dual Katana", 15000, 2, "L1" }, { "Iron Mace", 25000, 2, "L2" }, { "Triple Katana", 60000, 2, "L3" },
	{ "Longsword", 100000, 2, "Sword Dealer" }, { "Bisento", 1000000, 3, "Sword Dealer" },
	{ "Saddi", 1500000, 3, "Sword Dealer" }, { "Shisui", 1000000, 3, "Sword Dealer" },
	{ "Koko", 1500000, 3, "Sword Dealer" }, { "Dark Blade", 1200000, 3, "Sword Dealer" },
	{ "Saber", 100000, 3, "Saber Expert" }, { "Rengoku", 0, 2, "Sword Dealer" }, { "Yama", 0, 3, "Sword Dealer" },
}
local GUNS = { "Flintlock","Slingshot","Musket","Dual Flintlock","Cannon","Dual Musket","Magma Blaster" }
local STY  = { "Combat","Dark Step","Electric","Water Kung Fu","Dragon Breath","Superhuman","Death Step","Sharkman Karate","Electric Claw","Dragon Talon","Godhuman" }
local CHIPS = { "Flame","Ice","Light","Dough","Phoenix","Swan","Human","Sand","Dark","Spider","Buddha","Rumble","Magma","Quake" }
local BOSSES = {
	"(semua HP tinggi)","Gorilla King","Bobby","Vice Admiral","Saber Expert","The Gorilla","King Snow","Fajita",
	"Smoke Admiral","Cursed Captain","Greybeard","Thunder God","Order","Wysper","Hydra Leader","Stone",
	"Kilo Admiral","Captain Elephant","Beautiful Pirate","Longma","Soul Reaper","Cursed Skeleton","Darkbeard","Phoenix",
}
local FRUITS = {
	"Rocket","Spin","Chop","Spring","Bomb","Smoke","Spike","Flame","Falcon","Ice","Sand","Dark","Diamond","Light",
	"Rubber","Barrier","Magma","Door","Buddha","Love","Spider","Sound","Phoenix","Portal","Rumble","Pain","Blizzard",
	"Gravity","Mammoth","T-Rex","Dough","Shadow","Venom","Control","Spirit","Dragon","Leopard","Kitsune","Gas","Revive",
}

--=============================================================
--  GUI ROOT
--=============================================================
local pg = (pcall(function() return game:GetService("CoreGui") end) and game:GetService("CoreGui")) or lp:WaitForChild("PlayerGui")
local gui = new("ScreenGui", { Name = "Venice_" .. rs(10), ResetOnSpawn = false,
	IgnoreGuiInset = true, DisplayOrder = 9999, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, pg)

local nb = new("Frame", { AnchorPoint = Vector2.new(1,0), Position = UDim2.new(1,-16,0,16),
	Size = UDim2.fromOffset(260,0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 50 }, gui)
new("UIListLayout", { Padding = UDim.new(0,6), SortOrder = Enum.SortOrder.LayoutOrder }, nb)

local function nt(t, k)
	local c = (k == "ok" and T.ok) or (k == "bad" and T.bad) or (k == "warn" and T.warn) or T.acc
	local n = new("Frame", { Size = UDim2.new(1,0,0,34), BackgroundColor3 = T.card,
		BackgroundTransparency = .06, Position = UDim2.fromOffset(40,0), ZIndex = 51 }, nb)
	cr(n, 8); sk(n, T.line)
	new("Frame", { Size = UDim2.new(0,3,1,0), BackgroundColor3 = c, BorderSizePixel = 0, ZIndex = 52 }, n)
	new("TextLabel", { Size = UDim2.new(1,-14,1,0), Position = UDim2.fromOffset(12,0), BackgroundTransparency = 1,
		Font = F, TextSize = 12, TextColor3 = T.text, TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd, Text = t, ZIndex = 52 }, n)
	tw(n, .3, { Position = UDim2.fromOffset(0,0) })
	task.delay(2.6, function()
		if n then
			tw(n, .3, { BackgroundTransparency = 1, Position = UDim2.fromOffset(40,0) })
			task.delay(.32, function() if n then n:Destroy() end end)
		end
	end)
end

--=============================================================
--  FLOATING ICON
--=============================================================
local iw = new("Frame", { AnchorPoint = Vector2.new(0,.5), Position = UDim2.new(0,18,.5,0),
	Size = UDim2.fromOffset(54,54), BackgroundTransparency = 1, ZIndex = 60 }, gui)
local gl = new("Frame", { Size = UDim2.fromScale(1,1), BackgroundColor3 = T.acc,
	BackgroundTransparency = .8, BorderSizePixel = 0, ZIndex = 60 }, iw)
cr(gl, 999); gr(gl, T.acc, T.acc2, 45)
local ic = new("TextButton", { Size = UDim2.fromScale(1,1), BackgroundColor3 = T.surf,
	AutoButtonColor = false, Text = "◈", Font = FB, TextSize = 24, TextColor3 = T.text, ZIndex = 61 }, iw)
cr(ic, 999)
local rg = sk(ic, T.acc, 1.6)
rg.Transparency = .15; gr(rg, T.acc, T.acc2, 45)
local dt = new("Frame", { Size = UDim2.fromOffset(10,10), AnchorPoint = Vector2.new(1,1),
	Position = UDim2.new(1,-2,1,-2), BackgroundColor3 = T.bad, BorderSizePixel = 0, ZIndex = 63 }, ic)
cr(dt, 999); sk(dt, T.base, 1)
drg(iw, ic)

task.spawn(function()
	while gui.Parent do
		tw(gl, .9, { BackgroundTransparency = .93, Size = UDim2.fromScale(1.12,1.12) }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
		tw(rg, .9, { Transparency = .55 }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
		task.wait(.95)
		tw(gl, .9, { BackgroundTransparency = .76, Size = UDim2.fromScale(1,1) }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
		tw(rg, .9, { Transparency = .15 }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
		task.wait(.95)
	end
end)
task.spawn(function()
	while gui.Parent do
		rg.Rotation = 0
		tw(rg, 3, { Rotation = 360 }, Enum.EasingStyle.Linear)
		task.wait(3.05)
	end
end)

--=============================================================
--  WINDOW
--=============================================================
local win = new("Frame", { AnchorPoint = Vector2.new(0,.5), Position = UDim2.new(0,118,.5,0),
	Size = UDim2.fromOffset(556,318), BackgroundTransparency = 1, Visible = false, ZIndex = 40 }, gui)
local ws = new("UIScale", { Scale = .9 }, win)
new("UIAspectRatioConstraint", { AspectRatio = 16/9, AspectType = Enum.AspectType.FitWithinMaxSize }, win)

local sh = new("Frame", { Size = UDim2.fromScale(1,1), BackgroundColor3 = T.base,
	BackgroundTransparency = .02, BorderSizePixel = 0, ZIndex = 40 }, win)
cr(sh, 14); sk(sh, T.line, 1)
gr(sh, Color3.fromRGB(24,26,33), T.base, 90).Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0,.55), NumberSequenceKeypoint.new(1,1) })

local hd = new("Frame", { Size = UDim2.new(1,0,0,46), BackgroundTransparency = 1, ZIndex = 41 }, sh)
drg(win, hd)

local lg = new("Frame", { Size = UDim2.fromOffset(28,28), Position = UDim2.fromOffset(14,9),
	BackgroundColor3 = T.acc, BorderSizePixel = 0, ZIndex = 42 }, hd)
cr(lg, 8); gr(lg, T.acc, T.acc2, 45)
new("TextLabel", { Size = UDim2.fromScale(1,1), BackgroundTransparency = 1, Text = "V",
	Font = FB, TextSize = 15, TextColor3 = Color3.new(1,1,1), ZIndex = 43 }, lg)
new("TextLabel", { Size = UDim2.fromOffset(200,16), Position = UDim2.fromOffset(50,8), BackgroundTransparency = 1,
	Font = FB, TextSize = 13, TextColor3 = T.text, TextXAlignment = Enum.TextXAlignment.Left,
	Text = "VENICE HUB", ZIndex = 42 }, hd)
new("TextLabel", { Size = UDim2.fromOffset(200,14), Position = UDim2.fromOffset(50,24), BackgroundTransparency = 1,
	Font = F, TextSize = 10, TextColor3 = T.dim, TextXAlignment = Enum.TextXAlignment.Left,
	Text = "blox fruits :: stealth", ZIndex = 42 }, hd)

local chip = new("Frame", { Size = UDim2.fromOffset(46,18), Position = UDim2.new(1,-104,0,14),
	BackgroundColor3 = T.card, ZIndex = 42 }, hd)
cr(chip, 5); sk(chip, T.line)
new("TextLabel", { Size = UDim2.fromScale(1,1), BackgroundTransparency = 1, Text = "R-SHIFT",
	Font = F, TextSize = 8, TextColor3 = T.dim, ZIndex = 43 }, chip)

local cb = new("TextButton", { Size = UDim2.fromOffset(24,24), Position = UDim2.new(1,-38,0,11),
	BackgroundColor3 = T.card, Text = "✕", Font = FB, TextSize = 11, TextColor3 = T.muted,
	AutoButtonColor = false, ZIndex = 42 }, hd)
cr(cb, 6); sk(cb, T.line)
cb.MouseEnter:Connect(function() tw(cb, .15, { BackgroundColor3 = T.bad, TextColor3 = Color3.new(1,1,1) }) end)
cb.MouseLeave:Connect(function() tw(cb, .15, { BackgroundColor3 = T.card, TextColor3 = T.muted }) end)

local rail = new("Frame", { Size = UDim2.new(0,48,1,-74), Position = UDim2.fromOffset(0,46),
	BackgroundTransparency = 1, ZIndex = 41 }, sh)
new("UIListLayout", { Padding = UDim.new(0,3), HorizontalAlignment = Enum.HorizontalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder }, rail)
new("UIPadding", { PaddingTop = UDim.new(0,6) }, rail)

local ind = new("Frame", { Size = UDim2.fromOffset(3,20), Position = UDim2.fromOffset(2,6),
	BackgroundColor3 = T.acc, BorderSizePixel = 0, ZIndex = 44 }, sh)
cr(ind, 999)

local sb = new("Frame", { Size = UDim2.new(1,0,0,22), Position = UDim2.new(0,0,1,-22),
	BackgroundColor3 = T.surf, BackgroundTransparency = .4, ZIndex = 41 }, sh)
new("UICorner", { CornerRadius = UDim.new(0,14) }, sb)
local sdot = new("Frame", { Size = UDim2.fromOffset(7,7), Position = UDim2.fromOffset(14,8),
	BackgroundColor3 = T.ok, BorderSizePixel = 0, ZIndex = 42 }, sb)
cr(sdot, 999)
local slb = new("TextLabel", { Size = UDim2.fromOffset(200,22), Position = UDim2.fromOffset(26,0),
	BackgroundTransparency = 1, Font = F, TextSize = 10, TextColor3 = T.muted,
	TextXAlignment = Enum.TextXAlignment.Left, Text = "idle", ZIndex = 42 }, sb)
local plb = new("TextLabel", { Size = UDim2.fromOffset(80,22), Position = UDim2.new(1,-90,0,0),
	BackgroundTransparency = 1, Font = F, TextSize = 9, TextColor3 = T.dim,
	TextXAlignment = Enum.TextXAlignment.Right, Text = "ping --", ZIndex = 42 }, sb)

local function sst(t, k)
	slb.Text = t
	sdot.BackgroundColor3 = (k == "bad" and T.bad) or (k == "warn" and T.warn) or (k == "ok" and T.ok) or T.muted
end

local fh = new("Frame", { AnchorPoint = Vector2.new(.5,.5), Position = UDim2.fromScale(.5,.5),
	Size = UDim2.fromOffset(440,440), BackgroundTransparency = 1, Visible = false, ZIndex = 5 }, gui)
local fr = new("Frame", { Size = UDim2.fromScale(1,1), BackgroundTransparency = 1, BorderSizePixel = 0 }, fh)
cr(fr, 999)
local fstroke = sk(fr, T.acc, 1)
fstroke.Transparency = .65
local function fov(r, v) fh.Visible = v; fh.Size = UDim2.fromOffset(r * 2, r * 2) end

--=============================================================
--  WIDGETS
--=============================================================
local UI = {}
local tabs = {}
local active
local selectTab
local hopTo

local function cbase(par, h)
	local c = new("Frame", { Size = UDim2.new(1,-12,0,h or 34), BackgroundColor3 = T.card,
		BackgroundTransparency = .25, ZIndex = 2 }, par)
	cr(c, 8); sk(c, T.line)
	return c
end

function UI:Section(p, t)
	local h = new("Frame", { Size = UDim2.new(1,-12,0,22), BackgroundTransparency = 1, ZIndex = 2 }, p)
	new("TextLabel", { Size = UDim2.new(1,-10,1,0), Position = UDim2.fromOffset(4,0), BackgroundTransparency = 1,
		Font = FB, TextSize = 9, TextColor3 = T.dim, TextXAlignment = Enum.TextXAlignment.Left,
		Text = string.upper(t), ZIndex = 2 }, h)
end

function UI:Label(p, t)
	local h = new("Frame", { Size = UDim2.new(1,-12,0,0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1, ZIndex = 2 }, p)
	new("TextLabel", { Size = UDim2.new(1,-10,0,0), AutomaticSize = Enum.AutomaticSize.Y,
		Position = UDim2.fromOffset(4,0), BackgroundTransparency = 1, Font = F, TextSize = 10,
		TextWrapped = true, TextColor3 = T.dim, TextXAlignment = Enum.TextXAlignment.Left, Text = t, ZIndex = 2 }, h)
end

function UI:Toggle(p, t, d, f)
	local v = d or false
	local c = cbase(p, 34)
	new("TextLabel", { Size = UDim2.new(1,-60,1,0), Position = UDim2.fromOffset(12,0), BackgroundTransparency = 1,
		Font = F, TextSize = 11, TextColor3 = T.text, TextXAlignment = Enum.TextXAlignment.Left,
		Text = t, ZIndex = 3 }, c)
	local pl = new("Frame", { Size = UDim2.fromOffset(32,18), Position = UDim2.new(1,-44,.5,-9),
		BackgroundColor3 = T.card2, BorderSizePixel = 0, ZIndex = 3 }, c)
	cr(pl, 999)
	local kn = new("Frame", { Size = UDim2.fromOffset(12,12), Position = UDim2.fromOffset(3,3),
		BackgroundColor3 = T.dim, BorderSizePixel = 0, ZIndex = 4 }, pl)
	cr(kn, 999)
	local function r()
		tw(pl, .16, { BackgroundColor3 = v and T.ok or T.card2 })
		tw(kn, .16, { Position = v and UDim2.fromOffset(17,3) or UDim2.fromOffset(3,3),
			BackgroundColor3 = v and Color3.new(1,1,1) or T.dim })
	end
	r()
	local hit = new("TextButton", { Size = UDim2.fromScale(1,1), BackgroundTransparency = 1, Text = "", ZIndex = 5 }, c)
	hit.MouseButton1Click:Connect(function()
		v = not v; r()
		if f then f(v) end
	end)
end

function UI:Step(p, l, d, st, mn, mx, f)
	local v = d
	local c = cbase(p, 34)
	new("TextLabel", { Size = UDim2.new(1,-110,1,0), Position = UDim2.fromOffset(12,0), BackgroundTransparency = 1,
		Font = F, TextSize = 11, TextColor3 = T.muted, TextXAlignment = Enum.TextXAlignment.Left,
		Text = l, ZIndex = 3 }, c)
	local mi = new("TextButton", { Size = UDim2.fromOffset(20,20), Position = UDim2.new(1,-92,.5,-10),
		BackgroundColor3 = T.card2, Text = "−", Font = FB, TextSize = 12, TextColor3 = T.bad,
		AutoButtonColor = false, ZIndex = 3 }, c)
	cr(mi, 5)
	local vl = new("TextLabel", { Size = UDim2.fromOffset(38,20), Position = UDim2.new(1,-68,.5,-10),
		BackgroundTransparency = 1, Font = FB, TextSize = 11, TextColor3 = T.text, Text = tostring(v), ZIndex = 3 }, c)
	local pl = new("TextButton", { Size = UDim2.fromOffset(20,20), Position = UDim2.new(1,-28,.5,-10),
		BackgroundColor3 = T.card2, Text = "+", Font = FB, TextSize = 12, TextColor3 = T.ok,
		AutoButtonColor = false, ZIndex = 3 }, c)
	cr(pl, 5)
	local function set(n)
		v = math.clamp(n, mn, mx)
		vl.Text = tostring(v)
		if f then f(v) end
	end
	mi.MouseButton1Click:Connect(function() prs(mi); set(v - st) end)
	pl.MouseButton1Click:Connect(function() prs(pl); set(v + st) end)
end

function UI:Btn(p, t, col, f)
	local c = new("TextButton", { Size = UDim2.new(1,-12,0,30), BackgroundColor3 = col or T.card,
		BackgroundTransparency = .15, Text = t, Font = FB, TextSize = 11, TextColor3 = T.text,
		AutoButtonColor = false, ZIndex = 2 }, p)
	cr(c, 8)
	local s = sk(c, T.line)
	local sw = new("Frame", { Size = UDim2.new(0,0,1,0), BackgroundColor3 = T.acc2,
		BackgroundTransparency = .85, BorderSizePixel = 0, ZIndex = 1 }, c)
	cr(sw, 8)
	c.MouseEnter:Connect(function() tw(sw, .25, { Size = UDim2.new(1,0,1,0) }); tw(s, .2, { Transparency = 0 }) end)
	c.MouseLeave:Connect(function() tw(sw, .25, { Size = UDim2.new(0,0,1,0) }); tw(s, .2, { Transparency = .35 }) end)
	c.MouseButton1Click:Connect(function() rip(c); prs(c); if f then f() end end)
end

function UI:Box(p, ph, d, f)
	local c = cbase(p, 30)
	local b = new("TextBox", { Size = UDim2.new(1,-20,1,0), Position = UDim2.fromOffset(12,0),
		BackgroundTransparency = 1, Font = F, TextSize = 11, TextColor3 = T.text, PlaceholderColor3 = T.dim,
		PlaceholderText = ph, Text = d or "", TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false, ZIndex = 3 }, c)
	local s = c:FindFirstChildOfClass("UIStroke")
	b.Focused:Connect(function() if s then tw(s, .15, { Color = T.acc, Transparency = 0 }) end end)
	b.FocusLost:Connect(function(e)
		if s then tw(s, .15, { Color = T.line, Transparency = .35 }) end
		if f then f(b.Text, e) end
	end)
end

function UI:Drop(p, l, opts, d, f)
	local v = d or opts[1] or ""
	local c = cbase(p, 34)
	new("TextLabel", { Size = UDim2.new(1,-110,1,0), Position = UDim2.fromOffset(12,0), BackgroundTransparency = 1,
		Font = F, TextSize = 11, TextColor3 = T.muted, TextXAlignment = Enum.TextXAlignment.Left,
		Text = l, ZIndex = 3 }, c)
	local bt = new("TextButton", { Size = UDim2.fromOffset(96,20), Position = UDim2.new(1,-104,.5,-10),
		BackgroundColor3 = T.card2, Text = v, Font = F, TextSize = 10, TextColor3 = T.text,
		AutoButtonColor = false, ZIndex = 3 }, c)
	cr(bt, 5)
	local s = sk(bt, T.line)
	local ls = new("Frame", { Size = UDim2.new(1,0,0,0), BackgroundColor3 = T.surf,
		ClipsDescendants = true, ZIndex = 4, Position = UDim2.new(0,0,1,2) }, c)
	cr(ls, 6)
	local sc = new("ScrollingFrame", { Size = UDim2.fromScale(1,1), BackgroundTransparency = 1, ScrollBarThickness = 3,
		CanvasSize = UDim2.new(0,0,0,0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 5 }, ls)
	new("UIListLayout", { Padding = UDim.new(0,2), SortOrder = Enum.SortOrder.LayoutOrder }, sc)
	local op = false
	local function so(x)
		op = x
		tw(ls, .18, { Size = UDim2.new(1,0,0, x and math.min(#opts * 20 + 6, 110) or 0) })
		if s then tw(s, .15, { Color = x and T.acc or T.line }) end
	end
	for _, o in ipairs(opts) do
		local ob = new("TextButton", { Size = UDim2.new(1,-6,0,18), BackgroundColor3 = T.card,
			BackgroundTransparency = .4, Text = o, Font = F, TextSize = 10, TextColor3 = T.muted,
			AutoButtonColor = false, ZIndex = 5 }, sc)
		cr(ob, 4)
		ob.MouseEnter:Connect(function() tw(ob, .12, { TextColor3 = T.text }) end)
		ob.MouseLeave:Connect(function() tw(ob, .12, { TextColor3 = T.muted }) end)
		ob.MouseButton1Click:Connect(function()
			v = o; bt.Text = o; so(false)
			if f then f(o) end
		end)
	end
	bt.MouseButton1Click:Connect(function() prs(bt); so(not op) end)
end

function UI:Tab(n, g)
	local b = new("TextButton", { Size = UDim2.fromOffset(38,38), BackgroundColor3 = T.surf,
		BackgroundTransparency = .4, Text = "", AutoButtonColor = false, ZIndex = 42 }, rail)
	cr(b, 9)
	local gl2 = new("TextLabel", { Size = UDim2.fromScale(1,1), BackgroundTransparency = 1, Text = g,
		Font = FB, TextSize = 15, TextColor3 = T.dim, ZIndex = 43 }, b)
	b.MouseEnter:Connect(function() if active ~= n then tw(b, .12, { BackgroundTransparency = .15 }) end end)
	b.MouseLeave:Connect(function() if active ~= n then tw(b, .12, { BackgroundTransparency = .4 }) end end)
	local page = new("CanvasGroup", { Size = UDim2.new(1,-62,1,0), Position = UDim2.fromOffset(60,0),
		BackgroundTransparency = 1, Visible = false, ZIndex = 2 }, sh)
	local sc = new("ScrollingFrame", { Size = UDim2.fromScale(1,1), BackgroundTransparency = 1, ScrollBarThickness = 3,
		CanvasSize = UDim2.new(0,0,0,0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 2 }, page)
	new("UIListLayout", { Padding = UDim.new(0,5), SortOrder = Enum.SortOrder.LayoutOrder }, sc)
	new("UIPadding", { PaddingTop = UDim.new(0,4), PaddingBottom = UDim.new(0,8) }, sc)
	b.MouseButton1Click:Connect(function() prs(b); selectTab(n) end)
	tabs[n] = { btn = b, glyph = gl2, page = page }
	return sc
end

selectTab = function(n)
	if active == n then return end
	active = n
	for tn, td in pairs(tabs) do
		local on = tn == n
		tw(td.btn, .15, { BackgroundColor3 = on and T.card or T.surf, BackgroundTransparency = on and 0 or .4 })
		tw(td.glyph, .15, { TextColor3 = on and T.acc or T.dim })
		if on then
			td.page.Visible = true
			td.page.GroupTransparency = 1
			td.page.Position = UDim2.fromOffset(74,0)
			tw(td.page, .22, { GroupTransparency = 0, Position = UDim2.fromOffset(60,0) })
			tw(ind, .2, { Position = UDim2.fromOffset(2, td.btn.AbsolutePosition.Y - rail.AbsolutePosition.Y) },
				Enum.EasingStyle.Quart)
			task.delay(.24, function() if active ~= tn then td.page.Visible = false end end)
		end
	end
	sst(n .. " :: ready", "ok")
end

local pw = new("Frame", { Size = UDim2.new(1,0,1,-68), Position = UDim2.fromOffset(0,46),
	BackgroundTransparency = 1, ZIndex = 1 }, sh)

--=============================================================
--  LOGIC CORE
--=============================================================
local RUN = true
local seen = {}
local quest = nil
local bossT = nil
local raidOn = false
local raidIdle = 0
local bossIdle = 0

local function loop(i, f)
	task.spawn(function()
		while RUN and gui.Parent do
			local o, e = pcall(f)
			if not o and CFG.debug then warn(e) end
			task.wait(i)
		end
	end)
end

local function findBoss()
	local r = rt()
	if not r then return nil end
	local best, bd = nil, math.huge
	for _, fn in ipairs({ "Enemies", "Bosses" }) do
		local f = workspace:FindFirstChild(fn)
		if f then
			for _, m in ipairs(f:GetChildren()) do
				local h = m:FindFirstChildOfClass("Humanoid")
				local hr = m:FindFirstChild("HumanoidRootPart")
				if h and hr and h.Health > 0 and h.MaxHealth >= CFG.bossMinHP then
					local okn = true
					if CFG.bossName ~= "" and CFG.bossName ~= "(semua HP tinggi)" then
						okn = m.Name:lower():find(CFG.bossName:lower(), 1, true) ~= nil
					end
					if okn then
						local d = (hr.Position - r.Position).Magnitude
						if d < bd then bd, best = d, m end
					end
				end
			end
		end
	end
	return best
end

local function nearE()
	local l = enemies(CFG.farmRange)
	if quest then
		for _, e in ipairs(l) do if e.model.Name == quest then return e end end
	end
	return l[1]
end

local function target()
	if CFG.autoRaid then
		local e = enemies(CFG.bossRange)[1]
		if e then return e end
	end
	if CFG.autoBoss then
		local b = findBoss()
		bossT = b
		if b then return { model = b, hrp = b:FindFirstChild("HumanoidRootPart"), dist = 0 } end
	end
	if CFG.autoFarm or CFG.autoBeli or CFG.autoQuest or CFG.autoMastery then return nearE() end
	return nil
end

-- movement
loop(.18, function()
	local r = rt()
	if not r then return end
	if SAFE.antiRubber and lastTp and (r.Position - lastTp).Magnitude > 28 then tto(lastTp) return end
	local t = target()
	if not t or not t.hrp then return end
	local p = t.hrp.Position + Vector3.new(0,4,0)
	if (r.Position - p).Magnitude > 12 then tto(p) end
end)

-- attack
loop(.05, function()
	if not CFG.autoAttack then return end
	local t = target()
	if not t or not t.hrp then return end
	if t.dist <= CFG.bossRange then
		if CFG.autoMastery and CFG.masteryWeapon ~= "" and own(CFG.masteryWeapon) then
			local c = ch()
			if c and not c:FindFirstChild(CFG.masteryWeapon) then eq(CFG.masteryWeapon) end
		end
		atk()
		task.wait(sd(CFG.attackDelay))
	end
end)

-- mastery skills
loop(.3, function()
	if not (CFG.autoMastery and CFG.masterySkills) then return end
	if not target() then return end
	key(Enum.KeyCode.Z); task.wait(sd(.15))
	key(Enum.KeyCode.X); task.wait(sd(.15))
	key(Enum.KeyCode.C)
	task.wait(sd(CFG.skillInterval))
end)

-- boss hop
loop(2, function()
	if not (CFG.autoBoss and CFG.bossHop) then bossIdle = 0 return end
	if not findBoss() then
		bossIdle = bossIdle + 2
		if bossIdle >= 14 then bossIdle = 0; hopTo("dealer") end
	else
		bossIdle = 0
	end
end)

-- raid
loop(1, function()
	if not CFG.autoRaid then raidOn = false return end
	if not raidOn then
		local n = npc("Raider")
		if n and n:FindFirstChild("HumanoidRootPart") then
			tto(n.HumanoidRootPart.Position + Vector3.new(0,3,0))
			task.wait(sd(.8))
		end
		inv("RaidsNpc", "Select", CFG.raidChip)
		task.wait(sd(.6))
		inv("RaidsNpc", "Start")
		raidOn = true
		raidIdle = 0
		nt("Raid dimulai: " .. CFG.raidChip, "acc")
	else
		if #enemies(600) == 0 then raidIdle = raidIdle + 1 else raidIdle = 0 end
		if raidIdle >= 10 then raidOn = false; nt("Raid selesai, ulang", "warn") end
	end
end)

-- bring mobs
loop(.5, function()
	if not CFG.bringMobs then return end
	local r = rt()
	if not r then return end
	for i, e in ipairs(enemies(CFG.farmRange)) do
		if i > 12 then break end
		e.hrp.CFrame = r.CFrame * CFrame.new(math.random(-14,14), 2, math.random(-14,14))
	end
end)

-- quest
loop(1.2, function()
	if not CFG.autoQuest then return end
	local l = lvl()
	local q = "Bandit"
	for _, e in ipairs({
		{1,"Bandit"},{10,"Monkey"},{15,"Gorilla"},{20,"Pirate"},{30,"Brute"},{40,"Desert Bandit"},
		{55,"Desert Officer"},{75,"Snow Bandit"},{90,"Snowman"},{100,"Chief Petty Officer"},{120,"Marine"},
		{150,"Sky Bandit"},{175,"Dark Master"},{200,"Diamond Pirate"},{225,"Frost Bandit"},{250,"Tyrant"},
		{300,"Snow Lurker"},{375,"Ice Defender"},{450,"Sky Master"},{525,"Reborn Skeleton"},
		{625,"Living Zombie"},{675,"Demonic Soul"},{725,"Posessed Mummy"},
	}) do
		if l >= e[1] then q = e[2] end
	end
	if q ~= quest then
		inv("StartQuest", q, l)
		quest = q
		nt("Quest: " .. q, "acc")
	end
end)

-- gacha
loop(.5, function()
	if not CFG.autoGacha then return end
	if beli() < CFG.gachaMinBeli then return end
	inv("Cousin", "Buy")
	task.wait(sd(CFG.gachaDelay))
end)

-- fruit detect
loop(.4, function()
	local f = workspace:FindFirstChild("Fruits")
	if not f then return end
	for _, o in ipairs(f:GetChildren()) do
		if not seen[o] then
			seen[o] = true
			for _, tg in ipairs(CFG.detectFruits) do
				if o.Name:lower():find(tg:lower(), 1, true) then
					nt("FRUIT: " .. o.Name, "ok")
					if CFG.autoTweenFruit and o:FindFirstChild("Handle") then
						tto(o.Handle.Position + Vector3.new(0,3,0))
					end
					break
				end
			end
		end
	end
end)

-- store fruit
loop(1.5, function()
	if not CFG.autoStore then return end
	local b = lp:FindFirstChild("Backpack")
	if not b then return end
	for _, t in ipairs(b:GetChildren()) do
		if t:IsA("Tool") and t.Name:find("Fruit") then inv("StoreFruit", t.Name); break end
	end
end)

-- auto equip
loop(.8, function()
	if CFG.autoEquip and CFG.weapon ~= "" and own(CFG.weapon) then
		local c = ch()
		if c and not c:FindFirstChild(CFG.weapon) then eq(CFG.weapon) end
	end
end)

-- buy swords
loop(1.2, function()
	if not CFG.autoBuySword then return end
	local b = beli()
	for _, s in ipairs(SW) do
		if CFG.swords[s[1]] and not own(s[1]) and b >= s[2] then
			local dn = s[4]:sub(1,1) == "L" and "Legendary Sword Dealer" or s[4]
			local d = npc(dn)
			if d and d:FindFirstChild("HumanoidRootPart") then
				tto(d.HumanoidRootPart.Position + Vector3.new(0,3,0))
				task.wait(sd(.8))
			end
			if s[4]:sub(1,1) == "L" then
				inv("LegendarySwordDealer", s[4]:sub(2))
			else
				inv("BuyItem", s[1])
			end
			nt("Beli " .. s[1], "acc")
			task.wait(sd(.5))
		end
	end
end)

-- misc periodic
loop(2, function()
	if CFG.autoHaki then
		inv("BuyHaki", "Busoshoku")
		inv("BuyHaki", "Kenbunshoku")
	end
	if CFG.autoBuyGun then
		for _, g in ipairs(GUNS) do
			if not own(g) and beli() > 100000 then inv("BuyItem", g); break end
		end
	end
	if CFG.autoBuyStyle then
		for _, s in ipairs(STY) do
			if not own(s) then inv("BuyFightingStyle", s); break end
		end
	end
	if CFG.autoChest then
		local f = workspace:FindFirstChild("Chests")
		if f then
			for _, c in ipairs(f:GetChildren()) do
				if c:IsA("Model") and c:FindFirstChild("HumanoidRootPart") then
					tto(c.HumanoidRootPart.Position)
					break
				end
			end
		end
	end
end)

-- stats
loop(.35, function()
	if not CFG.autoStat then return end
	if pts() <= 0 then return end
	inv("AddPoint", CFG.statPriority[1] or "Melee", 1)
end)

-- character
loop(1, function()
	local h = hu()
	if not h then return end
	if CFG.walkSpeed > 0 then h.WalkSpeed = CFG.walkSpeed end
	if CFG.jumpPower > 0 then h.UseJumpPower = true; h.JumpPower = CFG.jumpPower end
end)

loop(1, function() plb.Text = "ping " .. math.floor(png()) end)

RS.Stepped:Connect(function()
	if not CFG.noClip then return end
	local c = ch()
	if not c then return end
	for _, p in ipairs(c:GetDescendants()) do
		if p:IsA("BasePart") then p.CanCollide = false end
	end
end)

lp.Idled:Connect(function()
	VU:Button2Down(Vector2.new(0,0))
	task.wait(1)
	VU:Button2Up(Vector2.new(0,0))
end)

--=============================================================
--  SERVER HOP
--=============================================================
local function http(u)
	if request then
		local o, r = pcall(function() return request({ Url = u, Method = "GET" }).Body end)
		if o then return r end
	end
	local o, r = pcall(function() return game:HttpGet(u) end)
	return o and r or nil
end

local function srv()
	local l, c = {}, ""
	for _ = 1, 3 do
		local b = http(("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100%s")
			:format(game.PlaceId, c ~= "" and ("&cursor=" .. c) or ""))
		if not b then break end
		local o, d = pcall(function() return H:JSONDecode(b) end)
		if not o or not d or not d.data then break end
		for _, s in ipairs(d.data) do
			if s.id ~= game.JobId and tonumber(s.playing) < tonumber(s.maxPlayers) then
				table.insert(l, s)
			end
		end
		c = d.nextPageCursor or ""
		if c == "" then break end
	end
	table.sort(l, function(a, b) return tonumber(a.playing) < tonumber(b.playing) end)
	return l
end

local function qres()
	if SCRIPT_URL == "" then return end
	local q = queue_on_teleport or (syn and syn.queue_on_teleport)
	if q then
		q(("getgenv().VeniceHopIndex=%d; loadstring(game:HttpGet('%s'))()")
			:format(getgenv().VeniceHopIndex or 0, SCRIPT_URL))
	end
end

hopTo = function(mode, tg)
	local l = srv()
	if #l == 0 then nt("Server kosong", "bad"); return end
	local i = ((getgenv().VeniceHopIndex or 0) % #l) + 1
	getgenv().VeniceHopIndex = i
	local s = l[i]
	getgenv().VeniceHop = { mode = mode, target = tg or "" }
	qres()
	nt(("Hop %d/%d (%s)"):format(i, #l, s.playing), "warn")
	sst("hopping", "warn")
	task.wait(sd(.4))
	TP:TeleportToPlaceInstance(game.PlaceId, s.id, lp)
end

if getgenv().VeniceHop then
	local hp = getgenv().VeniceHop
	getgenv().VeniceHop = nil
	task.spawn(function()
		sst("verifikasi " .. hp.mode, "warn")
		task.wait(7)
		if hp.mode == "fruit" then
			local f = nil
			for _ = 1, 12 do
				local fo = workspace:FindFirstChild("Fruits")
				if fo then
					for _, o in ipairs(fo:GetChildren()) do
						if o.Name:lower():find(hp.target:lower(), 1, true) then f = o; break end
					end
				end
				if f then break end
				task.wait(2)
			end
			if f then
				nt("KETEMU: " .. f.Name, "ok")
				sst("fruit locked", "ok")
				if f:FindFirstChild("Handle") then tto(f.Handle.Position + Vector3.new(0,3,0)) end
			else
				nt("Tidak ada, lanjut", "bad")
				hopTo("fruit", hp.target)
			end
		elseif hp.mode == "dealer" then
			local n = nil
			for _ = 1, 10 do
				n = npc("Legendary Sword Dealer")
				if n then break end
				task.wait(2)
			end
			if n then
				nt("Dealer ketemu", "ok")
				if n:FindFirstChild("HumanoidRootPart") then tto(n.HumanoidRootPart.Position + Vector3.new(0,3,0)) end
			else
				nt("Tidak ada, hop lagi", "bad")
				hopTo("dealer")
			end
		end
	end)
end

--=============================================================
--  BUILD TABS
--=============================================================
local tFarm = UI:Tab("Farm", "⚔")
for _, t in pairs(tabs) do t.page.Parent = pw end
UI:Section(tFarm, "Otomasi")
UI:Toggle(tFarm, "Auto Farm", CFG.autoFarm, function(v) CFG.autoFarm = v; sst(v and "farming" or "idle", v and "ok" or "idle") end)
UI:Toggle(tFarm, "Auto Attack", CFG.autoAttack, function(v) CFG.autoAttack = v end)
UI:Toggle(tFarm, "Auto Quest", CFG.autoQuest, function(v) CFG.autoQuest = v end)
UI:Toggle(tFarm, "Auto Farm Beli", CFG.autoBeli, function(v) CFG.autoBeli = v end)
UI:Toggle(tFarm, "Auto Haki", CFG.autoHaki, function(v) CFG.autoHaki = v end)
UI:Toggle(tFarm, "Bring Mobs", CFG.bringMobs, function(v) CFG.bringMobs = v end)
UI:Section(tFarm, "Tuning")
UI:Step(tFarm, "Farm Range", CFG.farmRange, 20, 40, 600, function(v) CFG.farmRange = v; fov(v, CFG.fov) end)
UI:Step(tFarm, "Attack Delay (ms)", 120, 10, 60, 400, function(v) CFG.attackDelay = v / 1000 end)
UI:Btn(tFarm, "Reset Quest", T.card, function() inv("AbandonQuest"); quest = nil; nt("Quest direset", "warn") end)

local tBoss = UI:Tab("Boss", "☠")
UI:Section(tBoss, "Target")
UI:Drop(tBoss, "Boss", BOSSES, CFG.bossName, function(v) CFG.bossName = v end)
UI:Toggle(tBoss, "Auto Boss", CFG.autoBoss, function(v) CFG.autoBoss = v; sst(v and "boss hunt" or "idle", v and "ok" or "idle") end)
UI:Toggle(tBoss, "Hop kalau Boss Kosong", CFG.bossHop, function(v) CFG.bossHop = v end)
UI:Section(tBoss, "Deteksi HP")
local hpBg = new("Frame", { Size = UDim2.new(1,-12,0,18), BackgroundColor3 = T.card2, ZIndex = 2 }, tBoss)
cr(hpBg, 6)
local hpBar = new("Frame", { Size = UDim2.new(0,0,1,0), BackgroundColor3 = T.bad, ZIndex = 3 }, hpBg)
cr(hpBar, 6)
local hpTxt = new("TextLabel", { Size = UDim2.fromScale(1,1), BackgroundTransparency = 1, Font = FB,
	TextSize = 10, TextColor3 = T.text, Text = "tidak ada boss", ZIndex = 4 }, hpBg)
UI:Step(tBoss, "Batas HP Boss", CFG.bossMinHP, 500, 1000, 200000, function(v) CFG.bossMinHP = v end)
UI:Step(tBoss, "Jangkauan", CFG.bossRange, 50, 100, 1200, function(v) CFG.bossRange = v end)

loop(.25, function()
	if bossT and bossT.Parent then
		local h = bossT:FindFirstChildOfClass("Humanoid")
		if h then
			tw(hpBar, .2, { Size = UDim2.new(math.clamp(h.Health / h.MaxHealth, 0, 1), 0, 1, 0) })
			hpTxt.Text = ("%s  %d / %d"):format(bossT.Name, math.floor(h.Health), math.floor(h.MaxHealth))
			return
		end
	end
	hpBar.Size = UDim2.new(0,0,1,0)
	hpTxt.Text = "tidak ada boss"
end)

local tRaid = UI:Tab("Raid", "◉")
UI:Section(tRaid, "Konfigurasi")
UI:Drop(tRaid, "Chip", CHIPS, CFG.raidChip, function(v) CFG.raidChip = v end)
UI:Toggle(tRaid, "Auto Raid", CFG.autoRaid, function(v) CFG.autoRaid = v; raidOn = false end)
UI:Label(tRaid, "Butuh Raid Chip di inventory. Script mendekat ke NPC Raider, memilih chip, memulai, lalu auto clear wave.")
UI:Btn(tRaid, "Mulai Manual", T.acc, function() raidOn = false; CFG.autoRaid = true end)
UI:Btn(tRaid, "Stop Raid", T.card, function() CFG.autoRaid = false; raidOn = false; inv("RaidsNpc", "Stop") end)

local tWep = UI:Tab("Weapon", "🗡")
local wopts = {}
local function refreshW()
	wopts = {}
	local b = lp:FindFirstChild("Backpack")
	if b then
		for _, t in ipairs(b:GetChildren()) do
			if t:IsA("Tool") then table.insert(wopts, t.Name) end
		end
	end
	if #wopts == 0 then wopts = { "(kosong)" } end
end
refreshW()
UI:Section(tWep, "Senjata Aktif")
UI:Drop(tWep, "Pilih", wopts, CFG.weapon ~= "" and CFG.weapon or wopts[1], function(v) CFG.weapon = v; eq(v) end)
UI:Toggle(tWep, "Auto Equip", CFG.autoEquip, function(v) CFG.autoEquip = v end)
UI:Btn(tWep, "Refresh Daftar", T.card, function() refreshW(); nt("Refresh", "acc") end)
UI:Section(tWep, "Auto Mastery")
UI:Drop(tWep, "Senjata Mastery", wopts, CFG.masteryWeapon ~= "" and CFG.masteryWeapon or wopts[1], function(v) CFG.masteryWeapon = v end)
UI:Toggle(tWep, "Auto Mastery", CFG.autoMastery, function(v) CFG.autoMastery = v end)
UI:Toggle(tWep, "Spam Skill Z/X/C", CFG.masterySkills, function(v) CFG.masterySkills = v end)
UI:Step(tWep, "Jeda Skill (x0.1s)", 9, 1, 2, 40, function(v) CFG.skillInterval = v / 10 end)
UI:Section(tWep, "Auto Beli Sword")
UI:Toggle(tWep, "Master Auto Buy", CFG.autoBuySword, function(v) CFG.autoBuySword = v end)
for _, s in ipairs(SW) do
	UI:Toggle(tWep, ("%s (%d)"):format(s[1], s[2]), CFG.swords[s[1]] or false, function(v) CFG.swords[s[1]] = v end)
end
UI:Section(tWep, "Lainnya")
UI:Toggle(tWep, "Auto Buy Gun", CFG.autoBuyGun, function(v) CFG.autoBuyGun = v end)
UI:Toggle(tWep, "Auto Buy Fighting Style", CFG.autoBuyStyle, function(v) CFG.autoBuyStyle = v end)

local tFr = UI:Tab("Fruit", "🍇")
UI:Section(tFr, "Deteksi")
UI:Toggle(tFr, "Tween ke Fruit", CFG.autoTweenFruit, function(v) CFG.autoTweenFruit = v end)
UI:Toggle(tFr, "Auto Store", CFG.autoStore, function(v) CFG.autoStore = v end)
for _, f in ipairs(FRUITS) do
	UI:Toggle(tFr, f, CFG.detectFruits[f] or false, function(v) CFG.detectFruits[f] = v end)
end
UI:Btn(tFr, "Pilih Semua", T.card, function() for _, f in ipairs(FRUITS) do CFG.detectFruits[f] = true end; nt("Semua dipilih", "acc") end)
UI:Btn(tFr, "Kosongkan", T.card, function() CFG.detectFruits = {}; nt("Dikosongkan", "warn") end)
UI:Section(tFr, "Gacha")
UI:Toggle(tFr, "Auto Gacha (jarak jauh)", CFG.autoGacha, function(v) CFG.autoGacha = v end)
UI:Step(tFr, "Jeda (detik)", CFG.gachaDelay, 1, 1, 20, function(v) CFG.gachaDelay = v end)
UI:Step(tFr, "Minimal Beli", CFG.gachaMinBeli, 50000, 0, 5000000, function(v) CFG.gachaMinBeli = v end)
UI:Btn(tFr, "Gacha Sekali", T.acc, function() inv("Cousin", "Buy"); nt("Gacha", "acc") end)

local tTp = UI:Tab("Tp", "✈")
UI:Section(tTp, "Pulau (Tween)")
for _, i in ipairs(ISL) do
	UI:Btn(tTp, i[1], T.card, function() tto(i[2] + Vector3.new(0,4,0)); nt("Tween: " .. i[1], "acc") end)
end
UI:Section(tTp, "Entitas")
local tpt = ""
UI:Box(tTp, "Nama player...", "", function(v) tpt = v end)
UI:Btn(tTp, "Tween ke Player", T.card, function()
	local p = P:FindFirstChild(tpt)
	local h = p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
	if h then tto(h.Position + Vector3.new(0,4,0)); nt("Tween ke " .. tpt, "acc") else nt("Player tidak ada", "bad") end
end)
UI:Btn(tTp, "Tween ke Fruit Terdekat", T.card, function()
	local f = workspace:FindFirstChild("Fruits")
	local r = rt()
	if not f or not r then nt("Tidak ada fruit", "bad"); return end
	local b, bd = nil, math.huge
	for _, o in ipairs(f:GetChildren()) do
		local h = o:FindFirstChild("Handle")
		if h then
			local d = (h.Position - r.Position).Magnitude
			if d < bd then bd, b = d, h end
		end
	end
	if b then tto(b.Position + Vector3.new(0,3,0)); nt("Tween fruit", "acc") else nt("Tidak ada fruit", "bad") end
end)
UI:Btn(tTp, "Tween ke Mob Terdekat", T.card, function()
	local e = nearE()
	if e then tto(e.hrp.Position + Vector3.new(0,4,0)); nt("Tween mob", "acc") else nt("Tidak ada mob", "bad") end
end)
UI:Section(tTp, "Kecepatan")
UI:Step(tTp, "Tween Speed", CFG.tweenSpeed, 20, 40, 900, function(v) CFG.tweenSpeed = v end)

local tSt = UI:Tab("Stat", "📈")
UI:Section(tSt, "Auto Alokasi")
UI:Toggle(tSt, "Auto Stat Point", CFG.autoStat, function(v) CFG.autoStat = v end)
UI:Label(tSt, "Prioritas dijalankan dari atas. Pilih preset di bawah.")
UI:Btn(tSt, "Melee > Def > Sword", T.card, function() CFG.statPriority = { "Melee", "Defense", "Sword" }; nt("Preset melee", "acc") end)
UI:Btn(tSt, "Sword > Melee > Def", T.card, function() CFG.statPriority = { "Sword", "Melee", "Defense" }; nt("Preset sword", "acc") end)
UI:Btn(tSt, "Fruit > Melee > Def", T.card, function() CFG.statPriority = { "Blox Fruit", "Melee", "Defense" }; nt("Preset fruit", "acc") end)
UI:Btn(tSt, "Defense > Melee", T.card, function() CFG.statPriority = { "Defense", "Melee" }; nt("Preset def", "acc") end)
UI:Section(tSt, "Manual")
for _, s in ipairs({ "Melee", "Sword", "Defense", "Blox Fruit", "Gun" }) do
	UI:Btn(tSt, "+1 " .. s, T.card, function() inv("AddPoint", s, 1) end)
end

local tSv = UI:Tab("Server", "🛰")
UI:Section(tSv, "Auto Find (non-random)")
UI:Label(tSv, "Sortir player tersedikit dulu, indeks naik berurutan, tiap hop diverifikasi scan asli.")
local ff = ""
UI:Box(tSv, "Nama fruit target...", "", function(v) ff = v end)
UI:Btn(tSv, "Auto Find Fruit", T.acc, function()
	if ff == "" then nt("Isi fruit dulu", "bad"); return end
	getgenv().VeniceHopIndex = 0
	hopTo("fruit", ff)
end)
UI:Btn(tSv, "Auto Find Legendary Sword Dealer", T.acc, function() getgenv().VeniceHopIndex = 0; hopTo("dealer") end)
UI:Section(tSv, "Manual")
UI:Btn(tSv, "Hop Server Terkecil", T.card, function() hopTo("none") end)
UI:Btn(tSv, "Rejoin", T.card, function() TP:Teleport(game.PlaceId, lp) end)
UI:Btn(tSv, "Info JobId", T.card, function() nt(game.JobId:sub(1,8), "acc") end)

local tMi = UI:Tab("Misc", "⚙")
UI:Section(tMi, "Umum")
UI:Toggle(tMi, "Anti AFK", CFG.antiAfk, function(v) CFG.antiAfk = v end)
UI:Toggle(tMi, "Auto Chest", CFG.autoChest, function(v) CFG.autoChest = v end)
UI:Toggle(tMi, "No Clip", CFG.noClip, function(v) CFG.noClip = v end)
UI:Toggle(tMi, "Full Bright", CFG.fullBright, function(v)
	CFG.fullBright = v
	LGT.Brightness = v and 3 or 2
	LGT.Ambient = v and Color3.fromRGB(180,180,180) or Color3.fromRGB(70,70,70)
end)
UI:Section(tMi, "Karakter")
UI:Step(tMi, "WalkSpeed", 0, 10, 0, 300, function(v) CFG.walkSpeed = v end)
UI:Step(tMi, "JumpPower", 0, 10, 0, 400, function(v) CFG.jumpPower = v end)
UI:Btn(tMi, "Reset Karakter", T.card, function() local h = hu(); if h then h.Health = 0 end end)
UI:Section(tMi, "Stealth / Safety")
UI:Toggle(tMi, "Stealth Mode (1.8x delay)", CFG.stealth, function(v) SAFE.stealth = v; nt(v and "stealth ON" or "stealth OFF", v and "ok" or "warn") end)
UI:Toggle(tMi, "Jitter Acak", CFG.jitter, function(v) SAFE.jitter = v end)
UI:Toggle(tMi, "Delay Adaptif Ping", CFG.adaptive, function(v) SAFE.adaptive = v end)
UI:Toggle(tMi, "Anti Rubberband", CFG.antiRubber, function(v) SAFE.antiRubber = v end)
UI:Step(tMi, "Rate Limit Remote (ms)", 90, 10, 30, 400, function(v) SAFE.rateLimit = v / 1000 end)
UI:Label(tMi, "Stealth menaikkan semua jeda, menurunkan risiko burst remote dan attack terlalu cepat.")

local tSe = UI:Tab("Set", "🎨")
UI:Section(tSe, "Tampilan")
UI:Toggle(tSe, "FOV Circle", CFG.fov, function(v) CFG.fov = v; fov(CFG.farmRange, v) end)
UI:Btn(tSe, "Aksen Ungu", Color3.fromRGB(70,55,130), function() T.acc = Color3.fromRGB(124,92,255) end)
UI:Btn(tSe, "Aksen Cyan", Color3.fromRGB(40,90,110), function() T.acc = Color3.fromRGB(56,200,255) end)
UI:Btn(tSe, "Aksen Hijau", Color3.fromRGB(40,95,65), function() T.acc = Color3.fromRGB(72,200,122) end)
UI:Btn(tSe, "Aksen Merah", Color3.fromRGB(110,45,45), function() T.acc = Color3.fromRGB(236,88,88) end)
UI:Section(tSe, "Lain")
UI:Toggle(tSe, "Debug Log", CFG.debug, function(v) CFG.debug = v end)
UI:Btn(tSe, "Unload Script", T.bad, function() if getgenv().VeniceUnload then getgenv().VeniceUnload() end end)

--=============================================================
--  OPEN / CLOSE
--=============================================================
local op = false
local function setOpen(v)
	op = v
	if v then
		win.Visible = true
		ws.Scale = .9
		sh.GroupTransparency = 1
		win.Position = UDim2.new(0,130,.5,0)
		tw(ws, .3, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		tw(sh, .25, { GroupTransparency = 0 })
		tw(win, .3, { Position = UDim2.new(0,118,.5,0) }, Enum.EasingStyle.Quart)
		dt.BackgroundColor3 = T.ok
		if not active then selectTab("Farm") end
		sst("ready", "ok")
	else
		tw(ws, .22, { Scale = .92 })
		tw(sh, .2, { GroupTransparency = 1 })
		dt.BackgroundColor3 = T.bad
		task.delay(.24, function() if not op then win.Visible = false end end)
	end
end

ic.MouseButton1Click:Connect(function() prs(ic); setOpen(not op) end)
cb.MouseButton1Click:Connect(function() setOpen(false) end)

UIS.InputBegan:Connect(function(i, g)
	if g then return end
	if i.KeyCode == Enum.KeyCode.RightShift then
		setOpen(not op)
	elseif i.KeyCode == Enum.KeyCode.Escape and op then
		setOpen(false)
	end
end)

getgenv().VeniceUnload = function()
	RUN = false
	for k in pairs(CFG) do
		if type(CFG[k]) == "boolean" and k:find("^auto") then CFG[k] = false end
	end
	if tc then pcall(function() tc:Cancel() end) end
	gui:Destroy()
	getgenv().VeniceUnload = nil
end

fov(CFG.farmRange, CFG.fov)
sst("loaded", "ok")
nt("Venice Hub v1.2 siap. Ikon atau R-Shift.", "ok")