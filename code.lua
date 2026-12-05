local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- Menghapus UI lama jika skrip dijalankan ulang
if game:GetService("CoreGui"):FindFirstChild("ModernMenuUI") then
    game:GetService("CoreGui"):FindFirstChild("ModernMenuUI"):Destroy()
end

-- ==========================================
-- 1. INISIALISASI SCREEN GUI & IKON MENGAMBANG
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ModernMenuUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = game:GetService("CoreGui") -- Ubah ke LocalPlayer:WaitForChild("PlayerGui") untuk Roblox Studio

local IconButton = Instance.new("ImageButton")
IconButton.Name = "ToggleIcon"
IconButton.Parent = ScreenGui
IconButton.BackgroundColor3 = Color3.fromRGB(22, 24, 30)
IconButton.Position = UDim2.new(0.05, 0, 0.2, 0)
IconButton.Size = UDim2.new(0, 52, 0, 52)
IconButton.Image = "rbxassetid://6031094678"
IconButton.Draggable = true

local IconCorner = Instance.new("UICorner")
IconCorner.CornerRadius = UDim.new(1, 0)
IconCorner.Parent = IconButton

local IconStroke = Instance.new("UIStroke")
IconStroke.Color = Color3.fromRGB(70, 130, 255)
IconStroke.Thickness = 2
IconStroke.Parent = IconButton

-- ==========================================
-- 2. JENDELA MENU UTAMA (MODERN DARK THEME)
-- ==========================================
local MenuFrame = Instance.new("Frame")
MenuFrame.Name = "MainMenu"
MenuFrame.Parent = ScreenGui
MenuFrame.BackgroundColor3 = Color3.fromRGB(18, 20, 26)
MenuFrame.Position = UDim2.new(0.28, 0, 0.2, 0)
MenuFrame.Size = UDim2.new(0, 360, 0, 380)
MenuFrame.Visible = false
MenuFrame.Active = true
MenuFrame.Draggable = true

local MenuCorner = Instance.new("UICorner")
MenuCorner.CornerRadius = UDim.new(0, 12)
MenuCorner.Parent = MenuFrame

local MenuStroke = Instance.new("UIStroke")
MenuStroke.Color = Color3.fromRGB(45, 50, 65)
MenuStroke.Thickness = 1.5
MenuStroke.Parent = MenuFrame

-- Header / Top Bar
local TopBar = Instance.new("Frame")
TopBar.Parent = MenuFrame
TopBar.BackgroundColor3 = Color3.fromRGB(24, 27, 35)
TopBar.Size = UDim2.new(1, 0, 0, 42)

local TopBarCorner = Instance.new("UICorner")
TopBarCorner.CornerRadius = UDim.new(0, 12)
TopBarCorner.Parent = TopBar

local Title = Instance.new("TextLabel")
Title.Parent = TopBar
Title.BackgroundTransparency = 1
Title.Position = UDim2.new(0, 14, 0, 0)
Title.Size = UDim2.new(0.7, 0, 1, 0)
Title.Font = Enum.Font.GothamBold
Title.Text = "CONTROL PANEL"
Title.TextColor3 = Color3.fromRGB(240, 244, 255)
Title.TextSize = 14
Title.TextXAlignment = Enum.TextXAlignment.Left

local CloseBtn = Instance.new("TextButton")
CloseBtn.Parent = TopBar
CloseBtn.BackgroundColor3 = Color3.fromRGB(200, 60, 70)
CloseBtn.Position = UDim2.new(1, -34, 0.5, -12)
CloseBtn.Size = UDim2.new(0, 24, 0, 24)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.TextSize = 12

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 6)
CloseCorner.Parent = CloseBtn

CloseBtn.MouseButton1Click:Connect(function()
    MenuFrame.Visible = false
end)

-- ==========================================
-- 3. SISTEM TAB KATEGORI
-- ==========================================
local TabBar = Instance.new("Frame")
TabBar.Parent = MenuFrame
TabBar.BackgroundColor3 = Color3.fromRGB(22, 24, 32)
TabBar.Position = UDim2.new(0, 12, 0, 50)
TabBar.Size = UDim2.new(1, -24, 0, 34)

local TabBarCorner = Instance.new("UICorner")
TabBarCorner.CornerRadius = UDim.new(0, 8)
TabBarCorner.Parent = TabBar

