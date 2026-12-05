local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Camera = workspace.CurrentCamera

-- Hapus UI PL2 lama jika dijalankan ulang
if PlayerGui:FindFirstChild("PL2_UI") then
    PlayerGui:FindFirstChild("PL2_UI"):Destroy()
end

-- ==========================================
-- 1. KONFIGURASI TWEEN & WARNA TEMA PL2
-- ==========================================
local Theme = {
    BgDark = Color3.fromRGB(16, 18, 24),
    BgCard = Color3.fromRGB(24, 27, 36),
    BgSidebar = Color3.fromRGB(20, 22, 30),
    Accent = Color3.fromRGB(75, 130, 255),
    AccentHover = Color3.fromRGB(100, 150, 255),
    Success = Color3.fromRGB(45, 180, 100),
    Danger = Color3.fromRGB(200, 65, 75),
    TextMain = Color3.fromRGB(240, 244, 255),
    TextMuted = Color3.fromRGB(150, 160, 185),
    Stroke = Color3.fromRGB(45, 52, 68)
}

local function tweenObj(instance, duration, props, style, dir)
    local info = TweenInfo.new(duration, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out)
    local t = TweenService:Create(instance, info, props)
    t:Play()
    return t
end

-- ==========================================
-- 2. INISIALISASI SCREEN GUI & SISTEM NOTIFIKASI
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PL2_UI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui

-- Container Notifikasi Toast di Pojok Kanan Bawah
local ToastHolder = Instance.new("Frame", ScreenGui)
ToastHolder.BackgroundTransparency = 1
ToastHolder.Position = UDim2.new(1, -270, 1, -220)
ToastHolder.Size = UDim2.new(0, 250, 0, 200)

local ToastLayout = Instance.new("UIListLayout", ToastHolder)
ToastLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
ToastLayout.Padding = UDim.new(0, 8)

local function showNotification(titleText, descText, accentColor)
    local toast = Instance.new("Frame", ToastHolder)
    toast.BackgroundColor3 = Theme.BgCard
    toast.Size = UDim2.new(1, 0, 0, 0)
    toast.ClipsDescendants = true
    Instance.new("UICorner", toast).CornerRadius = UDim.new(0, 8)
    local stroke = Instance.new("UIStroke", toast)
    stroke.Color = accentColor or Theme.Accent
    stroke.Thickness = 1.5

    local bar = Instance.new("Frame", toast)
    bar.BackgroundColor3 = accentColor or Theme.Accent
    bar.Size = UDim2.new(0, 4, 1, 0)

    local tLbl = Instance.new("TextLabel", toast)
    tLbl.BackgroundTransparency = 1
    tLbl.Position = UDim2.new(0, 12, 0, 6)
    tLbl.Size = UDim2.new(1, -18, 0, 16)
    tLbl.Font = Enum.Font.GothamBold
    tLbl.Text = titleText
    tLbl.TextColor3 = Theme.TextMain
    tLbl.TextSize = 12
    tLbl.TextXAlignment = Enum.TextXAlignment.Left

    local dLbl = Instance.new("TextLabel", toast)
    dLbl.BackgroundTransparency = 1
    dLbl.Position = UDim2.new(0, 12, 0, 24)
    dLbl.Size = UDim2.new(1, -18, 0, 22)
    dLbl.Font = Enum.Font.Gotham
    dLbl.Text = descText
    dLbl.TextColor3 = Theme.TextMuted
    dLbl.TextSize = 11
    dLbl.TextXAlignment = Enum.TextXAlignment.Left

    tweenObj(toast, 0.35, {Size = UDim2.new(1, 0, 0, 52)}, Enum.EasingStyle.Back)
    task.delay(2.8, function()
        if toast and toast.Parent then
            local closeTween = tweenObj(toast, 0.25, {Size = UDim2.new(1, 0, 0, 0)})
            closeTween.Completed:Wait()
            toast:Destroy()
        end
    end)
end

