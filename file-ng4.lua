--[[
    Prison Life — Admin Panel v3
    loadstring(game:HttpGet("https://raw.githubusercontent.com/animationmaker606-maker/prison-admin-v2/refs/heads/main/code.lua"))()
]]

local Players      = game:GetService("Players")
local RunService   = game:GetService("RunService")
local UIS          = game:GetService("UserInputService")
local Workspace    = game:GetService("Workspace")
local RS           = game:GetService("ReplicatedStorage")
local Teams        = game:GetService("Teams")
local TweenService = game:GetService("TweenService")
local CoreGui      = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera      = Workspace.CurrentCamera

pcall(function()
    local o = CoreGui:FindFirstChild("ModernMenu16x9")
    if o then o:Destroy() end
end)

---------------------------------------------------------------------
-- TEMA
---------------------------------------------------------------------
local T = {
    base    = Color3.fromRGB(10, 12, 17),
    surface = Color3.fromRGB(17, 20, 27),
    card    = Color3.fromRGB(21, 25, 34),
    card2   = Color3.fromRGB(27, 32, 43),
    line    = Color3.fromRGB(36, 42, 56),
    text    = Color3.fromRGB(232, 237, 247),
    muted   = Color3.fromRGB(122, 133, 156),
    dim     = Color3.fromRGB(72, 81, 100),
    accent  = Color3.fromRGB(92, 140, 255),
    accent2 = Color3.fromRGB(158, 108, 255),
    ok      = Color3.fromRGB(53, 208, 127),
    bad     = Color3.fromRGB(255, 90, 110)
}
local F  = Enum.Font.GothamMedium
local FB = Enum.Font.GothamBold

---------------------------------------------------------------------
-- UTIL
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
local function stroke(o, c, t) return new("UIStroke", {Color = c, Thickness = t or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = 0.35}, o) end
local function grad(o, c1, c2, rot) return new("UIGradient", {Color = ColorSequence.new(c1, c2), Rotation = rot or 0}, o) end

local function tween(o, t, goal, style, dir)
    local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), goal)
    tw:Play()
    return tw
end

local function ripple(btn)
    local r = new("Frame", {
        Size = UDim2.fromOffset(0, 0), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 0.72, Parent = btn
    }, btn)
    corner(r, 999)
    local s = math.max(btn.AbsoluteSize.X, btn.AbsoluteSize.Y) * 2.2
    tween(r, 0.5, {Size = UDim2.fromOffset(s, s), BackgroundTransparency = 1}, Enum.EasingStyle.Quad)
    task.delay(0.55, function() r:Destroy() end)
end

local function press(o)
    local sc = o:FindFirstChildOfClass("UIScale") or new("UIScale", {Scale = 1}, o)
    tween(sc, 0.09, {Scale = 0.95})
    task.delay(0.1, function() tween(sc, 0.18, {Scale = 1}, Enum.EasingStyle.Back) end)
end

local function drag(frame, handle)
    handle = handle or frame
    local active, start, origin
    handle.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            active, start, origin = true, i.Position, frame.Position
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then active = false end
            end)
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if not active then return end
        if i.UserInputType ~= Enum.UserInputType.MouseMovement and i.UserInputType ~= Enum.UserInputType.Touch then return end
        local vp = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
        local d = i.Position - start
        frame.Position = UDim2.new(
            origin.X.Scale, math.clamp(origin.X.Offset + d.X, 0, vp.X - frame.AbsoluteSize.X),
            origin.Y.Scale, math.clamp(origin.Y.Offset + d.Y, 0, vp.Y - frame.AbsoluteSize.Y)
        )
    end)
end

---------------------------------------------------------------------
-- ROOT
---------------------------------------------------------------------
local gui = new("ScreenGui", {
    Name = "ModernMenu16x9", ResetOnSpawn = false,
    IgnoreGuiInset = true, DisplayOrder = 9999,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = CoreGui
})

