local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Teams = game:GetService("Teams")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

if game:GetService("CoreGui"):FindFirstChild("ModernMenu16x9") then
    game:GetService("CoreGui"):FindFirstChild("ModernMenu16x9"):Destroy()
end

-- ==========================================
-- 1. SCREEN GUI & IKON MENGAMBANG
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ModernMenu16x9"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = game:GetService("CoreGui")

local IconButton = Instance.new("ImageButton", ScreenGui)
IconButton.Name = "ToggleIcon"
IconButton.BackgroundColor3 = Color3.fromRGB(22, 24, 30)
IconButton.Position = UDim2.new(0.04, 0, 0.2, 0)
IconButton.Size = UDim2.new(0, 50, 0, 50)
IconButton.Image = "rbxassetid://6031094678"
IconButton.Draggable = true
Instance.new("UICorner", IconButton).CornerRadius = UDim.new(1, 0)
local IconStroke = Instance.new("UIStroke", IconButton)
IconStroke.Color = Color3.fromRGB(70, 130, 255)
IconStroke.Thickness = 2

-- ==========================================
-- 2. JENDELA MENU UTAMA (RASIO 16:9)
-- ==========================================
local MenuFrame = Instance.new("Frame", ScreenGui)
MenuFrame.Name = "MainMenu"
MenuFrame.BackgroundColor3 = Color3.fromRGB(18, 20, 26)
MenuFrame.Position = UDim2.new(0.22, 0, 0.22, 0)
MenuFrame.Size = UDim2.new(0, 528, 0, 297)
MenuFrame.Visible = false
MenuFrame.Active = true
MenuFrame.Draggable = true

local AspectRatio = Instance.new("UIAspectRatioConstraint", MenuFrame)
AspectRatio.AspectRatio = 16 / 9
Instance.new("UICorner", MenuFrame).CornerRadius = UDim.new(0, 12)
local MenuStroke = Instance.new("UIStroke", MenuFrame)
MenuStroke.Color = Color3.fromRGB(45, 50, 65)
MenuStroke.Thickness = 1.5

local TopBar = Instance.new("Frame", MenuFrame)
TopBar.BackgroundColor3 = Color3.fromRGB(24, 27, 35)
TopBar.Size = UDim2.new(1, 0, 0, 36)
Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 12)

local Title = Instance.new("TextLabel", TopBar)
Title.BackgroundTransparency = 1
Title.Position = UDim2.new(0, 14, 0, 0)
Title.Size = UDim2.new(0.7, 0, 1, 0)
Title.Font = Enum.Font.GothamBold
Title.Text = "CONTROL PANEL (16:9)"
Title.TextColor3 = Color3.fromRGB(240, 244, 255)
Title.TextSize = 13
Title.TextXAlignment = Enum.TextXAlignment.Left

local CloseBtn = Instance.new("TextButton", TopBar)
CloseBtn.BackgroundColor3 = Color3.fromRGB(200, 60, 70)
CloseBtn.Position = UDim2.new(1, -30, 0.5, -11)
CloseBtn.Size = UDim2.new(0, 22, 0, 22)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.TextSize = 11
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)
CloseBtn.MouseButton1Click:Connect(function() MenuFrame.Visible = false end)

-- ==========================================
-- 3. SIDEBAR & HALAMAN TAB
-- ==========================================
local SideBar = Instance.new("Frame", MenuFrame)
SideBar.BackgroundColor3 = Color3.fromRGB(22, 24, 32)
SideBar.Position = UDim2.new(0, 10, 0, 44)
SideBar.Size = UDim2.new(0, 120, 1, -54)
Instance.new("UICorner", SideBar).CornerRadius = UDim.new(0, 8)

local SideLayout = Instance.new("UIListLayout", SideBar)
SideLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
SideLayout.Padding = UDim.new(0, 6)
Instance.new("UIPadding", SideBar).PaddingTop = UDim.new(0, 8)

local PagesFolder = Instance.new("Folder", MenuFrame)
local tabs, pages = {}, {}

