--[[
    Prison Life Hub
    loadstring(game:HttpGet("https://raw.githubusercontent.com/USER/REPO/main/prisonlife.lua"))()
]]

pcall(function() if _G.PLHUB then _G.PLHUB:Destroy() end end)

local Players      = game:GetService("Players")
local UIS          = game:GetService("UserInputService")
local RunService   = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local RS           = game:GetService("ReplicatedStorage")
local WS           = game:GetService("Workspace")

local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")

local old = PG:FindFirstChild("PrisonLifeHub")
if old then old:Destroy() end

---------------------------------------------------------------------
-- HELPERS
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
local function stroke(o, c, t) return new("UIStroke", {Color = c or Color3.fromRGB(60,66,82), Thickness = t or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, o) end

local function getChar() return LP.Character end
local function getHum()  local c = LP.Character; return c and c:FindFirstChildOfClass("Humanoid") end
local function getHRP()  local c = LP.Character; return c and c:FindFirstChild("HumanoidRootPart") end

local state = {
    fly = false, infJump = false, noclip = false,
    speed = 50, flySpeed = 120, busy = false
}

---------------------------------------------------------------------
-- THEME
---------------------------------------------------------------------
local C = {
    bg      = Color3.fromRGB(15, 17, 23),
    panel   = Color3.fromRGB(24, 27, 36),
    panel2  = Color3.fromRGB(32, 36, 48),
    accent  = Color3.fromRGB(88, 140, 255),
    accent2 = Color3.fromRGB(120, 220, 170),
    text    = Color3.fromRGB(233, 237, 245),
    sub     = Color3.fromRGB(138, 147, 168),
    off     = Color3.fromRGB(52, 58, 74)
}
local FONT  = Enum.Font.GothamMedium
local FONTB = Enum.Font.GothamBold

---------------------------------------------------------------------
-- GUI SHELL
---------------------------------------------------------------------
local gui = new("ScreenGui", {
    Name = "PrisonLifeHub",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 999,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, PG)
_G.PLHUB = gui

-- NOTIF
local notifHolder = new("Frame", {
    Size = UDim2.fromOffset(320, 0), Position = UDim2.new(0.5, -160, 0, 18),
    BackgroundTransparency = 1, Parent = gui
}, gui)
local notifLayout = new("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, notifHolder)

local function notify(msg)
    local f = new("Frame", {
        Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = C.panel,
        BackgroundTransparency = 1, Parent = notifHolder
    }, notifHolder)
    corner(f, 8); stroke(f, C.accent, 1)
    local lbl = new("TextLabel", {
        Size = UDim2.new(1, -20, 1, 0), Position = UDim2.fromOffset(10, 0),
        BackgroundTransparency = 1, Font = FONT, TextSize = 13,
        TextColor3 = C.text, TextTransparency = 1, Text = msg,
        TextXAlignment = Enum.TextXAlignment.Left, Parent = f
    }, f)
    TweenService:Create(f, TweenInfo.new(0.2), {BackgroundTransparency = 0}):Play()
    TweenService:Create(lbl, TweenInfo.new(0.2), {TextTransparency = 0}):Play()
    task.delay(2.4, function()
        TweenService:Create(f, TweenInfo.new(0.25), {BackgroundTransparency = 1}):Play()
        TweenService:Create(lbl, TweenInfo.new(0.25), {TextTransparency = 1}):Play()
        task.wait(0.3); f:Destroy()
    end)
end

---------------------------------------------------------------------
-- DRAG
---------------------------------------------------------------------
local function makeDraggable(frame, handle)
    handle = handle or frame
    local dragging, dragStart, startPos
    handle.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = i.Position
            startPos = frame.Position
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - dragStart
            frame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + d.X,
                startPos.Y.Scale, startPos.Y.Offset + d.Y
            )
        end
    end)
end

---------------------------------------------------------------------
-- ICON
---------------------------------------------------------------------
local iconGroup = new("CanvasGroup", {
    Size = UDim2.fromOffset(52, 52), Position = UDim2.new(0, 24, 0, 120),
    BackgroundTransparency = 1, Parent = gui
})
local iconScale = new("UIScale", {Scale = 1}, iconGroup)

local icon = new("TextButton", {
    Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.panel,
    Text = "PL", Font = FONTB, TextSize = 17, TextColor3 = C.accent,
    AutoButtonColor = false, Parent = iconGroup
}, iconGroup)
corner(icon, 26); stroke(icon, C.accent, 1.5)
makeDraggable(iconGroup, icon)

---------------------------------------------------------------------
-- MAIN WINDOW
---------------------------------------------------------------------
local mainGroup = new("CanvasGroup", {
    Size = UDim2.fromOffset(316, 452), Position = UDim2.new(0, 88, 0, 120),
    BackgroundTransparency = 1, Visible = false, Parent = gui
})
local mainScale = new("UIScale", {Scale = 0.85}, mainGroup)

local main = new("Frame", {
    Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.bg,
    BackgroundTransparency = 0, Parent = mainGroup
}, mainGroup)
corner(main, 14); stroke(main, Color3.fromRGB(48, 54, 70), 1)

local header = new("Frame", {
    Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1, Parent = main
}, main)
makeDraggable(mainGroup, header)

new("TextLabel", {
    Size = UDim2.new(1, -60, 1, 0), Position = UDim2.fromOffset(16, 0),
    BackgroundTransparency = 1, Font = FONTB, TextSize = 16,
    TextColor3 = C.text, Text = "Prison Life Hub",
    TextXAlignment = Enum.TextXAlignment.Left, Parent = header
}, header)

new("TextLabel", {
    Size = UDim2.new(1, -60, 0, 14), Position = UDim2.fromOffset(16, 26),
    BackgroundTransparency = 1, Font = FONT, TextSize = 11,
    TextColor3 = C.sub, Text = "movement / tween / items",
    TextXAlignment = Enum.TextXAlignment.Left, Parent = header
}, header)

local closeBtn = new("TextButton", {
    Size = UDim2.fromOffset(26, 26), Position = UDim2.new(1, -38, 0, 10),
    BackgroundColor3 = C.panel2, Text = "×", Font = FONTB, TextSize = 18,
    TextColor3 = C.sub, AutoButtonColor = false, Parent = header
}, header)
corner(closeBtn, 8)

local scroll = new("ScrollingFrame", {
    Size = UDim2.new(1, -24, 1, -60), Position = UDim2.fromOffset(12, 52),
    BackgroundTransparency = 1, BorderSizePixel = 0,
    ScrollBarThickness = 3, ScrollBarImageColor3 = C.off,
    CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
    Parent = main
}, main)
new("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, scroll)

---------------------------------------------------------------------
-- WIDGETS
---------------------------------------------------------------------
local function section(title)
    local f = new("Frame", {Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, Parent = scroll}, scroll)
    new("TextLabel", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        Font = FONTB, TextSize = 11, TextColor3 = C.accent,
        Text = string.upper(title), TextXAlignment = Enum.TextXAlignment.Left, Parent = f
    }, f)
    return f
end

local function toggle(label, default, cb)
    local f = new("Frame", {Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = C.panel, Parent = scroll}, scroll)
    corner(f, 9); stroke(f, Color3.fromRGB(40, 45, 58), 1)
    new("TextLabel", {
        Size = UDim2.new(1, -60, 1, 0), Position = UDim2.fromOffset(12, 0),
        BackgroundTransparency = 1, Font = FONT, TextSize = 13,
        TextColor3 = C.text, Text = label, TextXAlignment = Enum.TextXAlignment.Left, Parent = f
    }, f)
    local sw = new("Frame", {Size = UDim2.fromOffset(38, 20), Position = UDim2.new(1, -50, 0.5, -10), BackgroundColor3 = C.off, Parent = f}, f)
    corner(sw, 10)
    local dot = new("Frame", {Size = UDim2.fromOffset(14, 14), Position = UDim2.fromOffset(3, 3), BackgroundColor3 = C.text, Parent = sw}, sw)
    corner(dot, 7)

    local on = default
    local function render()
        TweenService:Create(sw, TweenInfo.new(0.16), {BackgroundColor3 = on and C.accent or C.off}):Play()
        TweenService:Create(dot, TweenInfo.new(0.16), {Position = UDim2.fromOffset(on and 21 or 3, 3)}):Play()
    end
    local btn = new("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Parent = f}, f)
    btn.MouseButton1Click:Connect(function()
        on = not on; render(); cb(on)
    end)
    render()
    return f
end

local function slider(label, min, max, default, cb)
    local holder = new("Frame", {Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = C.panel, Parent = scroll}, scroll)
    corner(holder, 9); stroke(holder, Color3.fromRGB(40, 45, 58), 1)
    local lbl = new("TextLabel", {
        Size = UDim2.new(1, -24, 0, 20), Position = UDim2.fromOffset(12, 4),
        BackgroundTransparency = 1, Font = FONT, TextSize = 12,
        TextColor3 = C.sub, Text = label .. "  " .. default,
        TextXAlignment = Enum.TextXAlignment.Left, Parent = holder
    }, holder)
    local track = new("Frame", {
        Size = UDim2.new(1, -24, 0, 6), Position = UDim2.new(0, 12, 0, 30),
        BackgroundColor3 = C.off, Parent = holder
    }, holder)
    corner(track, 3)
    local fill = new("Frame", {
        Size = UDim2.fromScale((default - min) / (max - min), 1),
        BackgroundColor3 = C.accent, Parent = track
    }, track)
    corner(fill, 3)
    local knob = new("Frame", {
        Size = UDim2.fromOffset(12, 12), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new((default - min) / (max - min), 0, 0.5, 0),
        BackgroundColor3 = C.text, Parent = track
    }, track)
    corner(knob, 6)

    local dragging = false
    local function apply(x)
        local rel = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        local val = math.floor(min + rel * (max - min) + 0.5)
        fill.Size = UDim2.fromScale(rel, 1)
        knob.Position = UDim2.new(rel, 0, 0.5, 0)
        lbl.Text = label .. "  " .. val
        cb(val)
    end

    track.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true; apply(i.Position.X)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            apply(i.Position.X)
        end
    end)
    return holder
end

local function button(label, cb, color)
    local b = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = color or C.panel2,
        Font = FONT, TextSize = 13, TextColor3 = C.text,
        Text = label, AutoButtonColor = false, Parent = scroll
    }, scroll)
    corner(b, 9); stroke(b, Color3.fromRGB(48, 54, 70), 1)
    b.MouseEnter:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.14), {BackgroundColor3 = C.accent}):Play()
    end)
    b.MouseLeave:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.14), {BackgroundColor3 = color or C.panel2}):Play()
    end)
    b.MouseButton1Click:Connect(cb)
    return b