---------------------------------------------------------------------
-- NOTIFIKASI
---------------------------------------------------------------------
local notifStack = new("Frame", {
    Size = UDim2.fromOffset(270, 0), Position = UDim2.new(1, -290, 0, 18),
    BackgroundTransparency = 1, Parent = gui
})
new("UIListLayout", {Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder}, notifStack)

local function notify(text, kind)
    local col = (kind == "ok" and T.ok) or (kind == "bad" and T.bad) or T.accent
    local card = new("Frame", {
        Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = T.card,
        BackgroundTransparency = 1, Parent = notifStack
    }, notifStack)
    corner(card, 10); stroke(card, T.line, 1)
    local bar = new("Frame", {Size = UDim2.fromOffset(3, 18), Position = UDim2.fromOffset(10, 10), BackgroundColor3 = col, Parent = card}, card)
    corner(bar, 2); grad(bar, col, col:Lerp(Color3.new(1, 1, 1), 0.35), 90)
    local lbl = new("TextLabel", {
        Size = UDim2.new(1, -30, 1, 0), Position = UDim2.fromOffset(22, 0),
        BackgroundTransparency = 1, Font = F, TextSize = 12, TextColor3 = T.text,
        TextTransparency = 1, Text = text, TextXAlignment = Enum.TextXAlignment.Left,
        Parent = card
    }, card)
    local x = card.Position
    card.Position = UDim2.new(x.X.Scale, x.X.Offset + 40, x.Y.Scale, x.Y.Offset)
    tween(card, 0.22, {BackgroundTransparency = 0, Position = x}, Enum.EasingStyle.Quart)
    tween(lbl, 0.22, {TextTransparency = 0})
    task.delay(2.6, function()
        tween(card, 0.22, {BackgroundTransparency = 1})
        tween(lbl, 0.22, {TextTransparency = 1})
        task.wait(0.26); card:Destroy()
    end)
end

---------------------------------------------------------------------
-- IKON
---------------------------------------------------------------------
local iconWrap = new("CanvasGroup", {
    Size = UDim2.fromOffset(54, 54), Position = UDim2.new(0, 26, 0, 130),
    BackgroundTransparency = 1, Parent = gui
})

local glow = new("Frame", {
    Size = UDim2.fromScale(1, 1), BackgroundColor3 = T.accent,
    BackgroundTransparency = 0.75, Parent = iconWrap
}, iconWrap)
corner(glow, 999); grad(glow, T.accent, T.accent2, 45)

local icon = new("TextButton", {
    Size = UDim2.fromScale(1, 1), BackgroundColor3 = T.surface,
    Text = "◈", Font = FB, TextSize = 22, TextColor3 = T.text,
    AutoButtonColor = false, ClipsDescendants = true, Parent = iconWrap
}, iconWrap)
corner(icon, 999)
local iconRing = new("UIStroke", {Color = T.accent, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = 0.15}, icon)
grad(iconRing, T.accent, T.accent2, 45)

local iconDot = new("Frame", {
    Size = UDim2.fromOffset(9, 9), AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(1, -6, 0, 6), BackgroundColor3 = T.bad, Parent = icon
}, icon)
corner(iconDot, 999); stroke(iconDot, T.surface, 1.5)

drag(iconWrap, icon)

task.spawn(function()
    while iconWrap.Parent do
        tween(glow, 1.8, {BackgroundTransparency = 0.92}, Enum.EasingStyle.Sine)
        tween(iconRing, 1.8, {Transparency = 0.55}, Enum.EasingStyle.Sine)
        task.wait(1.9)
        tween(glow, 1.8, {BackgroundTransparency = 0.75}, Enum.EasingStyle.Sine)
        tween(iconRing, 1.8, {Transparency = 0.15}, Enum.EasingStyle.Sine)
        task.wait(1.9)
    end
end)