local function createTab(tabName)
    local tabBtn = Instance.new("TextButton", SideBar)
    tabBtn.BackgroundColor3 = Color3.fromRGB(32, 36, 48)
    tabBtn.Size = UDim2.new(0.88, 0, 0, 32)
    tabBtn.Font = Enum.Font.GothamSemibold
    tabBtn.Text = tabName
    tabBtn.TextColor3 = Color3.fromRGB(170, 180, 200)
    tabBtn.TextSize = 12
    Instance.new("UICorner", tabBtn).CornerRadius = UDim.new(0, 6)

    local page = Instance.new("ScrollingFrame", PagesFolder)
    page.Name = tabName .. "Page"
    page.BackgroundTransparency = 1
    page.Position = UDim2.new(0, 138, 0, 44)
    page.Size = UDim2.new(1, -148, 1, -54)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = Color3.fromRGB(70, 130, 255)
    page.Visible = false

    local list = Instance.new("UIListLayout", page)
    list.HorizontalAlignment = Enum.HorizontalAlignment.Center
    list.SortOrder = Enum.SortOrder.LayoutOrder
    list.Padding = UDim.new(0, 7)

    tabs[tabName] = tabBtn
    pages[tabName] = page

    tabBtn.MouseButton1Click:Connect(function()
        for name, p in pairs(pages) do p.Visible = (name == tabName) end
        for name, b in pairs(tabs) do
            b.BackgroundColor3 = (name == tabName) and Color3.fromRGB(65, 120, 240) or Color3.fromRGB(32, 36, 48)
            b.TextColor3 = (name == tabName) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(170, 180, 200)
        end
    end)
    return page
end

local MovePage = createTab("Gerakan")
local TeleportPage = createTab("Teleport")
local ItemPage = createTab("Ambil Item")
local TeamPage = createTab("Pilih Tim")

pages["Gerakan"].Visible = true
tabs["Gerakan"].BackgroundColor3 = Color3.fromRGB(65, 120, 240)
tabs["Gerakan"].TextColor3 = Color3.fromRGB(255, 255, 255)

-- ==========================================
-- KOMPONEN UI PEMBANTU
-- ==========================================
local function addToggle(parent, titleText, callback)
    local card = Instance.new("Frame", parent)
    card.BackgroundColor3 = Color3.fromRGB(26, 29, 38)
    card.Size = UDim2.new(0.97, 0, 0, 36)
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
    Instance.new("UIStroke", card).Color = Color3.fromRGB(40, 45, 60)

    local label = Instance.new("TextLabel", card)
    label.BackgroundTransparency = 1
    label.Position = UDim2.new(0, 10, 0, 0)
    label.Size = UDim2.new(0.68, 0, 1, 0)
    label.Font = Enum.Font.GothamSemibold
    label.Text = titleText
    label.TextColor3 = Color3.fromRGB(230, 235, 245)
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left

    local sw = Instance.new("TextButton", card)
    sw.BackgroundColor3 = Color3.fromRGB(180, 55, 65)
    sw.Position = UDim2.new(1, -60, 0.5, -11)
    sw.Size = UDim2.new(0, 50, 0, 22)
    sw.Font = Enum.Font.GothamBold
    sw.Text = "OFF"
    sw.TextColor3 = Color3.fromRGB(255, 255, 255)
    sw.TextSize = 11
    Instance.new("UICorner", sw).CornerRadius = UDim.new(0, 6)

    local enabled = false
    sw.MouseButton1Click:Connect(function()
        enabled = not enabled
        sw.Text = enabled and "ON" or "OFF"
        sw.BackgroundColor3 = enabled and Color3.fromRGB(45, 175, 95) or Color3.fromRGB(180, 55, 65)
        callback(enabled)
    end)
end