-- ==========================================
-- 3. TOMBOL IKON MENGAMBANG PL2 (BERANIMASI)
-- ==========================================
local ToggleBtn = Instance.new("TextButton", ScreenGui)
ToggleBtn.Name = "PL2_Toggle"
ToggleBtn.BackgroundColor3 = Theme.BgDark
ToggleBtn.Position = UDim2.new(0.04, 0, 0.2, 0)
ToggleBtn.Size = UDim2.new(0, 54, 0, 54)
ToggleBtn.Font = Enum.Font.GothamBlack
ToggleBtn.Text = "PL2"
ToggleBtn.TextColor3 = Theme.TextMain
ToggleBtn.TextSize = 16
ToggleBtn.Draggable = true
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(1, 0)

local ToggleStroke = Instance.new("UIStroke", ToggleBtn)
ToggleStroke.Color = Theme.Accent
ToggleStroke.Thickness = 2

local ToggleScale = Instance.new("UIScale", ToggleBtn)
ToggleBtn.MouseEnter:Connect(function()
    tweenObj(ToggleScale, 0.2, {Scale = 1.1})
    tweenObj(ToggleStroke, 0.2, {Color = Theme.AccentHover})
end)
ToggleBtn.MouseLeave:Connect(function()
    tweenObj(ToggleScale, 0.2, {Scale = 1.0})
    tweenObj(ToggleStroke, 0.2, {Color = Theme.Accent})
end)

-- ==========================================
-- 4. JENDELA MENU UTAMA PL2 (16:9 + ANIMASI POP-UP)
-- ==========================================
local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Name = "PL2_Main"
MainFrame.BackgroundColor3 = Theme.BgDark
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
MainFrame.Size = UDim2.new(0, 560, 0, 315)
MainFrame.Visible = false
MainFrame.Active = true
MainFrame.Draggable = true

local AspectRatio = Instance.new("UIAspectRatioConstraint", MainFrame)
AspectRatio.AspectRatio = 16 / 9
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 14)

local MainStroke = Instance.new("UIStroke", MainFrame)
MainStroke.Color = Theme.Stroke
MainStroke.Thickness = 1.5

local MainScale = Instance.new("UIScale", MainFrame)
MainScale.Scale = 0.85

-- Top Bar
local TopBar = Instance.new("Frame", MainFrame)
TopBar.BackgroundColor3 = Theme.BgSidebar
TopBar.Size = UDim2.new(1, 0, 0, 42)
Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 14)

local BrandBadge = Instance.new("Frame", TopBar)
BrandBadge.BackgroundColor3 = Theme.Accent
BrandBadge.Position = UDim2.new(0, 14, 0.5, -11)
BrandBadge.Size = UDim2.new(0, 34, 0, 22)
Instance.new("UICorner", BrandBadge).CornerRadius = UDim.new(0, 6)

local BrandText = Instance.new("TextLabel", BrandBadge)
BrandText.BackgroundTransparency = 1
BrandText.Size = UDim2.new(1, 0, 1, 0)
BrandText.Font = Enum.Font.GothamBlack
BrandText.Text = "PL2"
BrandText.TextColor3 = Color3.new(1, 1, 1)
BrandText.TextSize = 12

local TitleLabel = Instance.new("TextLabel", TopBar)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Position = UDim2.new(0, 56, 0, 0)
TitleLabel.Size = UDim2.new(0.6, 0, 1, 0)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.Text = "DEVELOPER & UTILITY HUB"
TitleLabel.TextColor3 = Theme.TextMain
TitleLabel.TextSize = 13
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left

local CloseBtn = Instance.new("TextButton", TopBar)
CloseBtn.BackgroundColor3 = Theme.Danger
CloseBtn.Position = UDim2.new(1, -34, 0.5, -12)
CloseBtn.Size = UDim2.new(0, 24, 0, 24)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.new(1, 1, 1)
CloseBtn.TextSize = 12
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)