---------------------------------------------------------------------
-- JENDELA
---------------------------------------------------------------------
local win = new("CanvasGroup", {
    Size = UDim2.fromOffset(556, 318), Position = UDim2.new(0, 96, 0, 130),
    BackgroundTransparency = 1, Visible = false, Parent = gui
})
local winScale = new("UIScale", {Scale = 0.9}, win)
new("UIAspectRatioConstraint", {AspectRatio = 16 / 9, AspectType = Enum.AspectType.FitWithinMaxSize}, win)

local shell = new("Frame", {
    Size = UDim2.fromScale(1, 1), BackgroundColor3 = T.base,
    ClipsDescendants = true, Parent = win
}, win)
corner(shell, 14); stroke(shell, T.line, 1)

local header = new("Frame", {Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1, Parent = shell}, shell)
drag(win, header)

local logo = new("Frame", {Size = UDim2.fromOffset(24, 24), Position = UDim2.fromOffset(14, 11), BackgroundColor3 = T.accent, Parent = header}, header)
corner(logo, 7); grad(logo, T.accent, T.accent2, 45)
new("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = FB, TextSize = 13, TextColor3 = Color3.new(1, 1, 1), Text = "P", Parent = logo}, logo)

new("TextLabel", {
    Size = UDim2.fromOffset(160, 16), Position = UDim2.fromOffset(46, 8),
    BackgroundTransparency = 1, Font = FB, TextSize = 12.5, TextColor3 = T.text,
    Text = "PRISON LIFE", TextXAlignment = Enum.TextXAlignment.Left, Parent = header
}, header)
new("TextLabel", {
    Size = UDim2.fromOffset(160, 12), Position = UDim2.fromOffset(46, 24),
    BackgroundTransparency = 1, Font = F, TextSize = 10, TextColor3 = T.dim,
    Text = "admin panel", TextXAlignment = Enum.TextXAlignment.Left, Parent = header
}, header)

local keyChip = new("Frame", {Size = UDim2.fromOffset(58, 18), Position = UDim2.new(1, -132, 0, 14), BackgroundColor3 = T.card, Parent = header}, header)
corner(keyChip, 5); stroke(keyChip, T.line, 1)
new("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = FB, TextSize = 9, TextColor3 = T.muted, Text = "R-SHIFT", Parent = keyChip}, keyChip)

local closeBtn = new("TextButton", {
    Size = UDim2.fromOffset(24, 24), Position = UDim2.new(1, -36, 0, 11),
    BackgroundColor3 = T.card, Text = "×", Font = FB, TextSize = 15,
    TextColor3 = T.muted, AutoButtonColor = false, ClipsDescendants = true, Parent = header
}, header)
corner(closeBtn, 7); stroke(closeBtn, T.line, 1)
closeBtn.MouseEnter:Connect(function() tween(closeBtn, 0.15, {BackgroundColor3 = T.bad, TextColor3 = T.text}) end)
closeBtn.MouseLeave:Connect(function() tween(closeBtn, 0.15, {BackgroundColor3 = T.card, TextColor3 = T.muted}) end)

local rail = new("Frame", {Size = UDim2.fromOffset(48, 0), Position = UDim2.fromOffset(10, 50), BackgroundTransparency = 1, Parent = shell}, shell)
new("UIListLayout", {Padding = UDim.new(0, 6), HorizontalAlignment = Enum.HorizontalAlignment.Center}, rail)

local indicator = new("Frame", {
    Size = UDim2.fromOffset(2, 18), Position = UDim2.fromOffset(4, 60),
    BackgroundColor3 = T.accent, Parent = shell
}, shell)
corner(indicator, 2); grad(indicator, T.accent, T.accent2, 90)

local statusBar = new("Frame", {Size = UDim2.new(1, 0, 0, 20), Position = UDim2.new(0, 0, 1, -20), BackgroundColor3 = T.surface, BackgroundTransparency = 0.4, Parent = shell}, shell)
local statusDot = new("Frame", {Size = UDim2.fromOffset(5, 5), Position = UDim2.fromOffset(12, 8), BackgroundColor3 = T.ok, Parent = statusBar}, statusBar)
corner(statusDot, 999)
local statusLbl = new("TextLabel", {
    Size = UDim2.new(1, -40, 1, 0), Position = UDim2.fromOffset(22, 0),
    BackgroundTransparency = 1, Font = F, TextSize = 9.5, TextColor3 = T.dim,
    Text = "idle", TextXAlignment = Enum.TextXAlignment.Left, Parent = statusBar
}, statusBar)
new("TextLabel", {
    Size = UDim2.fromOffset(50, 20), Position = UDim2.new(1, -58, 0, 0),
    BackgroundTransparency = 1, Font = FB, TextSize = 9, TextColor3 = T.dim,
    Text = "v3.0", TextXAlignment = Enum.TextXAlignment.Right, Parent = statusBar
}, statusBar)

local function setStatus(text, kind)
    statusLbl.Text = text
    statusDot.BackgroundColor3 = (kind == "ok" and T.ok) or (kind == "bad" and T.bad) or T.accent
end

---------------------------------------------------------------------
-- SISTEM TAB
---------------------------------------------------------------------
local tabs, pages, order = {}, {}, {}
local currentTab
local openHook = function() end

local function selectTab(name)
    if currentTab == name or not pages[name] then return end
    currentTab = name

    for n, p in pairs(pages) do
        if n == name then
            p.Visible = true
            p.GroupTransparency = 1
            p.Position = UDim2.fromOffset(74, 50)
            tween(p, 0.22, {GroupTransparency = 0, Position = UDim2.fromOffset(60, 50)})
        else
            local tw = tween(p, 0.14, {GroupTransparency = 1})
            tw.Completed:Connect(function()
                if currentTab ~= n then p.Visible = false end
            end)
        end
    end

    for n, b in pairs(tabs) do
        local on = n == name
        tween(b, 0.16, {
            BackgroundColor3 = on and T.card2 or T.surface,
            BackgroundTransparency = on and 0 or 1,
            TextColor3 = on and T.text or T.dim
        })
    end

    local btn = tabs[name]
    if btn then
        local y = btn.AbsolutePosition.Y - rail.AbsolutePosition.Y + 50 + (btn.AbsoluteSize.Y - 18) / 2
        tween(indicator, 0.22, {Position = UDim2.fromOffset(4, y)}, Enum.EasingStyle.Quart)
    end
end

local UI = {}

function UI:CreateTab(name, glyph)
    local btn = new("TextButton", {
        Size = UDim2.fromOffset(38, 38), BackgroundColor3 = T.surface,
        Text = glyph, Font = FB, TextSize = 16, TextColor3 = T.dim,
        BackgroundTransparency = 1, AutoButtonColor = false, ClipsDescendants = true,
        LayoutOrder = #order + 1, Parent = rail
    }, rail)
    corner(btn, 10)

    local page = new("CanvasGroup", {
        Size = UDim2.new(1, -70, 1, -76), Position = UDim2.fromOffset(60, 50),
        BackgroundTransparency = 1, Visible = false, GroupTransparency = 1, Parent = shell
    }, shell)
    local scroll = new("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 3, ScrollBarImageColor3 = T.line, Parent = page
    }, page)
    new("UIListLayout", {Padding = UDim.new(0, 7)}, scroll)
    new("UIPadding", {PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 10)}, scroll)

    tabs[name] = btn
    pages[name] = page
    table.insert(order, name)

    btn.MouseEnter:Connect(function()
        if currentTab ~= name then tween(btn, 0.15, {BackgroundTransparency = 0, BackgroundColor3 = T.card, TextColor3 = T.muted}) end
    end)
    btn.MouseLeave:Connect(function()
        if currentTab ~= name then tween(btn, 0.15, {BackgroundTransparency = 1, TextColor3 = T.dim}) end
    end)
    btn.MouseButton1Click:Connect(function() selectTab(name) end)

    return scroll
