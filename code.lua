local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- Menghapus UI lama jika skrip dijalankan ulang
if game:GetService("CoreGui"):FindFirstChild("CustomMenuUI") then
    game:GetService("CoreGui"):FindFirstChild("CustomMenuUI"):Destroy()
end

-- Membuat ScreenGui utama
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CustomMenuUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = game:GetService("CoreGui") -- Ubah ke LocalPlayer:WaitForChild("PlayerGui") untuk Roblox Studio

-- 1. Tombol Ikon Mengambang
local IconButton = Instance.new("ImageButton")
IconButton.Name = "ToggleIcon"
IconButton.Parent = ScreenGui
IconButton.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
IconButton.Position = UDim2.new(0.05, 0, 0.2, 0)
IconButton.Size = UDim2.new(0, 50, 0, 50)
IconButton.Image = "rbxassetid://6031094678"
IconButton.Draggable = true

local IconCorner = Instance.new("UICorner")
IconCorner.CornerRadius = UDim.new(1, 0)
IconCorner.Parent = IconButton

-- 2. Frame Menu Utama
local MenuFrame = Instance.new("Frame")
MenuFrame.Name = "MainMenu"
MenuFrame.Parent = ScreenGui
MenuFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
MenuFrame.Position = UDim2.new(0.3, 0, 0.2, 0)
MenuFrame.Size = UDim2.new(0, 300, 0, 340)
MenuFrame.Visible = false
MenuFrame.Active = true
MenuFrame.Draggable = true

local MenuCorner = Instance.new("UICorner")
MenuCorner.CornerRadius = UDim.new(0, 10)
MenuCorner.Parent = MenuFrame

-- Judul Menu
local Title = Instance.new("TextLabel")
Title.Parent = MenuFrame
Title.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
Title.Size = UDim2.new(1, 0, 0, 35)
Title.Font = Enum.Font.GothamBold
Title.Text = "  Menu Utama"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 14
Title.TextXAlignment = Enum.TextXAlignment.Left

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 10)
TitleCorner.Parent = Title

-- Container Scrolling (Otomatis menyesuaikan tinggi konten)
local Container = Instance.new("ScrollingFrame")
Container.Parent = MenuFrame
Container.BackgroundTransparency = 1
Container.Position = UDim2.new(0, 0, 0, 42)
Container.Size = UDim2.new(1, 0, 1, -48)
Container.AutomaticCanvasSize = Enum.AutomaticSize.Y
Container.CanvasSize = UDim2.new(0, 0, 0, 0)
Container.ScrollBarThickness = 4

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.Parent = Container
UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Padding = UDim.new(0, 8)

-- Fungsi Pembantu Membuat Tombol Toggle
local function createToggleButton(text, callback)
    local btn = Instance.new("TextButton")
    btn.Parent = Container
    btn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
    btn.Size = UDim2.new(0.88, 0, 0, 36)
    btn.Font = Enum.Font.GothamSemibold
    btn.Text = text .. ": OFF"
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 13

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = btn

    local state = false
    btn.MouseButton1Click:Connect(function()
        state = not state
        if state then
            btn.Text = text .. ": ON"
            btn.BackgroundColor3 = Color3.fromRGB(50, 180, 80)
        else
            btn.Text = text .. ": OFF"
            btn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
        end
        callback(state)
    end)
    return btn
end