local function addStepper(parent, labelPrefix, defaultVal, step, minVal, maxVal, onChange)
    local card = Instance.new("Frame", parent)
    card.BackgroundColor3 = Color3.fromRGB(26, 29, 38)
    card.Size = UDim2.new(0.97, 0, 0, 36)
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
    Instance.new("UIStroke", card).Color = Color3.fromRGB(40, 45, 60)

    local val = defaultVal
    local lbl = Instance.new("TextLabel", card)
    lbl.BackgroundTransparency = 1
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.Size = UDim2.new(0.55, 0, 1, 0)
    lbl.Font = Enum.Font.GothamSemibold
    lbl.Text = labelPrefix .. ": " .. tostring(val)
    lbl.TextColor3 = Color3.fromRGB(230, 235, 245)
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left

    local minusBtn = Instance.new("TextButton", card)
    minusBtn.BackgroundColor3 = Color3.fromRGB(45, 50, 65)
    minusBtn.Position = UDim2.new(1, -74, 0.5, -12)
    minusBtn.Size = UDim2.new(0, 30, 0, 24)
    minusBtn.Font = Enum.Font.GothamBold
    minusBtn.Text = "-"
    minusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    minusBtn.TextSize = 14
    Instance.new("UICorner", minusBtn).CornerRadius = UDim.new(0, 6)

    local plusBtn = Instance.new("TextButton", card)
    plusBtn.BackgroundColor3 = Color3.fromRGB(65, 120, 240)
    plusBtn.Position = UDim2.new(1, -38, 0.5, -12)
    plusBtn.Size = UDim2.new(0, 30, 0, 24)
    plusBtn.Font = Enum.Font.GothamBold
    plusBtn.Text = "+"
    plusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    plusBtn.TextSize = 14
    Instance.new("UICorner", plusBtn).CornerRadius = UDim.new(0, 6)

    minusBtn.MouseButton1Click:Connect(function()
        val = math.max(minVal, val - step)
        lbl.Text = labelPrefix .. ": " .. tostring(val)
        onChange(val)
    end)

    plusBtn.MouseButton1Click:Connect(function()
        val = math.min(maxVal, val + step)
        lbl.Text = labelPrefix .. ": " .. tostring(val)
        onChange(val)
    end)
end

local function addButton(parent, text, color, callback)
    local btn = Instance.new("TextButton", parent)
    btn.BackgroundColor3 = color or Color3.fromRGB(55, 115, 230)
    btn.Size = UDim2.new(0.97, 0, 0, 34)
    btn.Font = Enum.Font.GothamSemibold
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 12
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
    btn.MouseButton1Click:Connect(callback)
    return btn
end

-- ==========================================
-- TAB 1: GERAKAN & PENGATUR KECEPATAN
-- ==========================================
local flySpeed = 60
local walkSpeed = 50

local noclipConn = nil
addToggle(MovePage, "Tembus Dinding (Noclip)", function(state)
    if state then
        noclipConn = RunService.Stepped:Connect(function()
                                local char = LocalPlayer.Character
            if char then
                for _, part in ipairs(char:GetDescendants()) do
                    if part:IsA("BasePart") and part.CanCollide then
                        part.CanCollide = false
                    end
                end
            end
        end)
    else
        if noclipConn then noclipConn:Disconnect() noclipConn = nil end
        local char = LocalPlayer.Character
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                    part.CanCollide = true
                end
            end
        end
    end
end)

local flyConn, bg, bv = nil, nil, nil
addToggle(MovePage, "Terbang (Fly)", function(state)
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")

    if state and hrp and hum then
        hum.PlatformStand = true
        bg = Instance.new("BodyGyro", hrp)
        bg.P = 9e4
        bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
        bg.CFrame = hrp.CFrame

        bv = Instance.new("BodyVelocity", hrp)
        bv.Velocity = Vector3.zero
        bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)

        flyConn = RunService.RenderStepped:Connect(function()
            if not char or not hrp or not hum then return end
            bg.CFrame = Camera.CFrame
            local moveDir = hum.MoveDirection
            if moveDir.Magnitude > 0 then
                local camLook = Camera.CFrame.LookVector
                local camRight = Camera.CFrame.RightVector
                local flatLook = Vector3.new(camLook.X, 0, camLook.Z).Unit
                local finalDir = (camLook * moveDir:Dot(flatLook)) + (camRight * moveDir:Dot(camRight))
                bv.Velocity = finalDir.Unit * flySpeed
            else
                bv.Velocity = Vector3.zero
            end
        end)
    else
        if flyConn then flyConn:Disconnect() flyConn = nil end
        if bg then bg:Destroy() bg = nil end
        if bv then bv:Destroy() bv = nil end
        if hum then hum.PlatformStand = false end
    end
end)