end

function UI:Section(parent, title)
    local f = new("Frame", {Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, Parent = parent}, parent)
    new("TextLabel", {
        Size = UDim2.new(1, -6, 1, 0), BackgroundTransparency = 1, Font = FB,
        TextSize = 9.5, TextColor3 = T.dim, Text = string.upper(title),
        TextXAlignment = Enum.TextXAlignment.Left, Parent = f
    }, f)
    return f
end

function UI:Toggle(parent, text, default, cb)
    local card = new("Frame", {Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = T.card, Parent = parent}, parent)
    corner(card, 9); stroke(card, T.line, 1)

    local lbl = new("TextLabel", {
        Size = UDim2.new(1, -66, 1, 0), Position = UDim2.fromOffset(11, 0),
        BackgroundTransparency = 1, Font = F, TextSize = 11.5, TextColor3 = T.muted,
        Text = text, TextXAlignment = Enum.TextXAlignment.Left, Parent = card
    }, card)

    local pill = new("Frame", {
        Size = UDim2.fromOffset(36, 20), Position = UDim2.new(1, -48, 0.5, -10),
        BackgroundColor3 = T.card2, Parent = card
    }, card)
    corner(pill, 10)
    local knob = new("Frame", {
        Size = UDim2.fromOffset(14, 14), Position = UDim2.fromOffset(3, 3),
        BackgroundColor3 = T.dim, Parent = pill
    }, pill)
    corner(knob, 7)

    local on = default or false
    local function render()
        tween(pill, 0.2, {BackgroundColor3 = on and T.ok or T.card2}, Enum.EasingStyle.Quart)
        tween(knob, 0.24, {Position = UDim2.fromOffset(on and 19 or 3, 3)}, Enum.EasingStyle.Back)
        tween(lbl, 0.16, {TextColor3 = on and T.text or T.muted})
    end

    local hit = new("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Parent = card}, card)
    hit.MouseButton1Click:Connect(function()
        on = not on
        render()
        press(card)
        if cb then cb(on) end
    end)
    render()
    return card
end

function UI:Stepper(parent, label, default, step, min, max, cb)
    local card = new("Frame", {Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = T.card, Parent = parent}, parent)
    corner(card, 9); stroke(card, T.line, 1)

    local val = default
    local lbl = new("TextLabel", {
        Size = UDim2.new(1, -84, 1, 0), Position = UDim2.fromOffset(11, 0),
        BackgroundTransparency = 1, Font = F, TextSize = 11.5, TextColor3 = T.text,
        Text = label .. ":  " .. tostring(val), TextXAlignment = Enum.TextXAlignment.Left, Parent = card
    }, card)

    local function mkBtn(txt, x, col, delta)
        local b = new("TextButton", {
            Size = UDim2.fromOffset(26, 22), Position = UDim2.new(1, x, 0.5, -11),
            BackgroundColor3 = T.card2, Text = txt, Font = FB, TextSize = 12,
            TextColor3 = T.muted, AutoButtonColor = false, ClipsDescendants = true, Parent = card
        }, card)
        corner(b, 6); stroke(b, T.line, 1)
        b.MouseEnter:Connect(function() tween(b, 0.14, {BackgroundColor3 = col, TextColor3 = Color3.new(1, 1, 1)}) end)
        b.MouseLeave:Connect(function() tween(b, 0.14, {BackgroundColor3 = T.card2, TextColor3 = T.muted}) end)
        b.MouseButton1Click:Connect(function()
            val = math.clamp(val + delta, min, max)
            lbl.Text = label .. ":  " .. tostring(val)
            press(b)
            if cb then cb(val) end
        end)
    end

    mkBtn("−", -62, T.bad, -step)
    mkBtn("+", -32, T.ok, step)
    return card
end

function UI:Button(parent, text, color, cb)
    local col = color or T.accent
    local b = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = T.card,
        Text = "", Font = F, TextSize = 11.5, TextColor3 = T.muted,
        AutoButtonColor = false, ClipsDescendants = true, Parent = parent
    }, parent)
    corner(b, 9); stroke(b, T.line, 1)

    local sweep = new("Frame", {
        Size = UDim2.new(1, 0, 1, 0), Position = UDim2.fromOffset(-300, 0),
        BackgroundColor3 = col, BackgroundTransparency = 0.82, Parent = b
    }, b)
    grad(sweep, col, col:Lerp(Color3.new(1, 1, 1), 0.25), 0)

    local lbl = new("TextLabel", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        Font = F, TextSize = 11.5, TextColor3 = T.muted, Text = text, Parent = b
    }, b)

    b.MouseEnter:Connect(function()
        sweep.Position = UDim2.fromOffset(-b.AbsoluteSize.X, 0)
        tween(sweep, 0.35, {Position = UDim2.fromOffset(0, 0)})
        tween(lbl, 0.16, {TextColor3 = T.text})
        tween(b, 0.16, {BackgroundColor3 = T.card2})
    end)
    b.MouseLeave:Connect(function()
        tween(sweep, 0.3, {Position = UDim2.fromOffset(b.AbsoluteSize.X, 0)})
        tween(lbl, 0.16, {TextColor3 = T.muted})
        tween(b, 0.16, {BackgroundColor3 = T.card})
    end)
    b.MouseButton1Click:Connect(function()
        press(b); ripple(b)
        if cb then cb() end
    end)
    return b