end

local function openWindow(v)
    if v then
        mainGroup.Visible = true
        mainScale.Scale = 0.85
        mainGroup.GroupTransparency = 1
        TweenService:Create(mainScale, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
        TweenService:Create(mainGroup, TweenInfo.new(0.18), {GroupTransparency = 0}):Play()
    else
        TweenService:Create(mainScale, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Scale = 0.85}):Play()
        local t = TweenService:Create(mainGroup, TweenInfo.new(0.16), {GroupTransparency = 1})
        t.Completed:Connect(function() mainGroup.Visible = false end)
        t:Play()
    end
end

local opened = false
icon.MouseButton1Click:Connect(function()
    opened = not opened
    openWindow(opened)
    TweenService:Create(iconScale, TweenInfo.new(0.12), {Scale = 0.92}):Play()
    task.delay(0.12, function()
        TweenService:Create(iconScale, TweenInfo.new(0.16, Enum.EasingStyle.Back), {Scale = 1}):Play()
    end)
end)
closeBtn.MouseButton1Click:Connect(function()
    opened = false; openWindow(false)
end)

---------------------------------------------------------------------
-- MOVEMENT
---------------------------------------------------------------------
local flyBV, flyConn
local keys = {}

UIS.InputBegan:Connect(function(i, gp)
    if not gp then keys[i.KeyCode] = true end
end)
UIS.InputEnded:Connect(function(i)
    keys[i.KeyCode] = false
end)

