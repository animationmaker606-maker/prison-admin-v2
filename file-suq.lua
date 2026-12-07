--[[ ============================================================
     PRISON LIFE :: SUPER ADMIN :: v1.3
     Standalone. Tidak butuh server authorized.
     v1.3: fix shadow full-screen yang bikin game gelap,
           fullbright jadi toggle.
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
    noclip = false, god = false, fly = false, invis = false, bright = false,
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

--===================== SHADOW BINDING ========================
-- shadow nempel ke panel, bukan seukuran layar
local function bindShadow(f)
    local sh = new("Frame", {
        BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.5,
        BorderSizePixel = 0, ZIndex = 18, Visible = false,
    }, holder)
    new("UICorner", { CornerRadius = UDim.new(0, 14) }, sh)
    RunService.RenderStepped:Connect(function()
        sh.Visible = f.Visible
        if f.Visible then
            sh.Position = UDim2.fromOffset(f.AbsolutePosition.X - 7, f.AbsolutePosition.Y - 7)
            sh.Size = UDim2.fromOffset(f.AbsoluteSize.X + 14, f.AbsoluteSize.Y + 14)
        end
    end)
    return sh
end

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
    bindShadow(f)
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

local lightSave
local function fullbright(v)
    if v then
        lightSave = { Lighting.Brightness, Lighting.Ambient, Lighting.OutdoorAmbient, Lighting.FogEnd }
        Lighting.Brightness = 3
        Lighting.Ambient = Color3.fromRGB(190, 190, 190)
        Lighting.OutdoorAmbient = Color3.fromRGB(190, 190, 190)
        Lighting.FogEnd = 1e6
    elseif lightSave then
        Lighting.Brightness, Lighting.Ambient, Lighting.OutdoorAmbient, Lighting.FogEnd = table.unpack(lightSave)
        lightSave = nil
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

--===================== MOBIL: CAR KILL (v1.2) =======================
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
        local d = r and math