-- Fungsi Pembantu Membuat Tombol Aksi Sekali Klik
local function createActionButton(text, color, callback)
    local btn = Instance.new("TextButton")
    btn.Parent = Container
    btn.BackgroundColor3 = color or Color3.fromRGB(50, 120, 220)
    btn.Size = UDim2.new(0.88, 0, 0, 36)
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
-- FITUR 1: TEMBUS DINDING (NOCLIP)
-- ==========================================
local noclipConnection = nil
createToggleButton("Tembus Dinding", function(enabled)
    if enabled then
        noclipConnection = RunService.Stepped:Connect(function()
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
        if noclipConnection then noclipConnection:Disconnect() noclipConnection = nil end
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

-- ==========================================
-- FITUR 2: TERBANG (FLY)
-- ==========================================
local flyConnection, bodyGyro, bodyVelocity = nil, nil, nil
local flySpeed = 60

createToggleButton("Terbang (Fly)", function(enabled)
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local humanoid = char and char:FindFirstChildOfClass("Humanoid")

    if enabled and hrp and humanoid then
        humanoid.PlatformStand = true
        bodyGyro = Instance.new("BodyGyro")
        bodyGyro.P = 9e4
        bodyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
        bodyGyro.CFrame = hrp.CFrame
        bodyGyro.Parent = hrp

        bodyVelocity = Instance.new("BodyVelocity")
        bodyVelocity.Velocity = Vector3.new(0, 0, 0)
        bodyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
        bodyVelocity.Parent = hrp

        flyConnection = RunService.RenderStepped:Connect(function()
            if not char or not hrp or not humanoid then return end
            bodyGyro.CFrame = Camera.CFrame
            local moveDir = humanoid.MoveDirection
            if moveDir.Magnitude > 0 then
                local camLook = Camera.CFrame.LookVector
                local camRight = Camera.CFrame.RightVector
                local flatLook = Vector3.new(camLook.X, 0, camLook.Z).Unit
                local forwardAmount = moveDir:Dot(flatLook)
                local rightAmount = moveDir:Dot(camRight)
                local finalDir = (camLook * forwardAmount) + (camRight * rightAmount)
                bodyVelocity.Velocity = finalDir.Unit * flySpeed
            else
                bodyVelocity.Velocity = Vector3.new(0, 0, 0)
            end
        end)
    else
        if flyConnection then flyConnection:Disconnect() flyConnection = nil end
        if bodyGyro then bodyGyro:Destroy() bodyGyro = nil end
        if bodyVelocity then bodyVelocity:Destroy() bodyVelocity = nil end
        if humanoid then humanoid.PlatformStand = false end
    end
end)

-- ==========================================
-- FITUR 3: INFINITE JUMP & SPEED
-- ==========================================
local infJumpConnection = nil
createToggleButton("Infinite Jump", function(enabled)
    if enabled then
        infJumpConnection = UserInputService.JumpRequest:Connect(function()
            local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if humanoid then humanoid:ChangeState(Enum.HumanoidStateType.Jumping) end
        end)
    else
        if infJumpConnection then infJumpConnection:Disconnect() infJumpConnection = nil end
    end
end)

local speedConnection = nil
createToggleButton("Lari Cepat (Speed 50)", function(enabled)
    if enabled then
        speedConnection = RunService.Heartbeat:Connect(function()
            local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if humanoid and humanoid.WalkSpeed ~= 50 then humanoid.WalkSpeed = 50 end
        end)
    else
        if speedConnection then speedConnection:Disconnect() speedConnection = nil end
        local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if humanoid then humanoid.WalkSpeed = 16 end
    end
end)

-- ==========================================
-- FITUR 4: TELEPORT KE PLAYER LAIN
-- ==========================================
local PlayerInput = Instance.new("TextBox")
PlayerInput.Parent = Container
PlayerInput.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
PlayerInput.Size = UDim2.new(0.88, 0, 0, 36)
PlayerInput.Font = Enum.Font.Gotham
PlayerInput.PlaceholderText = "Ketik nama player (sebagian boleh)..."
PlayerInput.Text = ""
PlayerInput.TextColor3 = Color3.fromRGB(255, 255, 255)
PlayerInput.TextSize = 12

local InputCorner = Instance.new("UICorner")
InputCorner.CornerRadius = UDim.new(0, 8)
InputCorner.Parent = PlayerInput

createActionButton("Teleport ke Player", Color3.fromRGB(45, 130, 210), function()
    local targetName = PlayerInput.Text:lower()
    if targetName == "" then return end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and (plr.Name:lower():find(targetName) or plr.DisplayName:lower():find(targetName)) then
            local targetHRP = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
            local myHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if targetHRP and myHRP then
                -- Teleport sedikit di depan/atas target agar tidak nyangkut
                                    myHRP.CFrame = targetHRP.CFrame * CFrame.new(0, 2, 3)
                break
            end
        end
    end
end)

-- ==========================================
-- FITUR 5: TELEPORT MOBIL KE KITA
-- ==========================================
createActionButton("Teleport Mobil Terdekat ke Sini", Color3.fromRGB(210, 130, 40), function()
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
-- FITUR 6: BRING / AMBIL SEMUA ITEM & SENJATA
-- ==========================================
createActionButton("Bring / Ambil Semua Item & Senjata", Color3.fromRGB(140, 70, 200), function()
    local myChar = LocalPlayer.Character
    local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myHRP then return end

    for _, obj in ipairs(Workspace:GetDescendants()) do
        -- 1. Cek objek bertipe Tool (AK47, Shotgun, dll) yang tergeletak di map
        if obj:IsA("Tool") and not Players:GetPlayerFromCharacter(obj.Parent) then
            local handle = obj:FindFirstChild("Handle")
            if handle and handle:IsA("BasePart") then
                handle.CFrame = myHRP.CFrame
                if firetouchinterest then
                    firetouchinterest(myHRP, handle, 0)
                    firetouchinterest(myHRP, handle, 1)
                end
            end
        -- 2. Cek jika game memakai ProximityPrompt (tombol interaksi 'E') untuk ambil senjata
        elseif obj:IsA("ProximityPrompt") then
            local parentPart = obj.Parent:IsA("BasePart") and obj.Parent or obj.Parent:FindFirstChildWhichIsA("BasePart")
            if parentPart then
                local itemName = obj.ObjectText:lower() .. " " .. obj.ActionText:lower() .. " " .. obj.Parent.Name:lower()
                if itemName:find("ak") or itemName:find("shotgun") or itemName:find("gun") or itemName:find("weapon") or itemName:find("take") or itemName:find("grab") or itemName:find("ambil") then
                    if fireproximityprompt then
                        local oldCFrame = myHRP.CFrame
                        myHRP.CFrame = parentPart.CFrame * CFrame.new(0, 2, 0)
                        task.wait(0.1)
                        fireproximityprompt(obj)
                        task.wait(0.1)
                        myHRP.CFrame = oldCFrame
                    end
                end
            end
        end
    end
end)

-- Buka/Tutup Menu
IconButton.MouseButton1Click:Connect(function()
    MenuFrame.Visible = not MenuFrame.Visible
end)