local function stopFly()
    state.fly = false
    if flyConn then flyConn:Disconnect(); flyConn = nil end
    if flyBV then flyBV:Destroy(); flyBV = nil end
    local h = getHum(); if h then h.PlatformStand = false end
end

local function startFly()
    local hrp, hum = getHRP(), getHum()
    if not hrp or not hum then notify("Character belum ada") return end
    stopFly()
    hum.PlatformStand = true
    flyBV = new("BodyVelocity", {MaxForce = Vector3.new(1e5, 1e5, 1e5), Velocity = Vector3.new()}, hrp)
    state.fly = true
    flyConn = RunService.RenderStepped:Connect(function()
        if not getHRP() or not flyBV then stopFly() return end
        local cam = WS.CurrentCamera
        if not cam then return end
        local dir = Vector3.new()
        if keys[Enum.KeyCode.W] then dir += cam.CFrame.LookVector end
        if keys[Enum.KeyCode.S] then dir -= cam.CFrame.LookVector end
        if keys[Enum.KeyCode.A] then dir -= cam.CFrame.RightVector end
        if keys[Enum.KeyCode.D] then dir += cam.CFrame.RightVector end
        if keys[Enum.KeyCode.Space] then dir += Vector3.new(0, 1, 0) end
        if keys[Enum.KeyCode.LeftControl] then dir -= Vector3.new(0, 1, 0) end
        if dir.Magnitude > 0 then dir = dir.Unit end
        flyBV.Velocity = dir * state.flySpeed
    end)