end

function UI:Textbox(parent, placeholder, cb)
    local box = new("TextBox", {
        Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = T.card,
        Font = F, TextSize = 11.5, TextColor3 = T.text, Text = "",
        PlaceholderText = placeholder, PlaceholderColor3 = T.dim,
        ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, Parent = parent
    }, parent)
    corner(box, 9)
    local st = stroke(box, T.line, 1)
    new("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10)}, box)

    box.Focused:Connect(function()
        tween(st, 0.16, {Color = T.accent, Transparency = 0})
        tween(box, 0.16, {BackgroundColor3 = T.card2})
    end)
    box.FocusLost:Connect(function(enter)
        tween(st, 0.16, {Color = T.line, Transparency = 0.35})
        tween(box, 0.16, {BackgroundColor3 = T.card})
        if cb then cb(box.Text, enter) end
    end)
    return box
end

---------------------------------------------------------------------
-- BUKA / TUTUP
---------------------------------------------------------------------
local opened = false

local function setOpen(v)
    opened = v
    if v then
        win.Visible = true
        winScale.Scale = 0.9
        win.GroupTransparency = 1
        win.Position = UDim2.new(0, 96, 0, 130)
        tween(winScale, 0.3, {Scale = 1}, Enum.EasingStyle.Back)
        tween(win, 0.22, {GroupTransparency = 0})
        tween(win, 0.3, {Position = UDim2.new(0, 96, 0, 118)}, Enum.EasingStyle.Quart)
        for i, name in ipairs(order) do
            local b = tabs[name]
            b.TextTransparency = 1
            task.delay(0.03 * i, function()
                tween(b, 0.22, {TextTransparency = 0})
            end)
        end
        if not currentTab and order[1] then selectTab(order[1]) end
        setStatus("ready", "ok")
        openHook()
    else
        tween(winScale, 0.16, {Scale = 0.92})
        local tw = tween(win, 0.16, {GroupTransparency = 1})
        tw.Completed:Connect(function() win.Visible = false end)
        setStatus("idle")
    end
end

icon.MouseButton1Click:Connect(function()
    setOpen(not opened)
    press(icon); ripple(icon)
    tween(iconDot, 0.2, {BackgroundColor3 = opened and T.ok or T.bad})
end)
closeBtn.MouseButton1Click:Connect(function() setOpen(false) end)

UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.RightShift then
        setOpen(not opened)
        tween(iconDot, 0.2, {BackgroundColor3 = opened and T.ok or T.bad})
    elseif i.KeyCode == Enum.KeyCode.Escape and opened then
        setOpen(false)
    end
end)

