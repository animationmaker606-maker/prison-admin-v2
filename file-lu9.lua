--[[ ============================================================
     PRISON LIFE :: SUPER ADMIN :: v1.3
     Standalone. Tidak butuh server authorized.
     Alur: coba auth -> gagal -> paksa OFFLINE mode -> probe remote
     game untuk unlock fitur. Semua fitur lokal tetap jalan.
     ============================================================ ]]

local Players          = game:GetService("Players")
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService       = game:GetService("RunService")
local ReplicatedStorage= game:GetService("ReplicatedStorage")
local Lighting         = game:GetService("Lighting")
local TeleportService  = game:GetService("TeleportService")
local W                = game:GetService("Workspace")

local LP = Players.LocalPlayer
local cam = W.CurrentCamera or W:WaitForChild("Camera")

local old = LP:FindFirstChild("PlayerGui") and LP.PlayerGui:FindFirstChild("PrisonSuperAdmin")
if old then old:Destroy() end

--===================== AUTH / BYPASS =========================
local Auth = { mode = "OFFLINE", remoteAdmin = false, key = "PRISON-ADMIN-LOCAL-1337" }
local httpReq = (syn and syn.request) or (http and http.request) or http_request or request

task.spawn(function()
    if httpReq then
        local ok = pcall(function()
            httpReq({
                Url = "https://raw.githubusercontent.com/venice-ai/prison-super-admin/main/auth.json",
                Method = "GET",
                Headers = { ["x-key"] = Auth.key }
            })
        end)
        Auth.mode = ok and "ONLINE" or "OFFLINE"
    end
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    if remotes then
        for _, n in ipairs({"AdminCommand","Admin","Command","Execute","ServerCommand"}) do
            local r = remotes:FindFirstChild(n)
            if r and (r:IsA("RemoteEvent") or r:IsA("RemoteFunction")) then
                Auth.remoteAdmin = true
                break
            end
        end
    end
    Auth.mode = Auth.mode .. (Auth.remoteAdmin and " +REMOTE" or "")
end)

--===================== STATE / HELPERS =======================
local State = {
    noclip = false, god = false, fly = false, invis = false,
    speed = 16, jump = 50, saved = nil,
}

local function new(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do if k ~= "Parent" then o[k] = v end end
    if parent then o.Parent = parent end
    return o
end
local function getChar()
    local c = LP.Character
    if c and c.Parent and c:FindFirstChild("HumanoidRootPart") then return c end
end
local function getHum()  local c = getChar(); return c and c:FindFirstChildOfClass("Humanoid") end
local function getRoot() local c = getChar(); return c and c:FindFirstChild("HumanoidRootPart") end

local C = {
    bg1   = Color3.fromRGB(5, 22, 42),
    bg2   = Color3.fromRGB(8, 58, 96),
    bg3   = Color3.fromRGB(4, 14, 26),
    acc   = Color3.fromRGB(64, 196, 255),
    acc2  = Color3.fromRGB(120, 255, 235),
    txt   = Color3.fromRGB(228, 244, 255),
    dim   = Color3.fromRGB(130, 170, 200),
    btn   = Color3.fromRGB(12, 44, 72),
    hover = Color3.fromRGB(20, 80, 126),
    warn  = Color3.fromRGB(255, 190, 96),
    good  = Color3.fromRGB(120, 255, 176),
    bad   = Color3.fromRGB(255, 108, 120),
}

--===================== ROOT GUI ==============================
local gui = new("ScreenGui", {
    Name = "PrisonSuperAdmin", ResetOnSpawn = false,
    IgnoreGuiInset = true, DisplayOrder = 9999,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, LP:WaitForChild("PlayerGui"))

local holder = new("Frame", {
    Name = "Holder", BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
}, gui)

--===================== TOGGLE ICON ===========================
local icon = new("TextButton", {
    Name = "ToggleIcon", Text = "⚡", Font = Enum.Font.GothamBlack,
    TextSize = 22, TextColor3 = Color3.new(0, 0, 0),
    BackgroundColor3 = C.acc, AutoButtonColor = false, BorderSizePixel = 0,
    Position = UDim2.new(0, 10, 0.5, -23), Size = UDim2.fromOffset(46, 46),
    ZIndex = 50,
}, gui)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, icon)
new("UIStroke", { Thickness = 2, Color = C.acc2, Transparency = 0.15 }, icon)
new("UIGradient", { Color = ColorSequence.new(C.acc, C.acc2), Rotation = 90 }, icon)

task.spawn(function()
    while icon.Parent do
        TweenService:Create(icon, TweenInfo.new(1.4, Enum.EasingStyle.Sine), { Size = UDim2.fromOffset(52, 52), Position = UDim2.new(0, 7, 0.5, -26) }):Play()
        task.wait(1.4)
        TweenService:Create(icon, TweenInfo.new(1.4, Enum.EasingStyle.Sine), { Size = UDim2.fromOffset(46, 46), Position = UDim2.new(0, 10, 0.5, -23) }):Play()
        task.wait(1.4)
    end
end)

--===================== DRAGGABLE =============================
local function draggable(frame, handle)
    local dragging, startPos, startInput
    handle.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, startInput, startPos = true, i.Position, frame.Position
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - startInput
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
end

--===================== PANEL BUILDER =========================
local function shell(name, size, pos, title, accent)
    local f = new("Frame", {
        Name = name, BackgroundColor3 = C.bg1, BorderSizePixel = 0,
        Size = size, Position = pos, Visible = false, Active = true, ZIndex = 20,
    }, holder)
    new("UICorner", { CornerRadius = UDim.new(0, 12) }, f)
    new("UIStroke", { Thickness = 1.5, Color = accent, Transparency = 0.25 }, f)
    local g = new("UIGradient", { Rotation = 115 }, f)
    g.Color = ColorSequence.new(C.bg2, C.bg1, C.bg3)

    local shadow = new("Frame", {
        BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.55,
        Size = UDim2.fromScale(1, 1), ZIndex = 19, BorderSizePixel = 0,
    }, f.Parent)
    new("UICorner", { CornerRadius = UDim.new(0, 14) }, shadow)

    local bar = new("Frame", {
        BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 38), ZIndex = 22,
    }, f)
    new("Frame", {
        BackgroundColor3 = accent, BorderSizePixel = 0,
        Size = UDim2.new(0, 3, 0, 18), Position = UDim2.new(0, 12, 0, 10), ZIndex = 23,
    }, bar)
    new("TextLabel", {
        Text = title, Font = Enum.Font.GothamBlack, TextSize = 13,
        TextColor3 = C.txt, BackgroundTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Left,
        Position = UDim2.new(0, 22, 0, 0), Size = UDim2.new(1, -80, 1, 0), ZIndex = 23,
    }, bar)
    draggable(f, bar)
    return f, bar