end

UIS.JumpRequest:Connect(function()
    if not state.infJump then return end
    local h = getHum()
    if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
end)

RunService.Stepped:Connect(function()
    if not state.noclip then return end
    local c = getChar()
    if c then
        for _, p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
        end
    end
end)

section("Movement")

toggle("Fly", false, function(v)
    if v then startFly() else stopFly() end
end)

slider("Fly Speed", 20, 400, state.flySpeed, function(v)
    state.flySpeed = v
end)

toggle("Infinite Jump", false, function(v)
    state.infJump = v
end)

toggle("Noclip", false, function(v)
    state.noclip = v
    if not v then
        local c = getChar()
        if c then
            for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = true end
            end
        end
    end
end)

slider("Walk Speed", 16, 300, state.speed, function(v)
    state.speed = v
    local h = getHum(); if h then h.WalkSpeed = v end
end)

---------------------------------------------------------------------
-- CAR / TWEEN GRAB
---------------------------------------------------------------------
local function findCar()
    local hrp = getHRP()
    if not hrp then return nil end
    local best, bestDist
    for _, d in ipairs(WS:GetDescendants()) do
        if d:IsA("VehicleSeat") and d:IsDescendantOf(WS) then
            local model = d:FindFirstAncestorOfClass("Model")
            if model and model ~= LP.Character then
                local ref = model.PrimaryPart or d
                local dist = (ref.Position - hrp.Position).Magnitude
                if not bestDist or dist < bestDist then
                    best, bestDist = model, dist
                end
            end
        end
    end
    return best, bestDist
end

local function spawnCar(pos)
    local model = new("Model", {Name = "PL_TweenCar"}, WS)
    local body = new("Part", {
        Size = Vector3.new(4.5, 1.6, 8), Anchored = true,
        Color = Color3.fromRGB(178, 52, 52), Material = Enum.Material.SmoothPlastic,
        TopSurface = Enum.SurfaceType.Smooth, Parent = model
    }, model)
    local seat = new("VehicleSeat", {
        Size = Vector3.new(1.8, 0.4, 1.8), Anchored = true,
        CFrame = body.CFrame * CFrame.new(0, 0.9, 0.4), Parent = model
    }, model)
    local weld = new("WeldConstraint", {Part0 = body, Part1 = seat}, seat)
    model.PrimaryPart = body
    model:PivotTo(CFrame.new(pos))
    return model, seat
end

local function tweenModel(model, goal, dur)
    local start = model:GetPivot()
    local t0 = os.clock()
    while true do
        local a = math.clamp((os.clock() - t0) / dur, 0, 1)
        local e = 1 - (1 - a) ^ 3
        model:PivotTo(start:Lerp(goal, e))
        if a >= 1 then break end
        RunService.RenderStepped:Wait()
    end
end

local function grabPlayer(target)
    if state.busy then notify("Masih proses, tunggu") return end
    local hrp = getHRP()
    local tChar = target.Character
    local tHRP = tChar and tChar:FindFirstChild("HumanoidRootPart")
    local tHum = tChar and tChar:FindFirstChildOfClass("Humanoid")
    if not hrp or not tHRP or not tHum then notify("Target tidak valid") return end

    state.busy = true
    local car, seat = findCar()
    if not car then
        car, seat = spawnCar(tHRP.Position + Vector3.new(0, 80, 0))
        notify("Tidak ada mobil, spawn baru")
    else
        seat = car:FindFirstChildWhichIsA("VehicleSeat")
    end
    if not seat then car:Destroy(); state.busy = false; notify("Mobil rusak") return end

    local homeCF = hrp.CFrame * CFrame.new(0, 0, -14)
    local targetCF = tHRP.CFrame * CFrame.new(0, 2.5, 0)

    tweenModel(car, targetCF, 0.32)
    task.wait(0.05)

    pcall(function() tHum.Sit = false end)
    tHRP.CFrame = seat.CFrame * CFrame.new(0, 3, 0)
    task.wait(0.1)
    pcall(function() seat:Sit(tHum) end)
    task.wait(0.1)

    tweenModel(car, homeCF, 0.32)
    task.wait(0.5)
    car:Destroy()
    state.busy = false