---------------------------------------------------------------------
-- WRAPPER (nama fungsi dipertahankan)
---------------------------------------------------------------------
local function addToggle(parent, text, cb) return UI:Toggle(parent, text, false, cb) end
local function addStepper(parent, label, def, step, min, max, cb) return UI:Stepper(parent, label, def, step, min, max, cb) end
local function addButton(parent, text, color, cb) return UI:Button(parent, text, color, cb) end

local glyphs = { Gerakan = "◈", Teleport = "⌖", ["Ambil Item"] = "▤", ["Pilih Tim"] = "⚑" }
local function createTab(name)
    return UI:CreateTab(name, glyphs[name] or "•")
end

---------------------------------------------------------------------
-- TAB
---------------------------------------------------------------------
local MovePage     = createTab("Gerakan")
local TeleportPage = createTab("Teleport")
local ItemPage     = createTab("Ambil Item")
local TeamPage     = createTab("Pilih Tim")

selectTab("Gerakan")

-- ==========================================
-- TAB 1: GERAKAN
-- ==========================================
local flySpeed  = 60
local walkSpeed = 50

UI:Section(MovePage, "Movement")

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
        setStatus("noclip: on", "ok")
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
        setStatus("noclip: off")
    end
end)

local flyConn, bg, bv = nil, nil, nil
addToggle(MovePage, "Terbang (Fly)", function(state)
    local char = LocalPlayer.Character
    local hrp  = char and char:FindFirstChild("HumanoidRootPart")
    local hum  = char and char:FindFirstChildOfClass("Humanoid")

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
        setStatus("fly: on", "ok")
    else
        if flyConn then flyConn:Disconnect() flyConn = nil end
        if bg then bg:Destroy() bg = nil end
        if bv then bv:Destroy() bv = nil end
        if hum then hum.PlatformStand = false end
        setStatus("fly: off")
    end
end)

