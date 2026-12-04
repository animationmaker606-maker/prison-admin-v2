local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

-- Membuat ScreenGui utama
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CustomMenuUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = game:GetService("CoreGui") -- Ubah ke LocalPlayer:WaitForChild("PlayerGui") jika untuk Roblox Studio

-- 1. Membuat Tombol Ikon (Floating Button)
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

-- 2. Membuat Frame Menu Utama
local MenuFrame = Instance.new("Frame")
MenuFrame.Name = "MainMenu"
MenuFrame.Parent = ScreenGui
MenuFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
MenuFrame.Position = UDim2.new(0.3, 0, 0.25, 0)
MenuFrame.Size = UDim2.new(0, 280, 0, 200)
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

-- 3. Tombol Fitur Tembus Dinding (Noclip)
local NoclipButton = Instance.new("TextButton")
NoclipButton.Parent = MenuFrame
NoclipButton.BackgroundColor3 = Color3.fromRGB(180, 50, 50) -- Merah saat mati
NoclipButton.Position = UDim2.new(0.1, 0, 0.3, 0)
NoclipButton.Size = UDim2.new(0.8, 0, 0, 40)
NoclipButton.Font = Enum.Font.GothamSemibold
NoclipButton.Text = "Tembus Dinding: OFF"
NoclipButton.TextColor3 = Color3.fromRGB(255, 255, 255)
NoclipButton.TextSize = 14

local BtnCorner = Instance.new("UICorner")
BtnCorner.CornerRadius = UDim.new(0, 8)
BtnCorner.Parent = NoclipButton

-- Logika Tembus Dinding (Noclip)
local noclipEnabled = false
local noclipConnection = nil

local function setNoclip(state)
    noclipEnabled = state
    if noclipEnabled then
        NoclipButton.Text = "Tembus Dinding: ON"
        NoclipButton.BackgroundColor3 = Color3.fromRGB(50, 180, 80) -- Hijau saat aktif
        
        -- Jalankan loop setiap frame untuk mematikan kolisi karakter
        noclipConnection = RunService.Stepped:Connect(function()
            local character = LocalPlayer.Character
            if character then
                for _, part in ipairs(character:GetDescendants()) do
                    if part:IsA("BasePart") and part.CanCollide then
                        part.CanCollide = false
                    end
                end
            end
        end)
    else
        NoclipButton.Text = "Tembus Dinding: OFF"
        NoclipButton.BackgroundColor3 = Color3.fromRGB(180, 50, 50) -- Merah saat mati
        
        -- Hentikan loop dan kembalikan kolisi normal
        if noclipConnection then
            noclipConnection:Disconnect()
            noclipConnection = nil
        end
        
        local character = LocalPlayer.Character
        if character then
            for _, part in ipairs(character:GetDescendants()) do
                if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                    part.CanCollide = true
                end
            end
        end
    end
end

-- Hubungkan klik tombol dengan fungsi toggle
NoclipButton.MouseButton1Click:Connect(function()
    setNoclip(not noclipEnabled)
end)

-- Fungsi Buka/Tutup Menu saat Ikon Dipencet
IconButton.MouseButton1Click:Connect(function()
    MenuFrame.Visible = not MenuFrame.Visible
end)