end

section("Tween Player")

local playerList = new("Frame", {
    Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1,
    AutomaticSize = Enum.AutomaticSize.Y, Parent = scroll
}, scroll)
new("UIListLayout", {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder}, playerList)

local function refreshPlayers()
    for _, c in ipairs(playerList:GetChildren()) do
        if c:IsA("TextButton") then c:Destroy() end
    end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            local b = new("TextButton", {
                Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = C.panel,
                Font = FONT, TextSize = 12, TextColor3 = C.text,
                Text = "→ " .. p.DisplayName .. "  (@" .. p.Name .. ")",
                AutoButtonColor = false, Parent = playerList
            }, playerList)
            corner(b, 8); stroke(b, Color3.fromRGB(40, 45, 58), 1)
            b.MouseButton1Click:Connect(function() grabPlayer(p) end)
        end
    end
end

button("Refresh Pemain", refreshPlayers)
refreshPlayers()
Players.PlayerAdded:Connect(function() task.wait(0.5); refreshPlayers() end)
Players.PlayerRemoving:Connect(function() task.wait(0.1); refreshPlayers() end)

---------------------------------------------------------------------
-- ITEMS / BRING EVERYTHING
---------------------------------------------------------------------
local picked = {}

local function scanTools()
    local list, seen = {}, {}
    for _, d in ipairs(RS:GetDescendants()) do
        if d:IsA("Tool") and not seen[d.Name] then
            seen[d.Name] = true
            table.insert(list, d)
        end
    end
    table.sort(list, function(a, b) return a.Name < b.Name end)
    return list
end

local function give(tool)
    local bp = LP:FindFirstChildOfClass("Backpack")
    if not bp then notify("Backpack tidak ada") return end
    if bp:FindFirstChild(tool.Name) then return end
    local c = tool:Clone()
    c.Parent = bp
end

local function buildItemList()
    for _, c in ipairs(itemList:GetChildren()) do
        if c:IsA("TextButton") then c:Destroy() end
    end
    local tools = scanTools()
    if #tools == 0 then
        new("TextLabel", {
            Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1,
            Font = FONT, TextSize = 12, TextColor3 = C.sub,
            Text = "Tidak ada tool di ReplicatedStorage", Parent = itemList
        }, itemList)
        return
    end
    for _, t in ipairs(tools) do
        local b = new("TextButton", {
            Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = C.panel,
            Font = FONT, TextSize = 12, TextColor3 = C.sub,
            Text = "  [ ]  " .. t.Name, TextXAlignment = Enum.TextXAlignment.Left,
            AutoButtonColor = false, Parent = itemList
        }, itemList)
        corner(b, 7); stroke(b, Color3.fromRGB(40, 45, 58), 1)
        b.MouseButton1Click:Connect(function()
            picked[t.Name] = (not picked[t.Name]) and t or nil
            b.Text = (picked[t.Name] and "  [x]  " or "  [ ]  ") .. t.Name
            TweenService:Create(b, TweenInfo.new(0.12), {
                TextColor3 = picked[t.Name] and C.accent2 or C.sub,
                BackgroundColor3 = picked[t.Name] and C.panel2 or C.panel
            }):Play()
        end)
    end
end

section("Items")

local itemList = new("Frame", {
    Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1,
    AutomaticSize = Enum.AutomaticSize.Y, Parent = scroll
}, scroll)
new("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, itemList)

buildItemList()

button("Ambil yang Dipilih", function()
    local n = 0
    for name, tool in pairs(picked) do
        if tool and tool.Parent then give(tool); n += 1 end
    end
    notify(n > 0 and (n .. " item diambil") or "Belum ada yang dipilih")
end)

button("Ambil Semua", function()
    local tools = scanTools()
    for _, t in ipairs(tools) do give(t) end
    notify(#tools .. " item diambil")
end, C.panel2)

button("Refresh Daftar Item", buildItemList)

---------------------------------------------------------------------
-- LIFECYCLE
---------------------------------------------------------------------
LP.CharacterAdded:Connect(function()
    task.wait(0.6)
    local h = getHum()
    if h then h.WalkSpeed = state.speed end
    if state.fly then task.wait(0.2); startFly() end
end)

notify("Prison Life Hub dimuat")