local TabLayout = Instance.new("UIListLayout")
TabLayout.Parent = TabBar
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
TabLayout.VerticalAlignment = Enum.VerticalAlignment.Center
TabLayout.Padding = UDim.new(0, 6)

local PagesFolder = Instance.new("Folder")
PagesFolder.Name = "Pages"
PagesFolder.Parent = MenuFrame

local tabs = {}
local pages = {}

local function createTab(tabName)
    local tabBtn = Instance.new("TextButton")
    tabBtn.Parent = TabBar
    tabBtn.BackgroundColor3 = Color3.fromRGB(32, 36, 48)
    tabBtn.Size = UDim2.new(0.31, 0, 0, 26)
    tabBtn.Font = Enum.Font.GothamSemibold
    tabBtn.Text = tabName
    tabBtn.TextColor3 = Color3.fromRGB(170, 180, 200)
    tabBtn.TextSize = 12

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = tabBtn

    local page = Instance.new("ScrollingFrame")
    page.Name = tabName .. "Page"
    page.Parent = PagesFolder
    page.BackgroundTransparency = 1
    page.Position = UDim2.new(0, 12, 0, 92)
    page.Size = UDim2.new(1, -24, 1, -104)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = Color3.fromRGB(70, 130, 255)
    page.Visible = false

    local list = Instance.new("UIListLayout")
    list.Parent = page
    list.HorizontalAlignment = Enum.HorizontalAlignment.Center
    list.SortOrder = Enum.SortOrder.LayoutOrder
    list.Padding = UDim.new(0, 8)

    tabs[tabName] = tabBtn
    pages[tabName] = page

    tabBtn.MouseButton1Click:Connect(function()
        for name, p in pairs(pages) do
            p.Visible = (name == tabName)
        end
        for name, b in pairs(tabs) do
            if name == tabName then
                b.BackgroundColor3 = Color3.fromRGB(65, 120, 240)
                b.TextColor3 = Color3.fromRGB(255, 255, 255)
            else
                b.BackgroundColor3 = Color3.fromRGB(32, 36, 48)
                b.TextColor3 = Color3.fromRGB(170, 180, 200)
            end
        end
    end)

    return page
end

local MovePage = createTab("Gerakan")
local TeleportPage = createTab("Teleport")
local ItemPage = createTab("Ambil Item")

-- Aktifkan tab pertama secara default
pages["Gerakan"].Visible = true
tabs["Gerakan"].BackgroundColor3 = Color3.fromRGB(65, 120, 240)
tabs["Gerakan"].TextColor3 = Color3.fromRGB(255, 255, 255)

-- ==========================================
-- KOMPONEN UI PEMBANTU (CARD TOGGLE & BUTTON)
-- ==========================================
local function addToggle(parent, titleText, callback)
    local card = Instance.new("Frame")
    card.Parent = parent
    card.BackgroundColor3 = Color3.fromRGB(26, 29, 38)
    card.Size = UDim2.new(0.98, 0, 0, 42)

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = card

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(40, 45, 60)
    stroke.Thickness = 1
    stroke.Parent = card

    local label = Instance.new("TextLabel")
    label.Parent = card
    label.BackgroundTransparency = 1
    label.Position = UDim2.new(0, 12, 0, 0)
    label.Size = UDim2.new(0.65, 0, 1, 0)
    label.Font = Enum.Font.GothamSemibold
    label.Text = titleText
    label.TextColor3 = Color3.fromRGB(230, 235, 245)
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left

    local switchBtn = Instance.new("TextButton")
    switchBtn.Parent = card
    switchBtn.BackgroundColor3 = Color3.fromRGB(180, 55, 65)
    switchBtn.Position = UDim2.new(1, -68, 0.5, -13)
    switchBtn.Size = UDim2.new(0, 56, 0, 26)
    switchBtn.Font = Enum.Font.GothamBold
    switchBtn.Text = "OFF"
    switchBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    switchBtn.TextSize = 11

    local swCorner = Instance.new("UICorner")
    swCorner.CornerRadius = UDim.new(0, 6)
    swCorner.Parent = switchBtn

    local enabled = false
    switchBtn.MouseButton1Click:Connect(function()
        enabled = not enabled
        if enabled then
            switchBtn.Text = "ON"
            switchBtn.BackgroundColor3 = Color3.fromRGB(45, 175, 95)
        else
            switchBtn.Text = "OFF"
            switchBtn.BackgroundColor3 = Color3.fromRGB(180, 55, 65)
        end
        callback(enabled)
    end)
