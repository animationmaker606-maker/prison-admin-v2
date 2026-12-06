
--[[
    VIERRA 7890
    Mobile Security Testing Toolkit
    Target: Authorized Roblox Experiences
    Single-file LocalScript
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local Config = {
    Speed = 16,
    FlySpeed = 50,
    Flying = false,
    InfiniteJump = false,
    PowerJump = 60
}

local Character, Humanoid, Root

local function SetupCharacter(char)
    Character = char
    Humanoid = char:WaitForChild("Humanoid")
    Root = char:WaitForChild("HumanoidRootPart")
end

if Player.Character then
    SetupCharacter(Player.Character)
end

Player.CharacterAdded:Connect(SetupCharacter)

-- GUI
local GUI = Instance.new("ScreenGui")
GUI.Name = "VIERRA7890"
GUI.ResetOnSpawn = false
GUI.Parent = Player:WaitForChild("PlayerGui")

local Main = Instance.new("Frame")
Main.Size = UDim2.fromScale(0.72, 0.43)
Main.Position = UDim2.fromScale(0.14, 0.28)
Main.BackgroundColor3 = Color3.fromRGB(12, 15, 25)
Main.BorderSizePixel = 0
Main.Parent = GUI

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 12)
Corner.Parent = Main

local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(130, 65, 255)
Stroke.Thickness = 2
Stroke.Parent = Main

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0.16, 0)
Title.BackgroundTransparency = 1
Title.Text = "VIERRA 7890  |  MOBILE CONTROL"
Title.TextColor3 = Color3.fromRGB(180, 130, 255)
Title.TextScaled = true
Title.Font = Enum.Font.GothamBold
Title.Parent = Main

local Console = Instance.new("TextLabel")
Console.Size = UDim2.new(0.94, 0, 0.19, 0)
Console.Position = UDim2.fromScale(0.03, 0.78)
Console.BackgroundColor3 = Color3.fromRGB(5, 8, 13)
Console.TextColor3 = Color3.fromRGB(0, 255, 140)
Console.TextScaled = true
Console.TextWrapped = true
Console.Font = Enum.Font.Code
Console.Text = "[VIERRA] SYSTEM READY"
Console.Parent = Main

local function Log(message)
    Console.Text = "[VIERRA] " .. message
    print("[VIERRA7890] " .. message)
end

local function CreateButton(text, x, y, callback)
    local Button = Instance.new("TextButton")
    Button.Size = UDim2.fromScale(0.44, 0.14)
    Button.Position = UDim2.fromScale(x, y)
    Button.BackgroundColor3 = Color3.fromRGB(35, 25, 65)
    Button.TextColor3 = Color3.new(1, 1, 1)
    Button.TextScaled = true
    Button.Font = Enum.Font.GothamBold
    Button.Text = text
    Button.Parent = Main

    local C = Instance.new("UICorner")
    C.CornerRadius = UDim.new(0, 7)
    C.Parent = Button

    Button.Activated:Connect(callback)
    return Button
end

-- SPEED CONTROL (authorized testing only)
CreateButton("SPEED +", 0.04, 0.20, function()
    Config.Speed = math.clamp(Config.Speed + 5, 1, 100000)
    Log("Speed setting: " .. Config.Speed)
end)

CreateButton("SPEED -", 0.52, 0.20, function()
    Config.Speed = math.max(1, Config.Speed - 5)
    Log("Speed setting: " .. Config.Speed)
end)

-- INFINITE JUMP (client-side test)
CreateButton("INFINITE JUMP", 0.04, 0.38, function()
    Config.InfiniteJump = not Config.InfiniteJump
    Log("Infinite Jump: " .. tostring(Config.InfiniteJump))
end)

UIS.JumpRequest:Connect(function()
    if Config.InfiniteJump and Humanoid then
        Humanoid:ChangeState(
            Enum.HumanoidStateType.Jumping
        )
    end
end)

-- FLY TEST STATUS
CreateButton("FLY TEST", 0.52, 0.38, function()
    Log("Fly requires an authorized server movement controller.")
end)

-- POWER JUMP TEST
CreateButton("POWER JUMP", 0.04, 0.56, function()
    if Humanoid then
        Humanoid.JumpPower = Config.PowerJump
        Humanoid.UseJumpPower = true
        Log("JumpPower test configured.")
    end
end)

-- CLIENT DIAGNOSTICS
CreateButton("SCAN CLIENT", 0.52, 0.56, function()
    Log("Client: " .. Player.Name)
    print("Character:", Character)
    print("Humanoid:", Humanoid)
    print("Root:", Root)
    print("Camera:", Camera)
end)

-- CHARACTER INITIALIZATION
local function UpdateSpeed()
    if Humanoid then
        Humanoid.WalkSpeed = Config.Speed
    end
end

RunService.Heartbeat:Connect(UpdateSpeed)

-- DRAG GUI
local dragging = false
local dragStart, startPos

Main.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = Main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

Log("VIERRA 7890 INITIALIZED")