addStepper(MovePage, "Kecepatan Terbang", flySpeed, 15, 15, 300, function(v) flySpeed = v end)

local infJumpConn = nil
addToggle(MovePage, "Infinite Jump", function(state)
    if state then
        infJumpConn = UserInputService.JumpRequest:Connect(function()
            local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
        end)
    else
        if infJumpConn then infJumpConn:Disconnect() infJumpConn = nil end
    end
end)

local speedConn = nil
addToggle(MovePage, "Aktifkan Lari Cepat", function(state)
    if state then
        speedConn = RunService.Heartbeat:Connect(function()
            local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if hum and hum.WalkSpeed ~= walkSpeed then hum.WalkSpeed = walkSpeed end
        end)
    else
        if speedConn then speedConn:Disconnect() speedConn = nil end
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = 16 end
    end
end)

addStepper(MovePage, "Kecepatan Lari", walkSpeed, 10, 16, 250, function(v) walkSpeed = v end)

-- ==========================================
-- TAB 2: TELEPORT & TWEEN MOBIL / AUTO SPAWN
-- ==========================================
local PlayerInput = Instance.new("TextBox", TeleportPage)
PlayerInput.BackgroundColor3 = Color3.fromRGB(26, 29, 38)
PlayerInput.Size = UDim2.new(0.97, 0, 0, 34)
PlayerInput.Font = Enum.Font.Gotham
PlayerInput.PlaceholderText = "Ketik nama player, atau kosongkan/'Random'..."
PlayerInput.Text = ""
PlayerInput.TextColor3 = Color3.fromRGB(255, 255, 255)
PlayerInput.TextSize = 12
Instance.new("UICorner", PlayerInput).CornerRadius = UDim.new(0, 8)

local function resolveTargetPlayer()
    local input = PlayerInput.Text:lower()
    if input == "" or input == "random" then
        local others = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                table.insert(others, p)
            end
        end
        return #others > 0 and others[math.random(1, #others)] or nil
    end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and (plr.Name:lower():find(input) or plr.DisplayName:lower():find(input)) then
            return plr
        end
    end
    return nil
end

-- Fungsi Tween halus untuk memindahkan model mobil
local function tweenCarModel(carModel, targetCFrame, speedStudsPerSec)
    local currentPivot = carModel:GetPivot()
    local distance = (currentPivot.Position - targetCFrame.Position).Magnitude
    local duration = math.clamp(distance / (speedStudsPerSec or 180), 0.15, 2.5)

    local cfVal = Instance.new("CFrameValue")
    cfVal.Value = currentPivot

    local conn = cfVal:GetPropertyChangedSignal("Value"):Connect(function()
        if carModel and carModel.Parent then
            carModel:PivotTo(cfVal.Value)
        end
    end)

    local tween = TweenService:Create(cfVal, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {Value = targetCFrame})
    tween:Play()
    tween.Completed:Wait()
    conn:Disconnect()
    cfVal:Destroy()
end

-- Fungsi mencari mobil kosong atau auto-spawn mobil baru
local function getOrSpawnCar()
    local function findEmptyCar()
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("VehicleSeat") and not obj.Occupant then
                local model = obj:FindFirstAncestorOfClass("Model")
                if model then
                    for _, s in ipairs(model:GetDescendants()) do
                        if s:IsA("Seat") and not s:IsA("VehicleSeat") and not s.Occupant then
                            return model, obj, s
                        end
                    end
                end
            end
        end
        return nil, nil, nil
    end

    local car, driver, pass = findEmptyCar()
    if car then return car, driver, pass end

    -- Jika tidak ada mobil kosong, cari spawner mobil dan aktifkan otomatis
    local myHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if myHRP then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("ProximityPrompt") or obj:IsA("ClickDetector") then
                local label = (obj:IsA("ProximityPrompt") and (obj.ObjectText .. " " .. obj.ActionText) or obj.Parent.Name):lower()
                if label:find("car") or label:find("vehicle") or label:find("spawn") or label:find("mobil") then
                    local part = obj.Parent:IsA("BasePart") and obj.Parent or obj.Parent:FindFirstChildWhichIsA("BasePart")
                    if part then
                        myHRP.CFrame = part.CFrame + Vector3.new(0, 3, 0)
                        task.wait(0.2)
                        if obj:IsA("ProximityPrompt") and fireproximityprompt then fireproximityprompt(obj) end
                        if obj:IsA("ClickDetector") and fireclickdetector then fireclickdetector(obj) end
                        task.wait(0.8)
                        car, driver, pass = findEmptyCar()
                        if car then return car, driver, pass end
                    end
                end
            end
        end
    end
    return nil, nil, nil