-- Fungsi Buka / Tutup Menu dengan Animasi Scale
local isMenuOpen = false
local function setMenuVisible(state)
    isMenuOpen = state
    if state then
        MainFrame.Visible = true
        MainScale.Scale = 0.85
        tweenObj(MainScale, 0.3, {Scale = 1.0}, Enum.EasingStyle.Back)
    else
        local t = tweenObj(MainScale, 0.2, {Scale = 0.85}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        t.Completed:Connect(function()
            if not isMenuOpen then MainFrame.Visible = false end
        end)
    end
end

ToggleBtn.MouseButton1Click:Connect(function()
    setMenuVisible(not isMenuOpen)
end)
CloseBtn.MouseButton1Click:Connect(function()
    setMenuVisible(false)
end)

-- ==========================================
-- 5. SIDEBAR NAVIGASI & HALAMAN BERANIMASI
-- ==========================================
local SideBar = Instance.new("Frame", MainFrame)
SideBar.BackgroundColor3 = Theme.BgSidebar
SideBar.Position = UDim2.new(0, 12, 0, 50)
SideBar.Size = UDim2.new(0, 130, 1, -62)
Instance.new("UICorner", SideBar).CornerRadius = UDim.new(0, 10)

local SideList = Instance.new("UIListLayout", SideBar)
SideList.HorizontalAlignment = Enum.HorizontalAlignment.Center
SideList.Padding = UDim.new(0, 6)
Instance.new("UIPadding", SideBar).PaddingTop = UDim.new(0, 8)

local PagesFolder = Instance.new("Folder", MainFrame)
local tabs, pages = {}, {}

local function createTab(name)
    local btn = Instance.new("TextButton", SideBar)
    btn.BackgroundColor3 = Theme.BgCard
    btn.Size = UDim2.new(0.88, 0, 0, 34)
    btn.Font = Enum.Font.GothamSemibold
    btn.Text = name
    btn.TextColor3 = Theme.TextMuted
    btn.TextSize = 12
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

    local page = Instance.new("ScrollingFrame", PagesFolder)
    page.Name = name .. "_Page"
    page.BackgroundTransparency = 1
    page.Position = UDim2.new(0, 150, 0, 50)
    page.Size = UDim2.new(1, -162, 1, -62)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = Theme.Accent
    page.Visible = false

    local layout = Instance.new("UIListLayout", page)
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 8)

    tabs[name] = btn
    pages[name] = page

    btn.MouseButton1Click:Connect(function()
        for tName, pObj in pairs(pages) do
            pObj.Visible = (tName == name)
            if tName == name then
                pObj.Position = UDim2.new(0, 165, 0, 50)
                tweenObj(pObj, 0.25, {Position = UDim2.new(0, 150, 0, 50)})
            end
        end
        for tName, bObj in pairs(tabs) do
            if tName == name then
                tweenObj(bObj, 0.2, {BackgroundColor3 = Theme.Accent, TextColor3 = Color3.new(1, 1, 1)})
            else
                tweenObj(bObj, 0.2, {BackgroundColor3 = Theme.BgCard, TextColor3 = Theme.TextMuted})
            end
        end
    end)
    return page
end

local CharPage = createTab("Karakter")
local CamPage = createTab("Kamera & Visual")
local WorldPage = createTab("Lingkungan")
local InfoPage = createTab("Info Sistem")

-- Aktifkan Tab Awal
pages["Karakter"].Visible = true
tabs["Karakter"].BackgroundColor3 = Theme.Accent
tabs["Karakter"].TextColor3 = Color3.new(1, 1, 1)