addStepper(MovePage, "Kecepatan Terbang", flySpeed, 15, 15, 300, function(v) flySpeed = v end)

local infJumpConn = nil
addToggle(MovePage, "Infinite Jump", function(state)
    if state then
        infJumpConn = UIS.JumpRequest:Connect(function()
            local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
        end)
    else
        if infJumpConn then infJumpConn:Disconnect() infJumpConn = nil end
    end
end)

UI:Section(MovePage, "Kecepatan")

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
-- TAB 2: TELEPORT & TWEEN MOBIL
-- ==========================================
UI:Section(TeleportPage, "Target")

local PlayerInput = UI:Textbox(TeleportPage, "Ketik nama player, atau kosongkan/'Random'...")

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

    local tw = TweenService:Create(cfVal, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {Value = targetCFrame})
    tw:Play()
    tw.Completed:Wait()
    conn:Disconnect()
    cfVal:Destroy()
end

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

UI:Section(TeleportPage, "Aksi")

addButton(TeleportPage, "Teleport ke Player (Sesuai Input)", T.accent, function()
    local target = resolveTargetPlayer()
    local targetHRP = target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
    local myHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if targetHRP and myHRP then
        myHRP.CFrame = targetHRP.CFrame * CFrame.new(0, 2, 3)
        setStatus("teleport: " .. target.Name, "ok")
        notify("Ke " .. target.Name, "ok")
    else
        notify("Target tidak ditemukan", "bad")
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
        if myHRP then
            myHRP.CFrame = targetHRP.CFrame * CFrame.new(0, 2, 3)
            notify("Teleport random", "ok")
        end
    else
        notify("Tidak ada player lain", "bad")
    end
end)

addButton(TeleportPage, "Tween / Ambil Mobil ke Sini", Color3.fromRGB(215, 125, 45), function()
    local myHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not myHRP then return end
    local car = getOrSpawnCar()
    if car then
        tweenCarModel(car, myHRP.CFrame * CFrame.new(0, 3, -10), 220)
        notify("Mobil ditarik", "ok")
    else
        notify("Mobil tidak tersedia", "bad")
    end
end)