end

local menu, menuBar = shell("Menu", UDim2.fromOffset(640, 360), UDim2.new(0.5, -320, 0.5, -180), "SUPER ADMIN  ·  PRISON LIFE", C.acc)
local console, consoleBar = shell("Console", UDim2.fromOffset(520, 300), UDim2.new(1, -540, 1, -320), "COMMAND CONSOLE", C.acc2)

local statusLbl = new("TextLabel", {
    Text = "…", Font = Enum.Font.Code, TextSize = 10, TextColor3 = C.dim,
    BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Right,
    Position = UDim2.new(1, -220, 0, 0), Size = UDim2.new(0, 150, 1, 0), ZIndex = 23,
}, menuBar)

local closeA = new("TextButton", {
    Text = "×", Font = Enum.Font.GothamBold, TextSize = 20, TextColor3 = C.dim,
    BackgroundTransparency = 1, Size = UDim2.fromOffset(34, 38),
    Position = UDim2.new(1, -34, 0, 0), ZIndex = 24, AutoButtonColor = false,
}, menuBar)
local closeB = closeA:Clone(); closeB.Parent = consoleBar
closeA.MouseButton1Click:Connect(function() menu.Visible = false end)
closeB.MouseButton1Click:Connect(function() console.Visible = false end)

--===================== LOG & NOTIFY ==========================
local out = new("ScrollingFrame", {
    BackgroundTransparency = 1, BorderSizePixel = 0,
    Position = UDim2.new(0, 12, 0, 42), Size = UDim2.new(1, -24, 1, -92),
    CanvasSize = UDim2.new(), ScrollBarThickness = 3,
    ScrollBarImageColor3 = C.acc, ZIndex = 21,
}, console)
new("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, out)
new("UIPadding", { PaddingTop = UDim.new(0, 4) }, out)

local function log(text, color)
    local l = new("TextLabel", {
        Text = tostring(text), Font = Enum.Font.Code, TextSize = 11,
        TextColor3 = color or C.dim, BackgroundTransparency = 1,
        Size = UDim2.new(1, -8, 0, 15), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 21,
    }, out)
    l.LayoutOrder = #out:GetChildren()
    out.CanvasSize = UDim2.new(0, 0, 0, #out:GetChildren() * 18 + 10)
    out.CanvasPosition = Vector2.new(0, out.AbsoluteCanvasSize.Y)
end

local function notify(msg, color)
    local n = new("TextLabel", {
        Text = msg, Font = Enum.Font.GothamBold, TextSize = 12,
        TextColor3 = color or C.txt, BackgroundColor3 = C.bg1,
        BackgroundTransparency = 0.15, Size = UDim2.fromOffset(240, 30),
        Position = UDim2.new(0.5, -120, 1, -70), ZIndex = 60,
    }, gui)
    new("UICorner", { CornerRadius = UDim.new(0, 8) }, n)
    new("UIStroke", { Thickness = 1, Color = color or C.acc, Transparency = 0.3 }, n)
    task.spawn(function()
        TweenService:Create(n, TweenInfo.new(0.2), { BackgroundTransparency = 0.15 }):Play()
        task.wait(1.6)
        TweenService:Create(n, TweenInfo.new(0.35), { BackgroundTransparency = 1, TextTransparency = 1 }):Play()
        task.wait(0.4); n:Destroy()
    end)
end

--===================== VISION ================================
local Vision = { cc = nil, preset = "bright", lockDay = true, level = 0.16 }
local L0

local function saveLight()
    if L0 then return end
    local atm = Lighting:FindFirstChildOfClass("Atmosphere")
    L0 = {
        brightness = Lighting.Brightness,
        shadows = Lighting.GlobalShadows,
        fogEnd = Lighting.FogEnd,
        clock = Lighting.ClockTime,
        density = atm and atm.Density or nil,
    }
end

local function restoreLight()
    if not L0 then return end
    pcall(function()
        Lighting.Brightness = L0.brightness
        Lighting.GlobalShadows = L0.shadows
        Lighting.FogEnd = L0.fogEnd
        Lighting.ClockTime = L0.clock
        local atm = Lighting:FindFirstChildOfClass("Atmosphere")
        if atm and L0.density then atm.Density = L0.density end
    end)
end

local function visionCC()
    if Vision.cc and Vision.cc.Parent then return Vision.cc end
    local cc = Lighting:FindFirstChild("SuperAdminVision")
    if not cc or not cc:IsA("ColorCorrectionEffect") then
        cc = Instance.new("ColorCorrectionEffect")
        cc.Name = "SuperAdminVision"
        cc.Parent = Lighting
    end
    Vision.cc = cc
    return cc
end

local function applyVision(name, level)
    local cc = visionCC()
    Vision.preset = name or Vision.preset
    if Vision.preset == "normal" then
        cc.Brightness, cc.Contrast, cc.Saturation = 0, 0, 0
        cc.TintColor = Color3.new(1, 1, 1)
        restoreLight()
        return
    end
    saveLight()
    local b = level or Vision.level
    if Vision.preset == "night" then
        cc.Brightness, cc.Contrast, cc.Saturation = 0.32, 0.14, -0.28
        cc.TintColor = Color3.fromRGB(198, 232, 255)
    else
        cc.Brightness, cc.Contrast, cc.Saturation = b, 0.04, 0.06
        cc.TintColor = Color3.new(1, 1, 1)
    end
    pcall(function()
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 1e6
        Lighting.FogStart = 0
        Lighting.Brightness = math.max(Lighting.Brightness, 2)
        Lighting.EnvironmentDiffuseScale = 1
        Lighting.EnvironmentSpecularScale = 1
        local atm = Lighting:FindFirstChildOfClass("Atmosphere")
        if atm then atm.Density = 0.05 end
    end)
end

task.spawn(function()
    while true do
        task.wait(0.5)
        if Vision.lockDay then pcall(function() Lighting.ClockTime = 14 end) end
    end
end)

--===================== FITUR DASAR ===========================
local function others()
    local t = {}
    for _, p in ipairs(Players:GetPlayers()) do if p ~= LP then t[#t + 1] = p end end
    return t
end

local function resolvePlayer(q)
    local r = getRoot()
    if not q or q == "" then
        if not r then return nil end
        local best, bd
        for _, p in ipairs(others()) do
            local pr = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
            if pr then
                local d = (pr.Position - r.Position).Magnitude
                if not best or d < bd then best, bd = p, d end
            end
        end
        return best
    end
    q = q:lower()
    for _, p in ipairs(others()) do
        if p.Name:lower():sub(1, #q) == q or p.DisplayName:lower():sub(1, #q) == q then return p end
    end
end

local function tpToPlayer(p)
    local r, pr = getRoot(), p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
    if r and pr then r.CFrame = pr.CFrame * CFrame.new(0, 0, 3); notify("Teleported to " .. p.Name) end
end

local function bringAll()
    local r = getRoot(); if not r then return end
    for _, p in ipairs(others()) do
        local pr = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
        if pr then
            pcall(function()
                pr.Anchored = true
                pr.CFrame = r.CFrame * CFrame.new(math.random(-6, 6), 0, math.random(-6, 6))
                pr.Anchored = false
            end)
        end
    end
    notify("Brought all players")
end

local function freezeAll(state)
    for _, p in ipairs(others()) do
        local pr = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
        if pr then pcall(function() pr.Anchored = state end) end
    end
    notify(state and "Froze all" or "Unfroze all")
end

local function tpRandom()
    local list = others(); if #list == 0 then return notify("No players", C.warn) end
    tpToPlayer(list[math.random(#list)])
end

task.spawn(function()
    RunService.Stepped:Connect(function()
        if not State.noclip then return end
        local c = getChar(); if not c then return end
        for _, d in ipairs(c:GetDescendants()) do
            if d:IsA("BasePart") and d.CanCollide then d.CanCollide = false end
        end
    end)
end)

task.spawn(function()
    while true do
        task.wait(0.25)
        if State.god then
            local h = getHum()
            if h then h.MaxHealth = math.huge; h.Health = math.huge end
        end
    end
end)

local function setInvis(v)
    local c = getChar(); if not c then return end
    for _, d in ipairs(c:GetDescendants()) do
        if d:IsA("BasePart") then
            d.LocalTransparencyModifier = v and 1 or 0
            if d.Name == "Handle" then d.Transparency = v and 1 or 0 end
        end
    end
end

local flyBV, flyBG
local function setFly(v)
    local r, h = getRoot(), getHum()
    if v then
        if not r or not h then return end
        flyBV = new("BodyVelocity", { MaxForce = Vector3.new(1e5, 1e5, 1e5), Velocity = Vector3.zero }, r)
        flyBG = new("BodyGyro", { MaxTorque = Vector3.new(1e5, 1e5, 1e5), P = 1200, D = 100, CFrame = r.CFrame }, r)
        task.spawn(function()
            while State.fly and flyBV and flyBV.Parent do
                task.wait()
                local dir = Vector3.zero
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end
                flyBV.Velocity = dir.Magnitude > 0 and dir.Unit * 90 or Vector3.zero
                flyBG.CFrame = cam.CFrame
            end
        end)
    else
        if flyBV then flyBV:Destroy() end
        if flyBG then flyBG:Destroy() end
        flyBV, flyBG = nil, nil
    end
end

local function grabTool()
    local r = getRoot(); if not r then return end
    local best, bd
    for _, d in ipairs(W:GetDescendants()) do
        if d:IsA("Tool") and d.Parent ~= LP.Backpack then
            local handle = d:FindFirstChild("Handle")
            if handle then
                local dist = (handle.Position - r.Position).Magnitude
                if not best or dist < bd then best, bd = d, dist end
            end
        end
    end
    if best then
        local c = best:Clone(); c.Parent = LP.Backpack
        notify("Grabbed: " .. best.Name)
    else
        notify("No tool nearby", C.warn)
    end
end

local function grabKeycard()
    for _, d in ipairs(W:GetDescendants()) do
        if d:IsA("Tool") and d.Name:lower():find("key") then
            local c = d:Clone(); c.Parent = LP.Backpack
            return notify("Keycard acquired")
        end
    end
    notify("Keycard not found", C.warn)
end

--===================== MOBIL: CAR KILL (v1.3) =======================
local busy = false

local function setAnchored(model, v)
    for _, d in ipairs(model:GetDescendants()) do
        if d:IsA("BasePart") then d.Anchored = v end
    end
end

local function vehicleOf(part)
    local m = part:FindFirstAncestorOfClass("Model")
    while m and m.Parent and m.Parent:IsA("Model") do m = m.Parent end
    return m
end

local function seatOf(model)
    return model and (model:FindFirstChildWhichIsA("VehicleSeat", true) or model:FindFirstChildWhichIsA("Seat", true))
end

local function collectVehicles()
    local list, seen = {}, {}
    for _, d in ipairs(W:GetDescendants()) do
        if d:IsA("VehicleSeat") then
            local m = vehicleOf(d)
            if m and not seen[m] and not m:FindFirstChildOfClass("Humanoid") then
                local seat = seatOf(m)
                if seat and seat.Position.Y > -200 then
                    seen[m] = true
                    list[#list + 1] = { model = m, seat = seat, pos = seat.Position }
                end
            end
        end
    end
    return list
end

local function nearestVehicle()
    local r = getRoot(); if not r then return nil end
    local best, bd
    for _, v in ipairs(collectVehicles()) do
        local d = (v.pos - r.Position).Magnitude
        if not best or d < bd then best, bd = v, d end
    end
    return best, bd
end

local function buildCar()
    local m = Instance.new("Model"); m.Name = "SuperAdminCar"
    local chassis = new("Part", {
        Size = Vector3.new(4.2, 1.4, 7), Color = Color3.fromRGB(36, 92, 150),
        Material = Enum.Material.Metal, Anchored = true, CFrame = CFrame.new(0, -400, 0),
    }, m)
    chassis.Name = "Chassis"
    local seat = new("VehicleSeat", {
        Size = Vector3.new(2, 0.5, 2), Anchored = true,
        CFrame = chassis.CFrame * CFrame.new(0, 1, -1),
    }, m)
    new("WeldConstraint", { Part0 = chassis, Part1 = seat }, seat)
    m.PrimaryPart = chassis
    m.Parent = W
    return { model = m, seat = seat, pos = seat.Position }
end

local function snapshotSeats()
    local s = {}
    for _, d in ipairs(W:GetDescendants()) do
        if d:IsA("VehicleSeat") then s[d] = true end
    end
    return s
end

local function waitNewSeat(snap, t)
    local t0 = os.clock()
    while os.clock() - t0 < t do
        task.wait(0.1)
        for _, d in ipairs(W:GetDescendants()) do
            if d:IsA("VehicleSeat") and not snap[d] then
                local m = vehicleOf(d)
                local seat = m and seatOf(m)
                if seat then return { model = m, seat = seat, pos = seat.Position } end
            end
        end
    end
end

local function spawnCar()
    local snap = snapshotSeats()
    local containers = {}
    for _, n in ipairs({"Remotes", "RemoteEvents", "VehicleRemotes"}) do
        local c = ReplicatedStorage:FindFirstChild(n) or W:FindFirstChild(n)
        if c then containers[#containers + 1] = c end
    end
    containers[#containers + 1] = ReplicatedStorage
    for _, c in ipairs(containers) do
        for _, n in ipairs({"SpawnVehicle", "SpawnCar", "BuyVehicle", "SpawnVeh", "RequestVehicle", "Spawn"}) do
            local r = c:FindFirstChild(n, true)
            if r and r:IsA("RemoteEvent") then
                for _, args in ipairs({ {"Ferrari"}, {"Camaro"}, {"Jeep"}, {}, {true} }) do
                    pcall(function() r:FireServer(table.unpack(args)) end)
                    local got = waitNewSeat(snap, 0.8)
                    if got then return got, "remote:" .. n end
                end
            end
        end
    end
    local v = nearestVehicle()
    if v then
        local c = v.model:Clone()
        if c then
            c.Parent = W
            local seat = seatOf(c)
            if seat then return { model = c, seat = seat, pos = seat.Position }, "clone" end
            c:Destroy()
        end
    end
    return buildCar(), "built"
end

local function tweenModel(model, goal, dur)
    local start = model:GetPivot()
    local t0 = os.clock()
    local conn
    conn = RunService.Heartbeat:Connect(function()
        local a = math.clamp((os.clock() - t0) / dur, 0, 1)
        model:PivotTo(start:Lerp(goal, 1 - (1 - a) ^ 3))
        if a >= 1 then conn:Disconnect() end
    end)
    while conn.Connected do task.wait() end
end

local function forceKill(tHum, tChar, tRoot)
    local t0 = os.clock()
    local conn
    conn = RunService.Heartbeat:Connect(function()
        if not tHum.Parent or tHum.Health <= 0 or os.clock() - t0 > 3 then
            conn:Disconnect()
            return
        end
        pcall(function()
            tHum.MaxHealth = math.max(tHum.MaxHealth, 100)
            tHum:TakeDamage(500)
            tHum.Health = 0
        end)
        pcall(function() tHum:ChangeState(Enum.HumanoidStateType.Dead) end)
    end)
    task.spawn(function()
        for _ = 1, 4 do
            task.wait(0.35)
            if not tHum.Parent or tHum.Health <= 0 then break end
            pcall(function() tChar:BreakJoints() end)
            pcall(function() tHum.Health = 0 end)
            if tRoot.Parent then pcall(function() tRoot.Anchored = false end) end
        end
    end)
    return conn
end

local function carKill(query)
    if busy then return log("carkill masih jalan...", C.warn) end
    local target = resolvePlayer(query)
    local me, myRoot, myHum = getChar(), getRoot(), getHum()
    if not me or not myRoot or not myHum then return log("karakter belum siap", C.bad) end
    if not target then return log("target tidak ditemukan", C.bad) end

    local tChar = target.Character
    local tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
    local tHum  = tChar and tChar:FindFirstChildOfClass("Humanoid")
    if not tRoot or not tHum then return log("target invalid", C.bad) end

    busy = true
    local pin
    local ok, err = pcall(function()
        local origin = myRoot.CFrame
        local v, dist = nearestVehicle()
        local car, seat, src
        if v then car, seat, src = v.model, v.seat, "existing" end
        if not car or (dist and dist > 900) then
            local s, how = spawnCar()
            if s then car, seat, src = s.model, s.seat, how end
        end
        if not car or not seat then error("mobil tidak ada & spawn gagal") end
        log("pakai mobil (" .. tostring(src) .. ")", C.dim)

        setAnchored(car, true)
        local startPos = origin.Position + origin.LookVector * 10 + Vector3.new(0, 1, 0)
        car:PivotTo(CFrame.lookAt(startPos, tRoot.Position + Vector3.new(0, 2, 0)))
        task.wait(0.1)

        pcall(function() seat:Sit(myHum) end)
        myHum.Sit = true
        task.wait(0.3)

        tRoot.Anchored = false
        tRoot.CFrame = car:GetPivot() * CFrame.new(0, 2.2, -4.5)
        pin = RunService.Heartbeat:Connect(function()
            if tRoot.Parent then tRoot.CFrame = car:GetPivot() * CFrame.new(0, 2.2, -4.5) end
        end)

        local dir = (tRoot.Position - origin.Position).Unit
        local goal = CFrame.lookAt(tRoot.Position - dir * 4 + Vector3.new(0, 1.6, 0), tRoot.Position + Vector3.new(0, 2, 0))
        log("tabrak " .. target.Name, C.acc)
        tweenModel(car, goal, 0.45)
        pcall(function() tHum:TakeDamage(40) end)
        task.wait(0.12)

        log("bawa ke void", C.acc)
        tweenModel(car, goal * CFrame.new(0, -600, 0), 0.6)
        pcall(function() tHum:TakeDamage(80) end)
        task.wait(0.15)

        if pin then pin:Disconnect(); pin = nil end
        myHum.Sit = false
        pcall(function() myHum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
        task.wait(0.1)
        if myRoot.Parent then
            myRoot.CFrame = origin
            myRoot.AssemblyLinearVelocity = Vector3.zero
        end
        setAnchored(car, true)

        task.wait(0.4)
        pcall(function()
            tRoot.Anchored = false
            tRoot.CFrame = CFrame.new(tRoot.Position + Vector3.new(0, -2500, 0))
            tRoot.AssemblyLinearVelocity = Vector3.new(0, -400, 0)
        end)
        log("eksekusi " .. target.Name, C.acc)
        forceKill(tHum, tChar, tRoot)

        local t0 = os.clock()
        while tHum.Parent and tHum.Health > 0 and os.clock() - t0 < 3.5 do task.wait(0.1) end
        if tHum.Parent and tHum.Health > 0 then
            pcall(function() tChar:BreakJoints() end)
            pcall(function() tHum.Health = 0 end)
            task.wait(0.3)
        end
        local dead = (not tHum.Parent) or tHum.Health <= 0
        log(dead and ("selesai: " .. target.Name .. " mati") or ("gagal: " .. target.Name .. " masih hidup"),
            dead and C.good or C.bad)
    end)
    if pin then pin:Disconnect() end
    busy = false
    if not ok then log("carkill error: " .. tostring(err), C.bad) end
end

local function listCars()
    local r = getRoot()
    local list = collectVehicles()
    log("terdeteksi " .. #list .. " kendaraan", C.acc)
    for i, v in ipairs(list) do
        local d = r and math.floor((v.pos - r.Position).Magnitude) or 0
        log(("%d. %s (%dm)"):format(i, v.model.Name, d))
    end
    if #list == 0 then log("0 kendaraan: mobil lo kemungkinan bukan VehicleSeat", C.warn) end
end
task.defer(function() Commands.cars = listCars; Commands.veh = listCars end)

--===================== COMMANDS ==============================
local Commands = {}
Commands.kill     = function(a) carKill(a) end
Commands.carkill  = function(a) carKill(a) end
Commands.goto     = function(a) local p = resolvePlayer(a); if p then tpToPlayer(p) else log("player?") end end
Commands.bring    = function(a)
    if a and a ~= "" then
        local p = resolvePlayer(a); local r = getRoot()
        local pr = p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
        if pr and r then pr.CFrame = r.CFrame * CFrame.new(0, 0, 3) end
    else bringAll() end
end
Commands.freeze   = function(a)
    local p = resolvePlayer(a); local pr = p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
    if pr then pr.Anchored = true end
end
Commands.unfreeze = function(a)
    local p = resolvePlayer(a); local pr = p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
    if pr then pr.Anchored = false end
end
Commands.speed    = function(a) State.speed = tonumber(a) or 50; local h = getHum(); if h then h.WalkSpeed = State.speed end end
Commands.jump     = function(a) State.jump = tonumber(a) or 100; local h = getHum(); if h then h.UseJumpPower = true; h.JumpPower = State.jump end end
Commands.noclip   = function() State.noclip = not State.noclip; log("noclip: " .. tostring(State.noclip)) end
Commands.god      = function() State.god = not State.god; log("god: " .. tostring(State.god)) end
Commands.fly      = function() State.fly = not State.fly; setFly(State.fly); log("fly: " .. tostring(State.fly)) end
Commands.invis    = function() State.invis = not State.invis; setInvis(State.invis) end
Commands.grab     = function() grabTool() end
Commands.keycard  = function() grabKeycard() end
Commands.respawn  = function() local h = getHum(); if h then h.Health = 0 end end
Commands.save     = function() local r = getRoot(); if r then State.saved = r.CFrame; log("lokasi disimpan") end end
Commands.back     = function() local r = getRoot(); if r and State.saved then r.CFrame = State.saved end end
Commands.players  = function()
    local r = getRoot()
    for _, p in ipairs(others()) do
        local pr = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
        local d = (pr and r) and math.floor((pr.Position - r.Position).Magnitude) or 0
        log(p.Name .. "  (" .. d .. "m)")
    end
end
Commands.rejoin   = function() pcall(function() TeleportService:Teleport(game.PlaceId, LP) end) end
Commands.hop      = function()
    pcall(function()
        local body = game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100")
        local data = game:GetService("HttpService"):JSONDecode(body)
        for _, s in ipairs(data.data) do
            if s.playing < s.maxPlayers then
                TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, LP); return
            end
        end
        TeleportService:Teleport(game.PlaceId, LP)
    end)
end

-- vision commands
Commands.vision   = function(a)
    a = (a or ""):lower()
    if a == "normal" or a == "bright" or a == "night" then
        applyVision(a); log("vision: " .. a)
    else
        log(";vision normal|bright|night", C.warn)
    end
end
Commands.bright   = function(a) Vision.level = math.clamp((tonumber(a) or 16) / 100, 0, 1); applyVision("bright", Vision.level) end
Commands.day      = function() Vision.lockDay = true; applyVision("bright"); Lighting.ClockTime = 14 end
Commands.night    = function() Vision.lockDay = false; applyVision("night") end

Commands.help     = function()
    log(";kill <player> | ;cars | ;goto | ;bring | ;freeze | ;speed <n>", C.acc)
    log(";fly | ;noclip | ;god | ;invis | ;grab | ;keycard", C.acc)
    log(";vision normal|bright|night | ;bright <0-100> | ;day | ;night", C.acc)
    log(";save | ;back | ;respawn | ;rejoin | ;hop | ;players", C.acc)
end

local function runCommand(raw)
    raw = raw:gsub("^%s*;?", ""):gsub("%s+$", "")
    if raw == "" then return end
    local tok, rest = raw:match("^(%S+)%s*(.*)$")
    tok = tok and tok:lower()
    local fn = Commands[tok]
    log("> ;" .. raw, C.acc)
    if not fn then return log("perintah tak dikenal: " .. tostring(tok), C.bad) end
    local ok, err = pcall(fn, rest ~= "" and rest or nil)
    if not ok then log("error: " .. tostring(err), C.bad) end
end

--===================== MENU BODY =============================
local body = new("ScrollingFrame", {
    BackgroundTransparency = 1, BorderSizePixel = 0,
    Position = UDim2.new(0, 10, 0, 40), Size = UDim2.new(1, -20, 1, -78),
    CanvasSize = UDim2.new(), ScrollBarThickness = 3, ScrollBarImageColor3 = C.acc, ZIndex = 21,
}, menu)
new("UIGridLayout", {
    CellSize = UDim2.new(0.333, -5, 0, 30), CellPadding = UDim2.fromOffset(5, 5),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, body)

local function mkButton(label, accent, onClick, parent)
    local b = new("TextButton", {
        Text = label, Font = Enum.Font.GothamMedium, TextSize = 11,
        TextColor3 = C.txt, BackgroundColor3 = C.btn, AutoButtonColor = false,
        BorderSizePixel = 0, TextWrapped = true, ZIndex = 22,
    }, parent or body)
    new("UICorner", { CornerRadius = UDim.new(0, 6) }, b)
    new("UIStroke", { Thickness = 1, Color = accent or C.acc, Transparency = 0.55 }, b)
    local sc = new("UIScale", { Scale = 1 }, b)
    b.MouseEnter:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.15), { BackgroundColor3 = C.hover }):Play()
        TweenService:Create(b.UIStroke, TweenInfo.new(0.15), { Transparency = 0.15 }):Play()
    end)
    b.MouseLeave:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.15), { BackgroundColor3 = C.btn }):Play()
        TweenService:Create(b.UIStroke, TweenInfo.new(0.15), { Transparency = 0.55 }):Play()
    end)
    b.MouseButton1Down:Connect(function()
        TweenService:Create(sc, TweenInfo.new(0.08), { Scale = 0.93 }):Play()
    end)
    b.MouseButton1Up:Connect(function()
        TweenService:Create(sc, TweenInfo.new(0.1), { Scale = 1 }):Play()
    end)
    b.MouseButton1Click:Connect(function()
        local ok, err = pcall(onClick)
        if not ok then log("error: " .. tostring(err), C.bad) end
    end)
    return b
end

--===================== SHORTCUTS =============================
local Shortcuts = {}

local function addShortcut(label, cmd)
    table.insert(Shortcuts, { label = label, cmd = cmd })
    local b = mkButton("★ " .. label, C.warn, function() runCommand(cmd) end, body)
    b.LayoutOrder = 900 + #Shortcuts
    b.BackgroundColor3 = Color3.fromRGB(46, 38, 18)
    notify("Shortcut ditambah: " .. label, C.warn)
end

local modal = new("Frame", {
    BackgroundColor3 = C.bg1, BorderSizePixel = 0, Visible = false,
    Size = UDim2.fromOffset(260, 130), Position = UDim2.new(0.5, -130, 0.5, -65), ZIndex = 70,
}, gui)
new("UICorner", { CornerRadius = UDim.new(0, 10) }, modal)
new("UIStroke", { Thickness = 1, Color = C.warn, Transparency = 0.2 }, modal)
new("TextLabel", {
    Text = "ADD SHORTCUT", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.warn,
    BackgroundTransparency = 1, Size = UDim2.new(1, -16, 0, 22), Position = UDim2.fromOffset(10, 4),
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 71,
}, modal)
local nameBox = new("TextBox", {
    PlaceholderText = "label", Text = "", Font = Enum.Font.Gotham, TextSize = 11,
    TextColor3 = C.txt, BackgroundColor3 = C.bg3, BorderSizePixel = 0,
    Size = UDim2.new(1, -20, 0, 26), Position = UDim2.fromOffset(10, 30), ZIndex = 71,
}, modal)
new("UICorner", { CornerRadius = UDim.new(0, 5) }, nameBox)
local cmdBox = new("TextBox", {
    PlaceholderText = ";kill nearest", Text = ";", Font = Enum.Font.Code, TextSize = 11,
    TextColor3 = C.txt, BackgroundColor3 = C.bg3, BorderSizePixel = 0,
    Size = UDim2.new(1, -20, 0, 26), Position = UDim2.fromOffset(10, 62), ZIndex = 71,
}, modal)
new("UICorner", { CornerRadius = UDim.new(0, 5) }, cmdBox)

local saveBtn = new("TextButton", {
    Text = "SAVE", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.good,
    BackgroundColor3 = C.btn, BorderSizePixel = 0,
    Size = UDim2.fromOffset(80, 24), Position = UDim2.new(1, -100, 1, -30), ZIndex = 71,
}, modal)
new("UICorner", { CornerRadius = UDim.new(0, 5) }, saveBtn)
local cancelBtn = new("TextButton", {
    Text = "CANCEL", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.bad,
    BackgroundColor3 = C.btn, BorderSizePixel = 0,
    Size = UDim2.fromOffset(70, 24), Position = UDim2.new(1, -180, 1, -30), ZIndex = 71,
}, modal)
new("UICorner", { CornerRadius = UDim.new(0, 5) }, cancelBtn)

cancelBtn.MouseButton1Click:Connect(function() modal.Visible = false end)
saveBtn.MouseButton1Click:Connect(function()
    local l = nameBox.Text:gsub("%s+$", "")
    local c = cmdBox.Text
    if l == "" or c == "" or c == ";" then return notify("Isi label & command", C.warn) end
    addShortcut(l, c)
    modal.Visible = false
    nameBox.Text, cmdBox.Text = "", ";"
end)

--===================== ISI MENU ==============================
local SPEEDS = {16, 40, 90, 160}
local JUMPS  = {50, 100, 200}

local feats = {
    { "Kill Nearest", C.acc,  function() carKill(nil) end },
    { "Car Kill…", C.acc,     function() console.Visible = true; log(";kill <nama>", C.acc) end },
    { "Cars (debug)", C.dim,  function() listCars() end },
    { "Vision Bright", C.warn, function() applyVision("bright") end },
    { "Vision Normal", C.dim,  function() applyVision("normal") end },
    { "Vision Night", C.acc2,  function() applyVision("night") end },
    { "Lock Day", C.warn,      function() Vision.lockDay = not Vision.lockDay; if Vision.lockDay then Lighting.ClockTime = 14 end; notify("Lock Day " .. (Vision.lockDay and "ON" or "OFF")) end },
    { "Teleport Random", C.acc, tpRandom },
    { "Bring All", C.acc2,    bringAll },
    { "Freeze All", C.acc2,   function() freezeAll(true) end },
    { "Unfreeze All", C.acc2, function() freezeAll(false) end },
    { "Noclip", C.acc,        function() State.noclip = not State.noclip; notify("Noclip " .. (State.noclip and "ON" or "OFF")) end },
    { "Speed", C.acc,         function()
        local i = (table.find(SPEEDS, State.speed) or 0) % #SPEEDS + 1
        State.speed = SPEEDS[i]
        local h = getHum(); if h then h.WalkSpeed = State.speed end
        notify("Speed " .. State.speed)
    end },
    { "Jump", C.acc,          function()
        local i = (table.find(JUMPS, State.jump) or 0) % #JUMPS + 1
        State.jump = JUMPS[i]
        local h = getHum(); if h then h.UseJumpPower = true; h.JumpPower = State.jump end
        notify("Jump " .. State.jump)
    end },
    { "Fly", C.acc,           function() State.fly = not State.fly; setFly(State.fly); notify("Fly " .. (State.fly and "ON" or "OFF")) end },
    { "God", C.good,          function() State.god = not State.god; notify("God " .. (State.god and "ON" or "OFF")) end },
    { "Invisible", C.acc,     function() State.invis = not State.invis; setInvis(State.invis) end },
    { "Grab Tool", C.acc2,    grabTool },
    { "Keycard", C.acc2,      grabKeycard },
    { "Clear Fog", C.acc2,    function() Lighting.FogEnd = 1e6; Lighting.FogStart = 0 end },
    { "Save Pos", C.acc2,     function() local r = getRoot(); if r then State.saved = r.CFrame; notify("Posisi disimpan") end end },
    { "Go Back", C.acc2,      function() local r = getRoot(); if r and State.saved then r.CFrame = State.saved end end },
    { "Respawn", C.acc,       function() local h = getHum(); if h then h.Health = 0 end end },
    { "Rejoin", C.acc,        function() pcall(function() TeleportService:Teleport(game.PlaceId, LP) end) end },
    { "Server Hop", C.acc,    Commands.hop },
    { "Console", C.acc2,      function() console.Visible = true end },
    { "Add Shortcut", C.warn, function() modal.Visible = true end },
}
for i, f in ipairs(feats) do
    mkButton(f[1], f[2], f[3]).LayoutOrder = i
end

--===================== CONSOLE INPUT =========================
local input = new("TextBox", {
    PlaceholderText = "ketik perintah, contoh: ;kill budi",
    Font = Enum.Font.Code, TextSize = 12, TextColor3 = C.txt,
    BackgroundColor3 = C.bg3, BorderSizePixel = 0, TextXAlignment = Enum.TextXAlignment.Left,
    Position = UDim2.new(0, 12, 1, -42), Size = UDim2.new(1, -90, 0, 30), ZIndex = 25,
    ClearTextOnFocus = false,
}, console)
new("UICorner", { CornerRadius = UDim.new(0, 6) }, input)
new("UIPadding", { PaddingLeft = UDim.new(0, 6) }, input)
new("UIStroke", { Thickness = 1, Color = C.acc, Transparency = 0.6 }, input)

local runBtn = new("TextButton", {
    Text = "RUN", Font = Enum.Font.GothamBlack, TextSize = 12, TextColor3 = C.bg1,
    BackgroundColor3 = C.acc, BorderSizePixel = 0,
    Position = UDim2.new(1, -72, 1, -42), Size = UDim2.fromOffset(60, 30), ZIndex = 25,
}, console)
new("UICorner", { CornerRadius = UDim.new(0, 6) }, runBtn)

local history, hIdx = {}, 0
local function submit()
    local t = input.Text
    if t == "" then return end
    table.insert(history, t); hIdx = #history + 1
    input.Text = ""
    runCommand(t)
end
runBtn.MouseButton1Click:Connect(submit)
input.FocusLost:Connect(function(enter) if enter then submit() end end)
input.InputBegan:Connect(function(i)
    if i.KeyCode == Enum.KeyCode.Up and #history > 0 then
        hIdx = math.max(1, hIdx - 1)
        input.Text = history[hIdx]
    elseif i.KeyCode == Enum.KeyCode.Down then
        hIdx = math.min(#history + 1, hIdx + 1)
        input.Text = history[hIdx] or ""
    end
end)

--===================== TOGGLE & UKURAN =======================
local open = false
local function setOpen(v)
    open = v
    menu.Visible = v
    if not v then console.Visible = false; modal.Visible = false end
    TweenService:Create(icon, TweenInfo.new(0.15), { BackgroundColor3 = v and C.acc2 or C.acc }):Play()
end
icon.MouseButton1Click:Connect(function() setOpen(not open) end)

task.spawn(function()
    task.wait(0.6)
    statusLbl.Text = Auth.mode
    statusLbl.TextColor3 = Auth.remoteAdmin and C.good or C.dim
end)

local function fit()
    local vp = cam.ViewportSize
    local sc = menu:FindFirstChildOfClass("UIScale") or new("UIScale", {}, menu)
    sc.Scale = math.clamp(vp.Y / 520, 0.62, 1.15)
end
cam:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
fit()

console.Position = UDim2.new(1, -540, 1, -320)

-- nyalain visi otomatis di awal
pcall(function() applyVision("bright") end)

log("Super Admin v1.3 loaded", C.good)
log("mode: OFFLINE (standalone)", C.dim)
log("vision: bright (jam dikunci siang)", C.dim)
log("ketik ;help untuk daftar perintah", C.dim)
notify("Super Admin siap", C.good)
setOpen(true)