end

local function addButton(parent, text, accentColor, callback)
    local btn = Instance.new("TextButton")
    btn.Parent = parent
    btn.BackgroundColor3 = accentColor or Color3.fromRGB(55, 115, 230)
    btn.Size = UDim2.new(0.98, 0, 0, 38)
    btn.Font = Enum.Font.GothamSemibold
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 13

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = btn

    btn.MouseButton1Click:Connect(callback)
    return btn
end

-- ==========================================
-- TAB 1: GERAKAN (NOCLIP, FLY, INF JUMP, SPEED)
-- ==========================================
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
local flySpeed = 60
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
addToggle(MovePage, "Lari Cepat (Speed 50)", function(state)
    if state then
        speedConn = RunService.Heartbeat:Connect(function()
            local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if hum and hum.WalkSpeed ~= 50 then hum.WalkSpeed = 50 end
        end)
    else
        if speedConn then speedConn:Disconnect() speedConn = nil end
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = 16 end
    end
end)

-- ==========================================
-- TAB 2: TELEPORT (PLAYER & MOBIL)
-- ==========================================
local PlayerInput = Instance.new("TextBox")
PlayerInput.Parent = TeleportPage
PlayerInput.BackgroundColor3 = Color3.fromRGB(26, 29, 38)
PlayerInput.Size = UDim2.new(0.98, 0, 0, 38)
PlayerInput.Font = Enum.Font.Gotham
PlayerInput.PlaceholderText = "Ketik nama player (sebagian boleh)..."
PlayerInput.Text = ""
PlayerInput.TextColor3 = Color3.fromRGB(255, 255, 255)
PlayerInput.TextSize = 12

local InputCorner = Instance.new("UICorner")
InputCorner.CornerRadius = UDim.new(0, 8)
InputCorner.Parent = PlayerInput

addButton(TeleportPage, "Teleport ke Player", Color3.fromRGB(55, 115, 230), function()
    local targetName = PlayerInput.Text:lower()
    if targetName == "" then return end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and (plr.Name:lower():find(targetName) or plr.DisplayName:lower():find(targetName)) then
            local targetHRP = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
            local myHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if targetHRP and myHRP then
                myHRP.CFrame = targetHRP.CFrame * CFrame.new(0, 2, 3)
                break
            end
        end
    end
end)

addButton(TeleportPage, "Teleport Mobil Terdekat ke Sini", Color3.fromRGB(215, 125, 45), function()
    local myHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not myHRP then return end

    local nearestSeat = nil
    local shortestDist = math.huge

    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("VehicleSeat") and not obj.Occupant then
            local dist = (obj.Position - myHRP.Position).Magnitude
            if dist < shortestDist then
                shortestDist = dist
                nearestSeat = obj
            end
        end
    end

    if nearestSeat then
        local carModel = nearestSeat:FindFirstAncestorOfClass("Model")
        local targetCFrame = myHRP.CFrame * CFrame.new(0, 3, -10)
        if carModel then
            carModel:PivotTo(targetCFrame)
        else
            nearestSeat.CFrame = targetCFrame
        end
    end
end)

-- ==========================================
-- TAB 3: PILIH & BRING ITEM SPESIFIK
-- ==========================================
local ItemSearchBox = Instance.new("TextBox")
ItemSearchBox.Parent = ItemPage
ItemSearchBox.BackgroundColor3 = Color3.fromRGB(26, 29, 38)
ItemSearchBox.Size = UDim2.new(0.98, 0, 0, 36)
ItemSearchBox.Font = Enum.Font.Gotham
ItemSearchBox.PlaceholderText = "Filter nama item (misal: ak47, shotgun)..."
ItemSearchBox.Text = ""
ItemSearchBox.TextColor3 = Color3.fromRGB(255, 255, 255)
ItemSearchBox.TextSize = 12

local SearchCorner = Instance.new("UICorner")
SearchCorner.CornerRadius = UDim.new(0, 8)
SearchCorner.Parent = ItemSearchBox