addButton(TeleportPage, "Tween Mobil → Jemput Target → Kembali", Color3.fromRGB(165, 65, 195), function()
    local targetPlr = resolveTargetPlayer()
    local myChar = LocalPlayer.Character
    local myHRP  = myChar and myChar:FindFirstChild("HumanoidRootPart")
    local myHum  = myChar and myChar:FindFirstChildOfClass("Humanoid")
    local targetHRP = targetPlr and targetPlr.Character and targetPlr.Character:FindFirstChild("HumanoidRootPart")

    if not (myHRP and myHum and targetHRP) then
        notify("Target tidak valid", "bad")
        return
    end

    local originCFrame = myHRP.CFrame
    local selectedCar, driverSeat, passengerSeat = getOrSpawnCar()
    if not (selectedCar and driverSeat and passengerSeat) then
        notify("Mobil tidak tersedia", "bad")
        return
    end

    setStatus("menjemput " .. targetPlr.Name, "ok")

    myHRP.CFrame = driverSeat.CFrame + Vector3.new(0, 2, 0)
    task.wait(0.2)
    driverSeat:Sit(myHum)
    task.wait(0.25)

    local startTime = tick()
    while tick() - startTime < 4.0 do
        if passengerSeat.Occupant or not targetHRP or not targetHRP.Parent then break end
        local offset = selectedCar:GetPivot():ToObjectSpace(passengerSeat.CFrame)
        local goalCFrame = targetHRP.CFrame * offset:Inverse()
        tweenCarModel(selectedCar, goalCFrame, 240)
        task.wait(0.1)
    end

    task.wait(0.2)
    tweenCarModel(selectedCar, originCFrame * CFrame.new(0, 3, 0), 220)
    setStatus("jemput selesai", "ok")
    notify("Target dijemput", "ok")
end)

-- ==========================================
-- TAB 3: BRING ITEM
-- ==========================================
UI:Section(ItemPage, "Pencarian")

local ItemSearchBox = UI:Textbox(ItemPage, "Filter item (ak47, shotgun, keycard, dll)...")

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
ItemListHolder.Size = UDim2.new(1, 0, 0, 0)
ItemListHolder.AutomaticSize = Enum.AutomaticSize.Y
ItemListHolder.LayoutOrder = 10

local ItemListLayout = Instance.new("UIListLayout", ItemListHolder)
ItemListLayout.Padding = UDim.new(0, 5)

local function refreshItemList()
    for _, child in ipairs(ItemListHolder:GetChildren()) do
        if child:IsA("TextButton") then child:Destroy() end
    end

    local filterText = ItemSearchBox.Text:lower()
    local foundItems = {}

    for _, root in ipairs({Workspace, RS}) do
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
            setStatus("ambil: " .. itemData.name, "ok")
        end)
    end
end

addButton(ItemPage, "Scan Seluruh Map & Storage", Color3.fromRGB(120, 70, 210), refreshItemList)
ItemSearchBox:GetPropertyChangedSignal("Text"):Connect(refreshItemList)

-- ==========================================
-- TAB 4: PILIH TIM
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
    local hrp  = char and char:FindFirstChild("HumanoidRootPart")
    local hum  = char and char:FindFirstChildOfClass("Humanoid")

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
        setStatus("tim: criminal", "ok")
        notify("Criminal (auto respawn)", "ok")
        return
    end

    for _, remote in ipairs(RS:GetDescendants()) do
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

    setStatus("tim: " .. targetName, "ok")
    notify("Pindah ke " .. targetName, "ok")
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

UI:Section(TeamPage, "Pilih Tim")
buildTeamButtons()

openHook = function()
    refreshItemList()
    buildTeamButtons()
end

notify("Panel dimuat", "ok")
setStatus("ready", "ok")