-- ==========================================
-- 6. KOMPONEN UI INTERAKTIF (TOGGLE, STEPPER, BUTTON)
-- ==========================================
local function addAnimatedToggle(parent, titleText, subtitleText, callback)
    local card = Instance.new("Frame", parent)
    card.BackgroundColor3 = Theme.BgCard
    card.Size = UDim2.new(0.97, 0, 0, 44)
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
    local stroke = Instance.new("UIStroke", card)
    stroke.Color = Theme.Stroke

    local title = Instance.new("TextLabel", card)
    title.BackgroundTransparency = 1
    title.Position = UDim2.new(0, 12, 0, 5)
    title.Size = UDim2.new(0.7, 0, 0, 18)
    title.Font = Enum.Font.GothamSemibold
    title.Text = titleText
    title.TextColor3 = Theme.TextMain
    title.TextSize = 12
    title.TextXAlignment = Enum.TextXAlignment.Left

    local sub = Instance.new("TextLabel", card)
    sub.BackgroundTransparency = 1
    sub.Position = UDim2.new(0, 12, 0, 22)
    sub.Size = UDim2.new(0.7, 0, 0, 16)
    sub.Font = Enum.Font.Gotham
    sub.Text = subtitleText
    sub.TextColor3 = Theme.TextMuted
    sub.TextSize = 10
    sub.TextXAlignment = Enum.TextXAlignment.Left

    -- Switch Pill Track
    local track = Instance.new("TextButton", card)
    track.BackgroundColor3 = Color3.fromRGB(45, 50, 65)
    track.Position = UDim2.new(1, -56, 0.5, -11)
    track.Size = UDim2.new(0, 44, 0, 22)
    track.Text = ""
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame", track)
    knob.BackgroundColor3 = Color3.new(1, 1, 1)
    knob.Position = UDim2.new(0, 3, 0.5, -8)
    knob.Size = UDim2.new(0, 16, 0, 16)
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local state = false
    track.MouseButton1Click:Connect(function()
        state = not state
        if state then
            tweenObj(track, 0.2, {BackgroundColor3 = Theme.Success})
            tweenObj(knob, 0.2, {Position = UDim2.new(1, -19, 0.5, -8)})
        else
            tweenObj(track, 0.2, {BackgroundColor3 = Color3.fromRGB(45, 50, 65)})
            tweenObj(knob, 0.2, {Position = UDim2.new(0, 3, 0.5, -8)})
        end
        callback(state)
    end)
end

local function addAnimatedStepper(parent, labelText, defaultVal, step, minVal, maxVal, onChange)
    local card = Instance.new("Frame", parent)
    card.BackgroundColor3 = Theme.BgCard
    card.Size = UDim2.new(0.97, 0, 0, 40)
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
    Instance.new("UIStroke", card).Color = Theme.Stroke

    local currentVal = defaultVal
    local lbl = Instance.new("TextLabel", card)
    lbl.BackgroundTransparency = 1
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.Size = UDim2.new(0.58, 0, 1, 0)
    lbl.Font = Enum.Font.GothamSemibold
    lbl.Text = labelText .. ": " .. tostring(currentVal)
    lbl.TextColor3 = Theme.TextMain
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left

    local function makeStepBtn(txt, posOffset, bgCol)
        local b = Instance.new("TextButton", card)
        b.BackgroundColor3 = bgCol
        b.Position = UDim2.new(1, posOffset, 0.5, -12)
        b.Size = UDim2.new(0, 28, 0, 24)
        b.Font = Enum.Font.GothamBold
        b.Text = txt
        b.TextColor3 = Color3.new(1, 1, 1)
        b.TextSize = 14
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
        return b
    end

    local minus = makeStepBtn("-", -70, Color3.fromRGB(45, 52, 68))
    local plus = makeStepBtn("+", -36, Theme.Accent)

    minus.MouseButton1Click:Connect(function()
        currentVal = math.max(minVal, currentVal - step)
        lbl.Text = labelText .. ": " .. tostring(currentVal)
        onChange(currentVal)
    end)

    plus.MouseButton1Click:Connect(function()
        currentVal = math.min(maxVal, currentVal + step)
        lbl.Text = labelText .. ": " .. tostring(currentVal)
        onChange(currentVal)
    end)
end

local function addAnimatedButton(parent, text, color, callback)
    local btn = Instance.new("TextButton", parent)
    btn.BackgroundColor3 = color or Theme.Accent
    btn.Size = UDim2.new(0.97, 0, 0, 36)
    btn.Font = Enum.Font.GothamSemibold
    btn.Text = text
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.TextSize = 12
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

    local scale = Instance.new("UIScale", btn)
    btn.MouseButton1Down:Connect(function() tweenObj(scale, 0.1, {Scale = 0.96}) end)
    btn.MouseButton1Up:Connect(function() tweenObj(scale, 0.1, {Scale = 1.0}) end)
    btn.MouseButton1Click:Connect(callback)
end

-- ==========================================
-- 7. ISI FITUR SETIAP TAB (STUDIO TESTING & UTILITY)
-- ==========================================
-- TAB 1: KARAKTER
local customSpeed = 16
local customJump = 50

addAnimatedStepper(CharPage, "WalkSpeed Karakter", 16, 4, 8, 120, function(val)
    customSpeed = val
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = val end
end)