-- Fungsi untuk mengambil 1 objek item spesifik
local function bringSpecificItem(targetObj)
    local myHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not myHRP or not targetObj or not targetObj.Parent then return end

    if targetObj:IsA("Tool") then
        local handle = targetObj:FindFirstChild("Handle")
        if handle and handle:IsA("BasePart") then
            handle.CFrame = myHRP.CFrame
            if firetouchinterest then
                firetouchinterest(myHRP, handle, 0)
                firetouchinterest(myHRP, handle, 1)
            end
        end
    elseif targetObj:IsA("ProximityPrompt") then
        local parentPart = targetObj.Parent:IsA("BasePart") and targetObj.Parent or targetObj.Parent:FindFirstChildWhichIsA("BasePart")
        if parentPart and fireproximityprompt then
            local oldCFrame = myHRP.CFrame
            myHRP.CFrame = parentPart.CFrame * CFrame.new(0, 2, 0)
            task.wait(0.1)
            fireproximityprompt(targetObj)
            task.wait(0.1)
            myHRP.CFrame = oldCFrame
        end
    end
end

-- Folder penampung tombol daftar item yang terdeteksi
local ItemListHolder = Instance.new("Frame")
ItemListHolder.Parent = ItemPage
ItemListHolder.BackgroundTransparency = 1
ItemListHolder.Size = UDim2.new(0.98, 0, 0, 0)
ItemListHolder.AutomaticSize = Enum.AutomaticSize.Y
ItemListHolder.LayoutOrder = 10

local ItemListLayout = Instance.new("UIListLayout")
ItemListLayout.Parent = ItemListHolder
ItemListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
ItemListLayout.Padding = UDim.new(0, 6)

-- Fungsi memindai item yang tersedia di map & membuat tombol pilihannya
local function refreshItemList()
    for _, child in ipairs(ItemListHolder:GetChildren()) do
        if child:IsA("TextButton") then
            child:Destroy()
        end
    end

    local filterText = ItemSearchBox.Text:lower()
    local foundItems = {}

    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Tool") and not Players:GetPlayerFromCharacter(obj.Parent) then
            local displayName = obj.Name
            if filterText == "" or displayName:lower():find(filterText) then
                table.insert(foundItems, {name = displayName .. " [Tool]", instance = obj})
            end
        elseif obj:IsA("ProximityPrompt") then
            local rawName = (obj.ObjectText ~= "" and obj.ObjectText) or obj.Parent.Name
            if filterText == "" or rawName:lower():find(filterText) then
                table.insert(foundItems, {name = rawName .. " [Prompt]", instance = obj})
            end
        end
    end

    if #foundItems == 0 then
        local emptyBtn = Instance.new("TextButton")
        emptyBtn.Parent = ItemListHolder
        emptyBtn.BackgroundColor3 = Color3.fromRGB(30, 33, 42)
        emptyBtn.Size = UDim2.new(1, 0, 0, 34)
        emptyBtn.Font = Enum.Font.Gotham
        emptyBtn.Text = "Tidak ada item ditemukan (Klik Refresh)"
        emptyBtn.TextColor3 = Color3.fromRGB(150, 160, 180)
        emptyBtn.TextSize = 12
        Instance.new("UICorner", emptyBtn).CornerRadius = UDim.new(0, 6)
        return
    end

    for _, itemData in ipairs(foundItems) do
        local itemBtn = Instance.new("TextButton")
        itemBtn.Parent = ItemListHolder
        itemBtn.BackgroundColor3 = Color3.fromRGB(36, 42, 56)
        itemBtn.Size = UDim2.new(1, 0, 0, 34)
        itemBtn.Font = Enum.Font.GothamSemibold
        itemBtn.Text = "Bring: " .. itemData.name
        itemBtn.TextColor3 = Color3.fromRGB(235, 245, 255)
        itemBtn.TextSize = 12

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 6)
        corner.Parent = itemBtn

        itemBtn.MouseButton1Click:Connect(function()
            bringSpecificItem(itemData.instance)
            itemBtn.Text = "Diambil: " .. itemData.name
            itemBtn.BackgroundColor3 = Color3.fromRGB(45, 160, 90)
            task.delay(0.8, refreshItemList)
        end)
    end
end

addButton(ItemPage, "Scan / Refresh Daftar Item di Map", Color3.fromRGB(120, 70, 210), refreshItemList)
ItemSearchBox:GetPropertyChangedSignal("Text"):Connect(refreshItemList)

-- Buka/Tutup Menu Utama
IconButton.MouseButton1Click:Connect(function()
    MenuFrame.Visible = not MenuFrame.Visible
    if MenuFrame.Visible then
        refreshItemList()
    end
end)