end

addButton(TeleportPage, "Teleport ke Player (Sesuai Input)", Color3.fromRGB(55, 115, 230), function()
    local target = resolveTargetPlayer()
    local targetHRP = target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
    local myHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if targetHRP and myHRP then
        myHRP.CFrame = targetHRP.CFrame * CFrame.new(0, 2, 3)
    end
end)

addButton(TeleportPage, "Teleport ke Player Random", Color3.fromRGB(45, 165, 120), function()
    local others = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            table.insert(others, p)
        end
    end
    if #others > 0 then
        local targetHRP = others[math.random(1, #others)].Character.HumanoidRootPart
        local myHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if myHRP then myHRP.CFrame = targetHRP.CFrame * CFrame.new(0, 2, 3) end
    end
end)

addButton(TeleportPage, "Tween / Ambil Mobil ke Sini", Color3.fromRGB(215, 125, 45), function()
    local myHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not myHRP then return end
    local car = getOrSpawnCar()
    if car then
        tweenCarModel(car, myHRP.CFrame * CFrame.new(0, 3, -10), 220)
    end
end)

addButton(TeleportPage, "Tween Mobil -> Jemput Target -> Kembali", Color3.fromRGB(165, 65, 195), function()
    local targetPlr = resolveTargetPlayer()
    local myChar = LocalPlayer.Character
    local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
    local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
    local targetHRP = targetPlr and targetPlr.Character and targetPlr.Character:FindFirstChild("HumanoidRootPart")

    if not (myHRP and myHum and targetHRP) then return end

    local originCFrame = myHRP.CFrame
    local selectedCar, driverSeat, passengerSeat = getOrSpawnCar()
    if not (selectedCar and driverSeat and passengerSeat) then return end

    -- 1. Duduk di kursi pengemudi
    myHRP.CFrame = driverSeat.CFrame + Vector3.new(0, 2, 0)
    task.wait(0.2)
            driverSeat:Sit(myHum)
    task.wait(0.25)

    -- 2. Tween mobil ke dekat target dan tunggu target masuk ke kursi penumpang
    local startTime = tick()
    while tick() - startTime < 4.0 do
        if passengerSeat.Occupant or not targetHRP or not targetHRP.Parent then break end
        local offset = selectedCar:GetPivot():ToObjectSpace(passengerSeat.CFrame)
        local goalCFrame = targetHRP.CFrame * offset:Inverse()
        tweenCarModel(selectedCar, goalCFrame, 240)
        task.wait(0.1)
    end

    -- 3. Tween mobil kembali ke titik asal setelah target masuk
    task.wait(0.2)
    tweenCarModel(selectedCar, originCFrame * CFrame.new(0, 3, 0), 220)
end)

-- ==========================================
-- TAB 3: BRING ITEM SPESIFIK (FULL RANGE)
-- ==========================================
local ItemSearchBox = Instance.new("TextBox", ItemPage)
ItemSearchBox.BackgroundColor3 = Color3.fromRGB(26, 29, 38)
ItemSearchBox.Size = UDim2.new(0.97, 0, 0, 34)
ItemSearchBox.Font = Enum.Font.Gotham
ItemSearchBox.PlaceholderText = "Filter item (ak47, shotgun, keycard, dll)..."
ItemSearchBox.Text = ""
ItemSearchBox.TextColor3 = Color3.fromRGB(255, 255, 255)
ItemSearchBox.TextSize = 12
Instance.new("UICorner", ItemSearchBox).CornerRadius = UDim.new(0, 8)

local function bringSpecificItem(targetObj)
    local myHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not myHRP or not targetObj or not targetObj.Parent then return end

    if targetObj:IsA("Tool") then
        if not targetObj:IsDescendantOf(Workspace) then
            targetObj:Clone().Parent = LocalPlayer:WaitForChild("Backpack")
            return
        end
        local handle = targetObj:FindFirstChild("Handle") or targetObj:FindFirstChildWhichIsA("BasePart")
        if handle then
            handle.CFrame = myHRP.CFrame
            if firetouchinterest then
                firetouchinterest(myHRP, handle, 0)
                firetouchinterest(myHRP, handle, 1)
            end
        end
    elseif targetObj:IsA("ProximityPrompt") or targetObj:IsA("ClickDetector") then
        local parentPart = targetObj.Parent:IsA("BasePart") and targetObj.Parent or targetObj.Parent:FindFirstChildWhichIsA("BasePart")
        if parentPart then
            local oldCFrame = myHRP.CFrame
            myHRP.CFrame = parentPart.CFrame * CFrame.new(0, 2, 0)
            task.wait(0.12)
            if targetObj:IsA("ProximityPrompt") and fireproximityprompt then fireproximityprompt(targetObj) end
            if targetObj:IsA("ClickDetector") and fireclickdetector then fireclickdetector(targetObj) end
            task.wait(0.12)
            myHRP.CFrame = oldCFrame
        end
    end
end

local ItemListHolder = Instance.new("Frame", ItemPage)
ItemListHolder.BackgroundTransparency = 1
ItemListHolder.Size = UDim2.new(0.97, 0, 0, 0)
ItemListHolder.AutomaticSize = Enum.AutomaticSize.Y
ItemListHolder.LayoutOrder = 10

local ItemListLayout = Instance.new("UIListLayout", ItemListHolder)
ItemListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
ItemListLayout.Padding = UDim.new(0, 5)

local function refreshItemList()
    for _, child in ipairs(ItemListHolder:GetChildren()) do
        if child:IsA("TextButton") then child:Destroy() end
    end

    local filterText = ItemSearchBox.Text:lower()
    local foundItems = {}

    for _, root in ipairs({Workspace, ReplicatedStorage}) do
        for _, obj in ipairs(root:GetDescendants()) do
            if obj:IsA("Tool") and not Players:GetPlayerFromCharacter(obj.Parent) then
                if filterText == "" or obj.Name:lower():find(filterText) then
                    table.insert(foundItems, {name = obj.Name .. " [" .. root.Name .. "]", instance = obj})
                end
            elseif obj:IsA("ProximityPrompt") and root == Workspace then
                local rawName = (obj.ObjectText ~= "" and obj.ObjectText) or obj.Parent.Name
                if filterText == "" or rawName:lower():find(filterText) then
                    table.insert(foundItems, {name = rawName .. " [Prompt]", instance = obj})
                end
            elseif obj:IsA("ClickDetector") and root == Workspace then
                if filterText == "" or obj.Parent.Name:lower():find(filterText) then
                    table.insert(foundItems, {name = obj.Parent.Name .. " [Click]", instance = obj})
                end
            end
        end
    end

    for _, itemData in ipairs(foundItems) do
        local itemBtn = Instance.new("TextButton", ItemListHolder)
        itemBtn.BackgroundColor3 = Color3.fromRGB(36, 42, 56)
        itemBtn.Size = UDim2.new(1, 0, 0, 32)
        itemBtn.Font = Enum.Font.GothamSemibold
        itemBtn.Text = "Bring: " .. itemData.name
        itemBtn.TextColor3 = Color3.fromRGB(235, 245, 255)
        itemBtn.TextSize = 11
        Instance.new("UICorner", itemBtn).CornerRadius = UDim.new(0, 6)

        itemBtn.MouseButton1Click:Connect(function()
            bringSpecificItem(itemData.instance)
            itemBtn.Text = "Diambil: " .. itemData.name
            itemBtn.BackgroundColor3 = Color3.fromRGB(45, 160, 90)
        end)
    end
end

addButton(ItemPage, "Scan Seluruh Map & Storage", Color3.fromRGB(120, 70, 210), refreshItemList)
ItemSearchBox:GetPropertyChangedSignal("Text"):Connect(refreshItemList)

-- ==========================================
-- TAB 4: PILIH TIM (REMOTE / SPAWN / VOID KHUSUS CRIMINAL)
-- ==========================================
local function switchTeamRoutine(targetTeamObjOrName)
    local targetName = typeof(targetTeamObjOrName) == "Instance" and targetTeamObjOrName.Name or tostring(targetTeamObjOrName)
    local targetTeamObj = typeof(targetTeamObjOrName) == "Instance" and targetTeamObjOrName or nil

    if not targetTeamObj then
        for _, t in ipairs(Teams:GetTeams()) do
            if t.Name:lower():find(targetName:lower()) then
                targetTeamObj = t
                break
            end
        end
    end

    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")

    -- KHUSUS CRIMINAL: Keluar area menuju zona kriminal & void/respawn
    if targetName:lower():find("criminal") then
        if targetTeamObj then LocalPlayer.Team = targetTeamObj end
        if hrp and hum then
            local crimPad = nil
            for _, obj in ipairs(Workspace:GetDescendants()) do
                if obj:IsA("BasePart") and (obj.Name:lower():find("criminal") or obj.Name:lower():find("crim")) then
                    crimPad = obj
                    break
                end
            end
            hrp.CFrame = crimPad and (crimPad.CFrame + Vector3.new(0, 4, 0)) or (hrp.CFrame + Vector3.new(1500, 50, 1500))
            task.wait(0.8)
            hum.Health = 0
        end
        return
    end

    -- SELAIN CRIMINAL (INMATES, DLL): Tanpa Void / Tanpa Bundir
    for _, remote in ipairs(ReplicatedStorage:GetDescendants()) do
        if remote:IsA("RemoteEvent") or remote:IsA("RemoteFunction") then
            local rName = remote.Name:lower()
            if rName:find("team") or rName:find("role") or rName:find("job") or rName:find("faction") then
                pcall(function()
                    if remote:IsA("RemoteEvent") then
                        if targetTeamObj then remote:FireServer(targetTeamObj) end
                        remote:FireServer(targetName)
                        if targetTeamObj then remote:FireServer(targetTeamObj.TeamColor) end
                    else
                        if targetTeamObj then remote:InvokeServer(targetTeamObj) end
                        remote:InvokeServer(targetName)
                    end
                end)
            end
        end
    end

    if targetTeamObj then
        LocalPlayer.Team = targetTeamObj
        LocalPlayer.TeamColor = targetTeamObj.TeamColor
    end

    if hrp then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("SpawnLocation") or obj:IsA("BasePart") then
                local isMatchingSpawn = (obj:IsA("SpawnLocation") and targetTeamObj and obj.TeamColor == targetTeamObj.TeamColor)
                local isMatchingName = obj.Name:lower():find(targetName:lower())
                if isMatchingSpawn or isMatchingName then
                    hrp.CFrame = obj.CFrame + Vector3.new(0, 3.5, 0)
                    if firetouchinterest then
                        firetouchinterest(hrp, obj, 0)
                        firetouchinterest(hrp, obj, 1)
                    end
                    break
                end
            end
        end
    end
end

local function buildTeamButtons()
    for _, child in ipairs(TeamPage:GetChildren()) do
        if child:IsA("TextButton") then child:Destroy() end
    end

    local availableTeams = Teams:GetTeams()
    if #availableTeams > 0 then
        for _, t in ipairs(availableTeams) do
            if not t.Name:lower():find("guard") then
                addButton(TeamPage, "Pilih Tim: " .. t.Name, t.TeamColor.Color, function()
                    switchTeamRoutine(t)
                end)
            end
        end
    else
        addButton(TeamPage, "Jadi Criminals (Auto Keluar & Respawn)", Color3.fromRGB(200, 60, 60), function() switchTeamRoutine("Criminal") end)
        addButton(TeamPage, "Jadi Inmates (Tanpa Void/Bundir)", Color3.fromRGB(220, 125, 40), function() switchTeamRoutine("Inmate") end)
    end
end

buildTeamButtons()

IconButton.MouseButton1Click:Connect(function()
    MenuFrame.Visible = not MenuFrame.Visible
    if MenuFrame.Visible then
        refreshItemList()
        buildTeamButtons()
    end
end)