addAnimatedStepper(CharPage, "JumpPower Karakter", 50, 10, 20, 200, function(val)
    customJump = val
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.UseJumpPower = true
        hum.JumpPower = val
    end
end)

addAnimatedToggle(CharPage, "Mode Sprint Otomatis", "Meningkatkan kecepatan lari ke 32 stud/s", function(on)
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = on and 32 or customSpeed end
    showNotification("PL2 Karakter", on and "Mode Sprint Aktif" or "Kecepatan Normal", on and Theme.Success or Theme.Accent)
end)

addAnimatedButton(CharPage, "Reset Karakter ke Titik Spawn", Theme.Danger, function()
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.Health = 0
        showNotification("PL2 Karakter", "Mereset karakter...", Theme.Danger)
    end
end)

-- TAB 2: KAMERA & VISUAL
addAnimatedStepper(CamPage, "Field of View (FOV)", 70, 5, 40, 120, function(val)
    tweenObj(Camera, 0.25, {FieldOfView = val})
end)

addAnimatedToggle(CamPage, "Efek Sinematik (Blur Ringan)", "Menambahkan DepthOfField di kamera", function(on)
    local dof = Lighting:FindFirstChild("PL2_DOF")
    if on then
        if not dof then
            dof = Instance.new("DepthOfFieldEffect", Lighting)
            dof.Name = "PL2_DOF"
            dof.FarIntensity = 0.25
        end
        dof.Enabled = true
    elseif dof then
        dof.Enabled = false
    end
    showNotification("PL2 Visual", on and "Efek Sinematik Aktif" or "Efek Dimatikan")
end)

addAnimatedToggle(CamPage, "Sembunyikan HUD Bawaan", "Menyembunyikan daftar pemain & backpack", function(on)
    game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, not on)
    game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, not on)
end)

-- TAB 3: LINGKUNGAN (LIGHTING & GRAVITASI)
addAnimatedStepper(WorldPage, "Waktu Siang/Malam (Jam)", 14, 2, 0, 24, function(val)
    Lighting.ClockTime = val
end)

addAnimatedToggle(WorldPage, "Pencahayaan Terang (Fullbright)", "Menghilangkan bayangan gelap saat testing", function(on)
    if on then
        Lighting.Brightness = 2
        Lighting.Ambient = Color3.fromRGB(200, 200, 200)
        Lighting.GlobalShadows = false
    else
        Lighting.Brightness = 1
        Lighting.Ambient = Color3.fromRGB(70, 70, 70)
        Lighting.GlobalShadows = true
    end
    showNotification("PL2 Lingkungan", on and "Fullbright Aktif" or "Pencahayaan Default")
end)

addAnimatedStepper(WorldPage, "Gravitasi Dunia", 196, 20, 20, 400, function(val)
    workspace.Gravity = val
end)

-- TAB 4: INFO SISTEM & PERFORMA
local FpsLabel = Instance.new("TextLabel", InfoPage)
FpsLabel.BackgroundColor3 = Theme.BgCard
FpsLabel.Size = UDim2.new(0.97, 0, 0, 38)
FpsLabel.Font = Enum.Font.GothamBold
FpsLabel.Text = "FPS Klien: Menghitung..."
FpsLabel.TextColor3 = Theme.Success
FpsLabel.TextSize = 12
Instance.new("UICorner", FpsLabel).CornerRadius = UDim.new(0, 8)

RunService.RenderStepped:Connect(function(dt)
    if MainFrame.Visible and pages["Info Sistem"].Visible then
        FpsLabel.Text = string.format("FPS Klien: %d FPS  |  Pemain Aktif: %d", math.floor(1 / dt), #Players:GetPlayers())
    end
end)

addAnimatedButton(InfoPage, "Tes Notifikasi PL2", Theme.Accent, function()
    showNotification("PL2 UI Ready", "Seluruh modul antarmuka berjalan lancar!", Theme.Success)
end)

-- Munculkan notifikasi sambutan saat skrip dimuat
showNotification("PL2 Hub Dimuat", "Klik tombol PL2 di layar untuk membuka menu.", Theme.Accent)
