
--[[
    INDIEXX 2.0
    PURPLE CYBER
    PRISON LIFE CLIENT TOOLKIT
    Single-file LocalScript
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local Settings = {
    Fly = false,
    Speed = false,
    InfiniteJump = false,
    PowerJump = false,
    WalkSpeed = 32,
    JumpPower = 85,
    FlySpeed = 45
}

local old = PlayerGui:FindFirstChild("INDIEXX")
if old then old:Destroy() end

local GUI = Instance.new("ScreenGui")
GUI.Name = "INDIEXX"
GUI.ResetOnSpawn = false
GUI.Parent = PlayerGui

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromScale(0.55, 0.58)
Main.Position = UDim2.fromScale(0.225, 0.21)
Main.BackgroundColor3 = Color3.fromRGB(12, 10, 22)
Main.BorderSizePixel = 0
Main.Parent = GUI

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 12)
Corner.Parent = Main

local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(145, 65, 255)
Stroke.Thickness = 2
Stroke.Parent = Main

local Header = Instance.new("TextLabel")
Header.Size = UDim2.new(1, 0, 0, 48)
Header.BackgroundColor3 = Color3.fromRGB(35, 15, 65)
Header.Text = "INDIEXX 2.0  //  PRISON LIFE"
Header.TextColor3 = Color3.fromRGB(205, 160, 255)
Header.Font = Enum.Font.GothamBold
Header.TextSize = 17
Header.Parent = Main

local function makeButton(text, y, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(0.85, 0, 0, 39)
    button.Position = UDim2.new(0.075, 0, 0, y)
    button.BackgroundColor3 = Color3.fromRGB(48, 24, 78)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 14
    button.Text = text
    button.Parent = Main

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 7)
    corner.Parent = button

    button.Activated:Connect(callback)
    return button
end

local function character()
    return Player.Character
end

local function humanoid()
    local c = character()
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function refresh()
    local h = humanoid()
    if not h then return end

    h.WalkSpeed = Settings.Speed and Settings.WalkSpeed or 16
    h.UseJumpPower = true
    h.JumpPower = Settings.PowerJump and Settings.JumpPower or 50
end

makeButton("FLY : OFF", 65, function()
    Settings.Fly = not Settings.Fly
end).Name = "FlyButton"

makeButton("SPEED : OFF", 112, function()
    Settings.Speed = not Settings.Speed
    refresh()
end).Name = "SpeedButton"

makeButton("INFINITE JUMP : OFF", 159, function()
    Settings.InfiniteJump = not Settings.InfiniteJump
end).Name = "JumpButton"

makeButton("POWER JUMP : OFF", 206, function()
    Settings.PowerJump = not Settings.PowerJump
    refresh()
end).Name = "PowerButton"

makeButton("PLAYER DIAGNOSTICS", 253, function()
    local h = humanoid()
    print("[INDIEXX] Player:", Player.Name)
    print("[INDIEXX] Health:", h and h.Health)
    print("[INDIEXX] WalkSpeed:", h and h.WalkSpeed)
    print("[INDIEXX] Character:", character())
end)

makeButton("SCAN LOCAL OBJECTS", 300, function()
    local count = 0
    for _, obj in ipairs(game:GetDescendants()) do
        if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
            count += 1
            print("[INDIEXX SCAN]", obj:GetFullName(), obj.ClassName)
        end
    end
    print("[INDIEXX] Remote objects found:", count)
end)

local Toggle = Instance.new("TextButton")
Toggle.Size = UDim2.fromOffset(48, 48)
Toggle.Position = UDim2.new(0, 15, 0.5, 0)
Toggle.BackgroundColor3 = Color3.fromRGB(85, 30, 150)
Toggle.Text = "IX"
Toggle.TextColor3 = Color3.new(1, 1, 1)
Toggle.Font = Enum.Font.GothamBlack
Toggle.TextSize = 19
Toggle.Parent = GUI

local tc = Instance.new("UICorner")
tc.CornerRadius = UDim.new(1, 0)
tc.Parent = Toggle

Toggle.Activated:Connect(function()
    Main.Visible = not Main.Visible
end)

local dragging = false
local dragStart, startPos

Header.InputBegan:Connect(function(input)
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

UIS.JumpRequest:Connect(function()
    if Settings.InfiniteJump then
        local h = humanoid()
        if h then
            h:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end)

local flyConnection

local function stopFly()
    if flyConnection then
        flyConnection:Disconnect()
        flyConnection = nil
    end
end

local function startFly()
    stopFly()

    flyConnection = RunService.Heartbeat:Connect(function()
        local c = character()
        local root = c and c:FindFirstChild("HumanoidRootPart")
        local h = humanoid()

        if not root or not h then return end

        local camera = workspace.CurrentCamera
        local direction = Vector3.zero

        if UIS:IsKeyDown(Enum.KeyCode.W) then
            direction += camera.CFrame.LookVector
        end
        if UIS:IsKeyDown(Enum.KeyCode.S) then
            direction -= camera.CFrame.LookVector
        end
        if UIS:IsKeyDown(Enum.KeyCode.A) then
            direction -= camera.CFrame.RightVector
        end
        if UIS:IsKeyDown(Enum.KeyCode.D) then
            direction += camera.CFrame.RightVector
        end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then
            direction += Vector3.yAxis
        end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
            direction -= Vector3.yAxis
        end

        root.AssemblyLinearVelocity =
            direction.Magnitude > 0
            and direction.Unit * Settings.FlySpeed
            or Vector3.zero

        h:ChangeState(Enum.HumanoidStateType.Physics)
    end)
end

RunService.Heartbeat:Connect(function()
    if Settings.Fly and not flyConnection then
        startFly()
    elseif not Settings.Fly and flyConnection then
        stopFly()
        local h = humanoid()
        if h then
            h:ChangeState(Enum.HumanoidStateType.GettingUp)
        end
    end
end)

Player.CharacterAdded:Connect(function()
    task.wait(1)
    refresh()
    if Settings.Fly then
        startFly()
    end
end)

print("[INDIEXX] CLIENT TOOLKIT INITIALIZED")
