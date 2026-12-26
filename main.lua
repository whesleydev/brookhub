--[[
    BrookHub  —  single file
    target    : Brookhaven RP
    executor  : Arceus X / Delta / Fluxus
    usage     : loadstring(game:HttpGet("<raw url>"))()
]]

local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local UserInputService  = game:GetService("UserInputService")
local Lighting          = game:GetService("Lighting")
local VirtualUser       = game:GetService("VirtualUser")
local CoreGui           = game:GetService("CoreGui")

local LP   = Players.LocalPlayer
local genv = getgenv or function() return _G end

if genv().BrookHub and genv().BrookHub.Unload then
    pcall(genv().BrookHub.Unload)
end

local S = {
    WalkSpeed    = 16,
    JumpPower    = 50,
    Noclip       = false,
    NoclipCarry  = false,
    NoclipRadius = 6,
    InfJump      = false,
    AntiFling    = false,
    AntiVoid     = false,
    AutoAfk      = false,
    Invisible    = false,
    ESP          = false,
    Fly          = false,
    FlySpeed     = 60,
    CarSpeed     = false,
    CarSpeedVal  = 200,
    CarNoclip    = false,
    CarFloat     = false,
    CarFly       = false,
    CarFlySpeed  = 5,
    CarNoGrav    = false,
    FollowTarget = nil,
    OrbitTarget  = nil,
    Ghost        = false,
    AuraRadius   = 25,
}

local connections = {}
local function track(c) connections[#connections + 1] = c return c end

-- ============================================================
-- helpers
-- ============================================================
local function new(class, props)
    local o = Instance.new(class)
    for k, v in next, props do
        if k ~= "Parent" then o[k] = v end
    end
    if props.Parent then o.Parent = props.Parent end
    return o
end

local function getChar() return LP.Character end
local function getHum()
    local c = getChar()
    return c and c:FindFirstChildOfClass("Humanoid")
end
local function getRoot()
    local c = getChar()
    return c and c:FindFirstChild("HumanoidRootPart")
end
local function rootOf(plr)
    if not plr or not plr.Parent or not plr.Character then return nil end
    return plr.Character:FindFirstChild("HumanoidRootPart")
end

-- ============================================================
-- UI
-- ============================================================
local TweenService = game:GetService("TweenService")

local Win = new("ScreenGui", {
    Name = "BrookHub",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 9999,
})
if not pcall(function() Win.Parent = CoreGui end) then
    Win.Parent = LP:WaitForChild("PlayerGui")
end

local ACCENT = Color3.fromRGB(140, 100, 255)
local ACCENT2 = Color3.fromRGB(80, 200, 255)
local BG      = Color3.fromRGB(13, 13, 19)
local PANEL   = Color3.fromRGB(24, 24, 34)
local PANEL2  = Color3.fromRGB(31, 31, 44)
local TXT     = Color3.fromRGB(240, 240, 250)
local MUTED   = Color3.fromRGB(140, 140, 165)

local function gradient(obj, c1, c2, rot)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new(c1, c2)
    g.Rotation = rot or 0
    g.Parent = obj
    return g
end

local function corner(obj, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r)
    c.Parent = obj
    return c
end

local Main = new("Frame", {
    Parent = Win,
    Size = UDim2.new(0, 304, 0, 430),
    Position = UDim2.new(0, 15, 0, 50),
    BackgroundColor3 = BG,
    BorderSizePixel = 0,
    ClipsDescendants = true,
})

-- soft glow behind
local Glow = new("Frame", {
    Parent = Win,
    Size = UDim2.new(0, 320, 0, 446),
    Position = UDim2.new(0, 7, 0, 42),
    BackgroundColor3 = ACCENT,
    BackgroundTransparency = 0.88,
    BorderSizePixel = 0,
    ZIndex = 0,
})
corner(Glow, 20)

corner(Main, 14)
Main.ZIndex = 2
local stroke = Instance.new("UIStroke")
stroke.Thickness = 1.2
stroke.Transparency = 0.35
stroke.Parent = Main
gradient(stroke, ACCENT, ACCENT2, 45)

local Header = new("Frame", {
    Parent = Main,
    Size = UDim2.new(1, 0, 0, 40),
    BackgroundColor3 = PANEL,
    BorderSizePixel = 0,
    ZIndex = 5,
})
corner(Header, 14)
gradient(Header, Color3.fromRGB(46, 32, 78), Color3.fromRGB(24, 24, 34), 90)

local accentLine = new("Frame", {
    Parent = Header,
    Size = UDim2.new(1, 0, 0, 1.5),
    Position = UDim2.new(0, 0, 1, -1.5),
    BackgroundColor3 = ACCENT,
    BorderSizePixel = 0,
    ZIndex = 6,
})
gradient(accentLine, ACCENT, ACCENT2, 0)

new("TextLabel", {
    Parent = Header,
    Size = UDim2.new(1, -100, 0, 20),
    Position = UDim2.new(0, 16, 0, 6),
    BackgroundTransparency = 1,
    Text = "brook hub",
    TextColor3 = TXT,
    TextXAlignment = Enum.TextXAlignment.Left,
    Font = Enum.Font.GothamBold,
    TextSize = 15,
    ZIndex = 6,
})

new("TextLabel", {
    Parent = Header,
    Size = UDim2.new(1, -100, 0, 14),
    Position = UDim2.new(0, 16, 0, 22),
    BackgroundTransparency = 1,
    Text = "brookhaven rp",
    TextColor3 = MUTED,
    TextXAlignment = Enum.TextXAlignment.Left,
    Font = Enum.Font.Gotham,
    TextSize = 9,
    ZIndex = 6,
})

local MinBtn = new("TextButton", {
    Parent = Header, Size = UDim2.new(0, 24, 0, 24), Position = UDim2.new(1, -60, 0, 8),
    BackgroundColor3 = Color3.fromRGB(40, 40, 56), Text = "-", TextColor3 = TXT,
    TextSize = 16, Font = Enum.Font.GothamBold, BorderSizePixel = 0, ZIndex = 6,
})
corner(MinBtn, 7)

local CloseBtn = new("TextButton", {
    Parent = Header, Size = UDim2.new(0, 24, 0, 24), Position = UDim2.new(1, -32, 0, 8),
    BackgroundColor3 = Color3.fromRGB(64, 32, 48), Text = "x", TextColor3 = TXT,
    TextSize = 13, Font = Enum.Font.GothamBold, BorderSizePixel = 0, ZIndex = 6,
})
corner(CloseBtn, 7)

local OpenBtn = new("TextButton", {
    Parent = Win, Size = UDim2.new(0, 46, 0, 46), Position = UDim2.new(0, 15, 0, 50),
    BackgroundColor3 = ACCENT, Text = "B", TextColor3 = TXT,
    Font = Enum.Font.GothamBold, TextSize = 19, BorderSizePixel = 0, Visible = false,
    ZIndex = 10,
})
corner(OpenBtn, 23)
new("UIStroke", { Parent = OpenBtn, Color = ACCENT2, Thickness = 1.5, Transparency = 0.3 })

local function showMenu(v)
    Main.Visible = v
    Glow.Visible = v
    OpenBtn.Visible = not v
end
OpenBtn.MouseButton1Click:Connect(function() showMenu(true) end)
MinBtn.MouseButton1Click:Connect(function() showMenu(false) end)
CloseBtn.MouseButton1Click:Connect(function() showMenu(false) end)

-- drag
do
    local dragging, startInput, startPos, glowPos
    Header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            startInput = input.Position
            startPos = Main.Position
            glowPos = Glow.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    track(UserInputService.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
            local d = input.Position - startInput
            Main.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + d.X,
                startPos.Y.Scale, startPos.Y.Offset + d.Y
            )
            Glow.Position = UDim2.new(
                glowPos.X.Scale, glowPos.X.Offset + d.X,
                glowPos.Y.Scale, glowPos.Y.Offset + d.Y
            )
        end
    end))
end

-- tabs
local TabBar = new("Frame", {
    Parent = Main,
    Size = UDim2.new(1, -20, 0, 26),
    Position = UDim2.new(0, 10, 0, 48),
    BackgroundTransparency = 1,
    ZIndex = 5,
})
new("UIListLayout", {
    Parent = TabBar, FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder,
})

local Content = new("Frame", {
    Parent = Main,
    Size = UDim2.new(1, -20, 1, -86),
    Position = UDim2.new(0, 10, 0, 80),
    BackgroundTransparency = 1,
    ClipsDescendants = true,
    ZIndex = 5,
})

local pages, activeTab = {}, nil
local tabButtons = {}

local function makeTab(name)
    local btn = new("TextButton", {
        Parent = TabBar, Size = UDim2.new(0, 43, 1, 0), BackgroundColor3 = PANEL,
        Text = name, TextColor3 = MUTED, Font = Enum.Font.GothamMedium,
        TextSize = 10, BorderSizePixel = 0, AutoButtonColor = false, ZIndex = 5,
    })
    corner(btn, 8)
    tabButtons[name] = btn

    local page = new("ScrollingFrame", {
        Parent = Content,
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = ACCENT,
        ScrollBarImageTransparency = 0.25,
        CanvasSize = UDim2.new(0, 0, 0, 600),
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ScrollingEnabled = true,
        Visible = false,
        ZIndex = 5,
    })
    local layout = new("UIListLayout", {
        Parent = page, Padding = UDim.new(0, 5),
        SortOrder = Enum.SortOrder.LayoutOrder,
    })
    new("UIPadding", {
        Parent = page, PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 10),
    })

    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        page.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 16)
    end)

    pages[name] = page

    btn.MouseButton1Click:Connect(function()
        for n, p in next, pages do p.Visible = (n == name) end
        for n, b in next, tabButtons do
            if n == name then
                b.TextColor3 = TXT
                b.BackgroundColor3 = ACCENT
                if not b:FindFirstChild("UIGradient") then gradient(b, ACCENT, Color3.fromRGB(96, 64, 210), 0) end
            else
                b.TextColor3 = MUTED
                b.BackgroundColor3 = PANEL
                local g = b:FindFirstChild("UIGradient")
                if g then g:Destroy() end
            end
        end
        activeTab = name
    end)

    if not activeTab then
        activeTab = name
        page.Visible = true
        btn.TextColor3 = TXT
        btn.BackgroundColor3 = ACCENT
        gradient(btn, ACCENT, Color3.fromRGB(96, 64, 210), 0)
    end
    return page
end

local function section(parent, title)
    local holder = new("Frame", {
        Parent = parent, Size = UDim2.new(1, 0, 0, 20),
        BackgroundTransparency = 1, ZIndex = 5,
    })
    new("Frame", {
        Parent = holder, Size = UDim2.new(0, 3, 0, 10), Position = UDim2.new(0, 0, 0, 5),
        BackgroundColor3 = ACCENT, BorderSizePixel = 0, ZIndex = 5,
    })
    new("TextLabel", {
        Parent = holder, Size = UDim2.new(1, -10, 1, 0), Position = UDim2.new(0, 9, 0, 0),
        BackgroundTransparency = 1, Text = title:upper(), TextColor3 = ACCENT,
        TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.GothamBold, TextSize = 10, ZIndex = 5,
    })
    return holder
end

local function toggle(parent, label, default, callback)
    local row = new("TextButton", {
        Parent = parent, Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = PANEL,
        Text = "", BorderSizePixel = 0, AutoButtonColor = false, ZIndex = 5,
    })
    corner(row, 8)
    new("UIStroke", { Parent = row, Color = Color3.fromRGB(48, 48, 66), Thickness = 1, Transparency = 0.6 })

    new("TextLabel", {
        Parent = row, Size = UDim2.new(1, -60, 1, 0), Position = UDim2.new(0, 12, 0, 0),
        BackgroundTransparency = 1, Text = label, TextColor3 = TXT,
        TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.Gotham, TextSize = 11, ZIndex = 5,
    })

    local pill = new("Frame", {
        Parent = row, Size = UDim2.new(0, 34, 0, 18),
        Position = UDim2.new(1, -46, 0.5, -9),
        BackgroundColor3 = Color3.fromRGB(44, 44, 60), BorderSizePixel = 0, ZIndex = 5,
    })
    corner(pill, 9)

    local dot = new("Frame", {
        Parent = pill, Size = UDim2.new(0, 14, 0, 14),
        Position = UDim2.new(0, 2, 0.5, -7),
        BackgroundColor3 = Color3.fromRGB(150, 150, 175), BorderSizePixel = 0, ZIndex = 6,
    })
    corner(dot, 7)

    local state = default and true or false
    local function render(animate)
        local targetPos = state and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
        local targetCol = state and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(150, 150, 175)
        pill.BackgroundColor3 = state and ACCENT or Color3.fromRGB(44, 44, 60)
        if animate then
            TweenService:Create(dot, TweenInfo.new(0.15, Enum.EasingStyle.Quad), { Position = targetPos, BackgroundColor3 = targetCol }):Play()
        else
            dot.Position = targetPos
            dot.BackgroundColor3 = targetCol
        end
    end
    render(false)

    row.MouseButton1Click:Connect(function()
        state = not state
        render(true)
        callback(state)
    end)
    return row
end

local function slider(parent, label, min, max, default, callback)
    local row = new("Frame", {
        Parent = parent, Size = UDim2.new(1, 0, 0, 48),
        BackgroundColor3 = PANEL, BorderSizePixel = 0, ZIndex = 5,
    })
    corner(row, 8)
    new("UIStroke", { Parent = row, Color = Color3.fromRGB(48, 48, 66), Thickness = 1, Transparency = 0.6 })

    local valLbl = new("TextLabel", {
        Parent = row, Size = UDim2.new(0, 60, 0, 20), Position = UDim2.new(1, -72, 0, 5),
        BackgroundTransparency = 1, Text = tostring(default), TextColor3 = ACCENT,
        TextXAlignment = Enum.TextXAlignment.Right, Font = Enum.Font.GothamBold, TextSize = 11,
        ZIndex = 5,
    })
    new("TextLabel", {
        Parent = row, Size = UDim2.new(1, -90, 0, 20), Position = UDim2.new(0, 12, 0, 5),
        BackgroundTransparency = 1, Text = label, TextColor3 = TXT,
        TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.Gotham, TextSize = 11,
        ZIndex = 5,
    })

    local hit = new("Frame", {
        Parent = row, Size = UDim2.new(1, -24, 0, 20), Position = UDim2.new(0, 12, 0, 24),
        BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 5,
    })
    local bar = new("Frame", {
        Parent = hit, Size = UDim2.new(1, 0, 0, 6), Position = UDim2.new(0, 0, 0.5, -3),
        BackgroundColor3 = Color3.fromRGB(44, 44, 60), BorderSizePixel = 0, ZIndex = 5,
    })
    corner(bar, 3)

    local fill = new("Frame", {
        Parent = bar, Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = ACCENT,
        BorderSizePixel = 0, ZIndex = 6,
    })
    corner(fill, 3)
    gradient(fill, ACCENT, ACCENT2, 0)

    local knob = new("Frame", {
        Parent = bar, Size = UDim2.new(0, 12, 0, 12), Position = UDim2.new(0, -6, 0.5, -6),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255), BorderSizePixel = 0, ZIndex = 7,
    })
    corner(knob, 6)

    local function set(v)
        v = math.clamp(v, min, max)
        local a = (v - min) / (max - min)
        fill.Size = UDim2.new(a, 0, 1, 0)
        knob.Position = UDim2.new(a, -6, 0.5, -6)
        valLbl.Text = tostring(math.floor(v * 10 + 0.5) / 10)
        callback(v)
    end

    local dragging = false
    local function update(input)
        local rel = (input.Position.X - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1)
        set(min + math.clamp(rel, 0, 1) * (max - min))
    end

    hit.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            update(input)
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    track(UserInputService.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
            update(input)
        end
    end))

    set(default)
    return row
end

local function button(parent, label, callback)
    local b = new("TextButton", {
        Parent = parent, Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = PANEL2,
        Text = label, TextColor3 = TXT, Font = Enum.Font.GothamMedium,
        TextSize = 11, BorderSizePixel = 0, AutoButtonColor = false, ZIndex = 5,
    })
    corner(b, 8)
    new("UIStroke", { Parent = b, Color = ACCENT, Thickness = 1, Transparency = 0.55 })

    b.MouseEnter:Connect(function() b.BackgroundColor3 = Color3.fromRGB(40, 40, 58) end)
    b.MouseLeave:Connect(function() b.BackgroundColor3 = PANEL2 end)
    b.MouseButton1Click:Connect(function()
        b.BackgroundColor3 = PANEL2
        callback()
    end)
    return b
end

local function hint(parent, text)
    local lbl = new("TextLabel", {
        Parent = parent, Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1,
        Text = text, TextColor3 = MUTED, TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        Font = Enum.Font.Gotham, TextSize = 9, TextWrapped = true, ZIndex = 5,
    })
    return lbl
end

-- ============================================================
-- FLY PAD
-- ============================================================
local flyInput = { up = false, down = false, left = false, right = false }

local Pad = new("Frame", {
    Parent = Win,
    Size = UDim2.new(0, 150, 0, 150),
    Position = UDim2.new(1, -175, 1, -215),
    BackgroundTransparency = 1,
    Visible = false,
})

local function padBtn(label, pos, key)
    local b = new("TextButton", {
        Parent = Pad,
        Size = UDim2.new(0, 46, 0, 46),
        Position = pos,
        BackgroundColor3 = Color3.fromRGB(30, 30, 42),
        BackgroundTransparency = 0.2,
        Text = label,
        TextColor3 = TXT,
        Font = Enum.Font.GothamBold,
        TextSize = 20,
        BorderSizePixel = 0,
        AutoButtonColor = false,
    })
    new("UICorner", {Parent = b, CornerRadius = UDim.new(1, 0)})
    new("UIStroke", {Parent = b, Color = ACCENT, Thickness = 1, Transparency = 0.35})

    b.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            flyInput[key] = true
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    flyInput[key] = false
                end
            end)
        end
    end)
    b.MouseButton1Up:Connect(function() flyInput[key] = false end)
    b.MouseLeave:Connect(function() flyInput[key] = false end)
    return b
end

padBtn("^", UDim2.new(0, 52, 0, 0),   "up")
padBtn("v", UDim2.new(0, 52, 0, 104), "down")
padBtn("<", UDim2.new(0, 0, 0, 52),   "left")
padBtn(">", UDim2.new(0, 104, 0, 52), "right")

-- ============================================================
-- NOCLIP
-- ============================================================
local function setNoCollide(model, on)
    if not model then return end
    for _, part in next, model:GetDescendants() do
        if part:IsA("BasePart") then
            if part.CanCollide == on then part.CanCollide = not on end
        end
    end
end

local function applyNoclip()
    local char, root = getChar(), getRoot()
    if not char or not root then return end
    setNoCollide(char, true)

    if S.NoclipCarry then
        for _, plr in next, Players:GetPlayers() do
            if plr ~= LP and plr.Character then
                local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                if hrp and (hrp.Position - root.Position).Magnitude <= S.NoclipRadius then
                    setNoCollide(plr.Character, true)
                end
            end
        end
    end
end

-- ============================================================
-- INVISIBILITY
-- ============================================================
local invisCache = {}

local function setInvisible(on)
    local char = getChar()
    if not char then return end
    if on then
        invisCache = {}
        for _, d in next, char:GetDescendants() do
            if d:IsA("BasePart") then
                invisCache[d] = { d.Transparency, d.LocalTransparencyModifier }
                d.Transparency = 1
                d.LocalTransparencyModifier = 1
            elseif d:IsA("Decal") or d:IsA("Texture") then
                invisCache[d] = { d.Transparency }
                d.Transparency = 1
            end
        end
        S.Invisible = true
    else
        for obj, v in next, invisCache do
            if obj and obj.Parent then
                pcall(function()
                    if obj:IsA("BasePart") then
                        obj.Transparency = v[1]
                        obj.LocalTransparencyModifier = v[2]
                    else
                        obj.Transparency = v[1]
                    end
                end)
            end
        end
        invisCache = {}
        S.Invisible = false
    end
end

-- ============================================================
-- ESP  (Drawing API)
-- ============================================================
local hasDrawing = false
do
    local ok = pcall(function()
        local probe = Drawing.new("Line")
        probe:Remove()
    end)
    hasDrawing = ok
end

local ESP = {
    Enabled  = false,
    Nick     = true,
    Dist     = true,
    Health   = false,
    Box2D    = true,
    Box3D    = false,
    Corners  = false,
    Skeleton = true,
    Tracer   = false,
    Chams    = false,
    Flame    = false,
    MaxDist  = 600,
}

local CH = {
    box    = { 120, 90, 255 },
    nick   = { 255, 255, 255 },
    dist   = { 190, 190, 205 },
    skel   = { 0, 255, 170 },
    tracer = { 255, 70, 70 },
    hp     = { 0, 255, 90 },
    flame  = { 255, 120, 0 },
}

local function col(key)
    local c = CH[key]
    return Color3.fromRGB(c[1], c[2], c[3])
end

local espEntries = {}
local espVersion = 0
local function bumpESP() espVersion = espVersion + 1 end

local SKEL_R15 = {
    { "Head", "UpperTorso" },
    { "UpperTorso", "LowerTorso" },
    { "UpperTorso", "LeftUpperArm" },
    { "LeftUpperArm", "LeftLowerArm" },
    { "LeftLowerArm", "LeftHand" },
    { "UpperTorso", "RightUpperArm" },
    { "RightUpperArm", "RightLowerArm" },
    { "RightLowerArm", "RightHand" },
    { "LowerTorso", "LeftUpperLeg" },
    { "LeftUpperLeg", "LeftLowerLeg" },
    { "LeftLowerLeg", "LeftFoot" },
    { "LowerTorso", "RightUpperLeg" },
    { "RightUpperLeg", "RightLowerLeg" },
    { "RightLowerLeg", "RightFoot" },
}
local SKEL_R6 = {
    { "Head", "Torso" },
    { "Torso", "Left Arm" },
    { "Torso", "Right Arm" },
    { "Torso", "Left Leg" },
    { "Torso", "Right Leg" },
}

local function mkLine()
    local l = Drawing.new("Line")
    l.Thickness = 1
    l.Transparency = 1
    l.Visible = false
    return l
end

local function mkText(size)
    local t = Drawing.new("Text")
    t.Size = size
    t.Center = true
    t.Outline = true
    t.Visible = false
    return t
end

local function buildVisuals()
    local v = { all = {} }
    if not hasDrawing then return v end

    local function add(o)
        v.all[#v.all + 1] = o
        return o
    end

    if ESP.Box3D then
        v.box = {}
        for i = 1, 12 do v.box[i] = add(mkLine()) end
    elseif ESP.Box2D or ESP.Corners then
        v.box = {}
        for i = 1, 4 do v.box[i] = add(mkLine()) end
    end

    if ESP.Corners then
        v.corner = {}
        for i = 1, 8 do v.corner[i] = add(mkLine()) end
    end

    if ESP.Skeleton then
        v.skel = {}
        for i = 1, #SKEL_R15 do v.skel[i] = add(mkLine()) end
    end

    if ESP.Tracer then
        v.tracer = add(mkLine())
    end

    if ESP.Health then
        v.hpBg = add(mkLine())
        v.hp = add(mkLine())
    end

    if ESP.Nick then v.nick = add(mkText(14)) end
    if ESP.Dist then v.dist = add(mkText(12)) end

    return v
end

local function hideVisuals(v)
    for _, o in next, v.all do
        if o.Visible then o.Visible = false end
    end
end

local function dropVisuals(v)
    for _, o in next, v.all do
        pcall(function() o:Remove() end)
    end
    v.all = {}
end

local function dropEntry(e)
    if e.vis then dropVisuals(e.vis) end
    if e.hl then pcall(function() e.hl:Destroy() end) end
    if e.fire then pcall(function() e.fire:Destroy() end) end
end

local function destroyESP()
    for plr, e in next, espEntries do
        dropEntry(e)
        espEntries[plr] = nil
    end
    espEntries = {}
end

local function project(cam, p)
    local sp, onScreen = cam:WorldToViewportPoint(p)
    if sp.Z <= 0 then return nil end
    return Vector2.new(sp.X, sp.Y)
end

local function setLine(l, a, b, color, thickness)
    if not a or not b then
        if l.Visible then l.Visible = false end
        return
    end
    l.From = a
    l.To = b
    l.Color = color
    if thickness then l.Thickness = thickness end
    l.Visible = true
end

local function charBox(char, hum)
    local ok, cf, size = pcall(function()
        return char:GetBoundingBox()
    end)
    if ok and cf and size then
        if size.Y > 14 then
            size = Vector3.new(math.min(size.X, 6), 14, math.min(size.Z, 6))
            cf = CFrame.new(cf.Position)
        end
        return cf, size
    end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end
    return CFrame.new(hrp.Position), Vector3.new(4, 6, 4)
end

local function drawOne(plr, e, cam, myPos)
    local char = plr.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local head = char and char:FindFirstChild("Head")
    local v = e.vis

    if not (hum and hrp and head) or hum.Health <= 0 then
        hideVisuals(v)
        return
    end

    local dist = myPos and (hrp.Position - myPos).Magnitude or 0
    if dist > ESP.MaxDist then
        hideVisuals(v)
        return
    end

    local cf, size = charBox(char, hum)
    if not cf then hideVisuals(v) return end

    -- 8 corners
    local hx, hy, hz = size.X / 2, size.Y / 2, size.Z / 2
    local corners = {}
    local minX, minY, maxX, maxY
    for i = 1, 8 do
        local sx = (i % 2 == 1) and -hx or hx
        local sy = ((i <= 2) or (i >= 7)) and -hy or hy
        local sz = ((i % 4 <= 1)) and -hz or hz
        local p = (cf * CFrame.new(sx, sy, sz)).Position
        local sp = project(cam, p)
        corners[i] = sp
        if sp then
            minX = math.min(minX or sp.X, sp.X)
            maxX = math.max(maxX or sp.X, sp.X)
            minY = math.min(minY or sp.Y, sp.Y)
            maxY = math.max(maxY or sp.Y, sp.Y)
        end
    end

    -- box / corners
    if v.box then
        if ESP.Box3D then
            local edges = {
                { 1, 2 }, { 2, 4 }, { 4, 3 }, { 3, 1 },
                { 5, 6 }, { 6, 8 }, { 8, 7 }, { 7, 5 },
                { 1, 5 }, { 2, 6 }, { 3, 7 }, { 4, 8 },
            }
            for i, ed in next, edges do
                local a, b = corners[ed[1]], corners[ed[2]]
                setLine(v.box[i], a, b, col("box"), 1)
            end
        elseif minX then
            local tl = Vector2.new(minX, minY)
            local tr = Vector2.new(maxX, minY)
            local bl = Vector2.new(minX, maxY)
            local br = Vector2.new(maxX, maxY)
            setLine(v.box[1], tl, tr, col("box"), 1)
            setLine(v.box[2], tr, br, col("box"), 1)
            setLine(v.box[3], br, bl, col("box"), 1)
            setLine(v.box[4], bl, tl, col("box"), 1)
        end
    end

    if v.corner and minX then
        local w = maxX - minX
        local h = maxY - minY
        local cw = math.max(4, w * 0.22)
        local chh = math.max(4, h * 0.22)
        local pts = {
            Vector2.new(minX, minY), Vector2.new(maxX, minY),
            Vector2.new(maxX, maxY), Vector2.new(minX, maxY),
        }
        local idx = 1
        for _, p in next, pts do
            local sx = (p.X == minX) and 1 or -1
            local sy = (p.Y == minY) and 1 or -1
            setLine(v.corner[idx], p, Vector2.new(p.X + cw * sx, p.Y), col("box"), 2)
            idx = idx + 1
            setLine(v.corner[idx], p, Vector2.new(p.X, p.Y + chh * sy), col("box"), 2)
            idx = idx + 1
        end
    end

    -- skeleton
    if v.skel then
        local pairsList = char:FindFirstChild("UpperTorso") and SKEL_R15 or SKEL_R6
        for i, pr in next, pairsList do
            local a = char:FindFirstChild(pr[1])
            local b = char:FindFirstChild(pr[2])
            if a and b and v.skel[i] then
                setLine(v.skel[i], project(cam, a.Position), project(cam, b.Position), col("skel"), 1)
            elseif v.skel[i] and v.skel[i].Visible then
                v.skel[i].Visible = false
            end
        end
        for i = #pairsList + 1, #v.skel do
            if v.skel[i].Visible then v.skel[i].Visible = false end
        end
    end

    -- health bar
    if v.hp and minX then
        local frac = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
        local x = minX - 5
        local top = Vector2.new(x, minY)
        local bot = Vector2.new(x, maxY)
        local fill = Vector2.new(x, minY + (maxY - minY) * (1 - frac))
        setLine(v.hpBg, top, bot, Color3.fromRGB(20, 20, 20), 3)
        setLine(v.hp, fill, bot, col("hp"), 3)
    end

    -- tracer from bottom center of screen
    if v.tracer then
        local vp = cam.ViewportSize
        local from = Vector2.new(vp.X / 2, vp.Y)
        local target = project(cam, head.Position)
        setLine(v.tracer, from, target, col("tracer"), 1)
    end

    -- texts
    if v.nick then
        local p = project(cam, head.Position + Vector3.new(0, 1.4, 0))
        if p then
            v.nick.Text = plr.DisplayName ~= "" and plr.DisplayName or plr.Name
            v.nick.Position = p
            v.nick.Color = col("nick")
            v.nick.Visible = true
        else
            v.nick.Visible = false
        end
    end
    if v.dist then
        local p = project(cam, (cf * CFrame.new(0, -hy - 0.6, 0)).Position)
        if p then
            v.dist.Text = "[" .. math.floor(dist) .. "m]"
            v.dist.Position = p
            v.dist.Color = col("dist")
            v.dist.Visible = true
        else
            v.dist.Visible = false
        end
    end

    -- chams
    if ESP.Chams then
        if not e.hl or not e.hl.Parent then
            local h = Instance.new("Highlight")
            h.FillColor = col("box")
            h.FillTransparency = 0.65
            h.OutlineColor = col("box")
            h.OutlineTransparency = 0.1
            h.Adornee = char
            h.Parent = char
            e.hl = h
        end
        e.hl.Adornee = char
        e.hl.FillColor = col("box")
        e.hl.OutlineColor = col("box")
    elseif e.hl then
        pcall(function() e.hl:Destroy() end)
        e.hl = nil
    end

    -- flame
    if ESP.Flame then
        if not e.fire or not e.fire.Parent then
            local host = char:FindFirstChild("UpperTorso")
                or char:FindFirstChild("Torso")
                or char:FindFirstChild("HumanoidRootPart")
            if host then
                local f = Instance.new("Fire")
                f.Size = 8
                f.Heat = 12
                f.Color = col("flame")
                f.SecondaryColor = col("flame")
                f.Parent = host
                e.fire = f
            end
        end
        if e.fire then
            e.fire.Color = col("flame")
            e.fire.SecondaryColor = col("flame")
        end
    elseif e.fire then
        pcall(function() e.fire:Destroy() end)
        e.fire = nil
    end
end

local function espUpdate()
    if not ESP.Enabled then
        destroyESP()
        return
    end
    if not hasDrawing then return end

    local cam = workspace.CurrentCamera
    if not cam then return end
    local myRoot = getRoot()
    local myPos = myRoot and myRoot.Position

    for plr in next, espEntries do
        if not plr.Parent or not plr.Character then
            dropEntry(espEntries[plr])
            espEntries[plr] = nil
        end
    end

    for _, plr in next, Players:GetPlayers() do
        if plr ~= LP then
            local char = plr.Character
            local e = espEntries[plr]
            if char then
                if not e then
                    e = { vis = buildVisuals(), ver = espVersion }
                    espEntries[plr] = e
                elseif e.ver ~= espVersion then
                    dropVisuals(e.vis)
                    e.vis = buildVisuals()
                    e.ver = espVersion
                end
                drawOne(plr, e, cam, myPos)
            elseif e then
                dropEntry(e)
                espEntries[plr] = nil
            end
        end
    end
end

-- ============================================================
-- VEHICLE
-- ============================================================
local function getVehicle()
    local hum = getHum()
    local seat = hum and hum.SeatPart
    if not seat then return nil end

    local node = seat
    local fallback
    for _ = 1, 5 do
        node = node.Parent
        if not node or node == workspace then break end
        if node:IsA("Model") then
            local parts = 0
            for _, d in next, node:GetDescendants() do
                if d:IsA("BasePart") then parts = parts + 1 end
            end
            if parts >= 2 and parts <= 300 then
                if node.PrimaryPart then return node, seat end
                fallback = fallback or node
            end
        end
    end
    return fallback, seat
end

local function vehicleBase(model, seat)
    if model and model.PrimaryPart then return model.PrimaryPart end
    if seat and seat:IsA("BasePart") then return seat end
    if model then
        for _, d in next, model:GetDescendants() do
            if d:IsA("BasePart") then return d end
        end
    end
    return nil
end

local carMovers = {}
local function clearCarMovers()
    for _, o in next, carMovers do pcall(function() o:Destroy() end) end
    carMovers = {}
end

-- ============================================================
-- TELEPORT
-- ============================================================
local waypoints = {}

local function tpTo(cf)
    local root = getRoot()
    if root and cf then root.CFrame = cf end
end

local function aimPosition()
    local cam = workspace.CurrentCamera
    local ray = cam:ViewportPointToRay(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { getChar() }
    local hit = workspace:Raycast(ray.Origin, ray.Direction * 600, params)
    return hit and (hit.Position + Vector3.new(0, 3.5, 0)) or (ray.Origin + ray.Direction * 30)
end

-- ============================================================
-- PAGES
-- ============================================================
local pPlayer = makeTab("player")
local pFly    = makeTab("fly")
local pCar    = makeTab("car")
local pVisual = makeTab("esp")
local pTp     = makeTab("tp")
local pTroll  = makeTab("troll")

-- PLAYER
section(pPlayer, "movement")
slider(pPlayer, "walkspeed", 16, 400, 16, function(v) S.WalkSpeed = v end)
slider(pPlayer, "jumppower", 50, 600, 50, function(v) S.JumpPower = v end)
toggle(pPlayer, "infinite jump", false, function(v) S.InfJump = v end)

section(pPlayer, "noclip")
toggle(pPlayer, "noclip paredes", false, function(v) S.Noclip = v end)
toggle(pPlayer, "noclip nos carregados", false, function(v) S.NoclipCarry = v end)
slider(pPlayer, "noclip alcance", 2, 20, 6, function(v) S.NoclipRadius = v end)

section(pPlayer, "stealth")
toggle(pPlayer, "invisible", false, function(v) setInvisible(v) end)

section(pPlayer, "protection")
toggle(pPlayer, "anti-fling", false, function(v) S.AntiFling = v end)
toggle(pPlayer, "anti-void", false, function(v) S.AntiVoid = v end)
toggle(pPlayer, "auto-afk", false, function(v) S.AutoAfk = v end)

-- FLY
section(pFly, "voar")
toggle(pFly, "fly", false, function(v)
    S.Fly = v
    Pad.Visible = v
    if v then
        showMenu(false)
    else
        flyInput.up, flyInput.down, flyInput.left, flyInput.right = false, false, false, false
    end
end)
slider(pFly, "velocidade", 10, 300, 60, function(v) S.FlySpeed = v end)
section(pFly, "controle")
hint(pFly, "pad aparece na tela quando o fly liga.\n^ sobe  v desce  < > strafe\nanalogico = frente/tras\ntoca no B pra voltar ao menu")

-- CAR
section(pCar, "speed")
toggle(pCar, "super speed", false, function(v) S.CarSpeed = v end)
slider(pCar, "speed value", 50, 600, 200, function(v) S.CarSpeedVal = v end)

section(pCar, "physics")
toggle(pCar, "car noclip", false, function(v) S.CarNoclip = v end)
toggle(pCar, "car float", false, function(v) S.CarFloat = v end)
toggle(pCar, "car no gravity", false, function(v) S.CarNoGrav = v end)
toggle(pCar, "car fly", false, function(v) S.CarFly = v end)
slider(pCar, "car fly speed", 1, 20, 5, function(v) S.CarFlySpeed = v end)
button(pCar, "reset car physics", function()
    S.CarSpeed, S.CarNoclip, S.CarFloat = false, false, false
    S.CarFly, S.CarNoGrav = false, false
    clearCarMovers()
    local model = getVehicle()
    if model then
        for _, d in next, model:GetDescendants() do
            if d:IsA("BasePart") then d.CanCollide = true end
        end
    end
end)
hint(pCar, "precisa estar sentado no carro.")

-- ESP PAGE
section(pVisual, "geral")
toggle(pVisual, "esp ligado", false, function(v)
    ESP.Enabled = v
    if not v then destroyESP() end
end)

if not hasDrawing then
    hint(pVisual, "executor sem Drawing API. box/skeleton/linha nao vao aparecer.\nchams e flame ainda funcionam.")
end

section(pVisual, "elementos")
toggle(pVisual, "nick", true, function(v) ESP.Nick = v bumpESP() end)
toggle(pVisual, "distancia", true, function(v) ESP.Dist = v bumpESP() end)
toggle(pVisual, "barra de vida", false, function(v) ESP.Health = v bumpESP() end)
toggle(pVisual, "box 2d", true, function(v) ESP.Box2D = v bumpESP() end)
toggle(pVisual, "box 3d", false, function(v) ESP.Box3D = v bumpESP() end)
toggle(pVisual, "bordas L", false, function(v) ESP.Corners = v bumpESP() end)
toggle(pVisual, "esqueleto", true, function(v) ESP.Skeleton = v bumpESP() end)
toggle(pVisual, "linha (tracer)", false, function(v) ESP.Tracer = v bumpESP() end)
toggle(pVisual, "chams (contorno)", false, function(v) ESP.Chams = v bumpESP() end)
toggle(pVisual, "flame (fogo)", false, function(v) ESP.Flame = v bumpESP() end)

section(pVisual, "alcance")
slider(pVisual, "distancia maxima", 50, 2000, 600, function(v) ESP.MaxDist = v end)

section(pVisual, "cores")

local function colorPicker(label, key)
    local row = new("Frame", {
        Parent = pVisual, Size = UDim2.new(1, 0, 0, 26),
        BackgroundColor3 = PANEL, BorderSizePixel = 0,
    })
    new("UICorner", { Parent = row, CornerRadius = UDim.new(0, 6) })
    new("TextLabel", {
        Parent = row, Size = UDim2.new(1, -46, 1, 0), Position = UDim2.new(0, 10, 0, 0),
        BackgroundTransparency = 1, Text = label, TextColor3 = TXT,
        TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.Gotham, TextSize = 11,
    })
    local sw = new("Frame", {
        Parent = row, Size = UDim2.new(0, 26, 0, 14),
        Position = UDim2.new(1, -34, 0.5, -7),
        BackgroundColor3 = col(key), BorderSizePixel = 0,
    })
    new("UICorner", { Parent = sw, CornerRadius = UDim.new(0, 3) })

    local function refresh() sw.BackgroundColor3 = col(key) end
    local function setch(i)
        return function(v)
            local n = math.floor(v)
            if CH[key][i] ~= n then
                CH[key][i] = n
                refresh()
                bumpESP()
            end
        end
    end
    slider(pVisual, "  R", 0, 255, CH[key][1], setch(1))
    slider(pVisual, "  G", 0, 255, CH[key][2], setch(2))
    slider(pVisual, "  B", 0, 255, CH[key][3], setch(3))
end

colorPicker("cor da box", "box")
colorPicker("cor do nick", "nick")
colorPicker("cor da distancia", "dist")
colorPicker("cor do esqueleto", "skel")
colorPicker("cor do tracer", "tracer")
colorPicker("cor da vida", "hp")
colorPicker("cor do flame", "flame")

section(pVisual, "mundo")
toggle(pVisual, "fullbright", false, function(v)
    if v then
        S._oldBr, S._oldAm, S._oldOut = Lighting.Brightness, Lighting.Ambient, Lighting.OutdoorAmbient
        Lighting.Brightness = 3
        Lighting.Ambient = Color3.fromRGB(200, 200, 200)
        Lighting.OutdoorAmbient = Color3.fromRGB(200, 200, 200)
    elseif S._oldBr then
        Lighting.Brightness = S._oldBr
        Lighting.Ambient = S._oldAm
        Lighting.OutdoorAmbient = S._oldOut
    end
end)

-- TP
section(pTp, "players")
local tpList
local function buildTpList(parent)
    if tpList then tpList:Destroy() end
    tpList = new("Frame", { Parent = parent, Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1 })
    new("UIListLayout", { Parent = tpList, Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder })

    local sorted = {}
    for _, p in next, Players:GetPlayers() do
        if p ~= LP then table.insert(sorted, p) end
    end
    table.sort(sorted, function(a, b) return a.Name:lower() < b.Name:lower() end)

    local i = 0
    for _, p in next, sorted do
        i = i + 1
        local row = new("TextButton", {
            Parent = tpList, Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = PANEL,
            Text = "  " .. p.Name .. "   >", TextColor3 = TXT,
            TextXAlignment = Enum.TextXAlignment.Left,
            Font = Enum.Font.Gotham, TextSize = 11, BorderSizePixel = 0,
        })
        new("UICorner", { Parent = row, CornerRadius = UDim.new(0, 5) })
        row.MouseButton1Click:Connect(function()
            local tRoot = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
            if tRoot then tpTo(tRoot.CFrame * CFrame.new(0, 0, 3)) end
        end)
    end
    tpList.Size = UDim2.new(1, 0, 0, i * 31)
end
button(pTp, "load / refresh player list", function() buildTpList(pTp) end)

section(pTp, "position")
button(pTp, "teleport to aim (camera)", function() tpTo(CFrame.new(aimPosition())) end)
button(pTp, "save waypoint here", function()
    local root = getRoot()
    if root then
        table.insert(waypoints, root.CFrame)
        if #waypoints > 6 then table.remove(waypoints, 1) end
    end
end)
button(pTp, "teleport to last waypoint", function()
    if waypoints[#waypoints] then tpTo(waypoints[#waypoints]) end
end)
button(pTp, "clear waypoints", function() waypoints = {} end)

-- ============================================================
-- TROLL / ACOES
-- ============================================================
local unpackFn = table.unpack or unpack

local selected = nil
local trollRows = {}

local selLbl = new("TextLabel", {
    Parent = pTroll, Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1,
    Text = "alvo: nenhum", TextColor3 = MUTED,
    TextXAlignment = Enum.TextXAlignment.Left,
    Font = Enum.Font.GothamBold, TextSize = 11, ZIndex = 5,
})

local statusLbl = new("TextLabel", {
    Parent = pTroll, Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = PANEL,
    BorderSizePixel = 0, Text = "> pronto", TextColor3 = ACCENT,
    TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center,
    Font = Enum.Font.Code, TextSize = 9, TextWrapped = true, ZIndex = 5,
})
corner(statusLbl, 6)
new("UIPadding", { Parent = statusLbl, PaddingLeft = UDim.new(0, 8) })

local function setStatus(msg)
    statusLbl.Text = "> " .. msg
end

local function paintRows()
    for plr, row in next, trollRows do
        if row and row.Parent then
            if plr == selected then
                row.BackgroundColor3 = ACCENT
                row.TextColor3 = Color3.fromRGB(255, 255, 255)
            else
                row.BackgroundColor3 = PANEL
                row.TextColor3 = TXT
            end
        end
    end
end

local function selectPlayer(plr)
    selected = (selected == plr) and nil or plr
    selLbl.Text = selected and ("alvo: " .. selected.Name) or "alvo: nenhum"
    paintRows()
end

section(pTroll, "selecionar player")

local listFrame
local function buildTrollList()
    if listFrame then listFrame:Destroy() end
    trollRows = {}
    listFrame = new("Frame", { Parent = pTroll, Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1, ZIndex = 5 })
    new("UIListLayout", { Parent = listFrame, Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder })

    local sorted = {}
    for _, p in next, Players:GetPlayers() do
        if p ~= LP then table.insert(sorted, p) end
    end
    table.sort(sorted, function(a, b) return a.Name:lower() < b.Name:lower() end)

    local i = 0
    for _, p in next, sorted do
        i = i + 1
        local row = new("TextButton", {
            Parent = listFrame, Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = PANEL,
            Text = "  " .. p.Name, TextColor3 = TXT,
            TextXAlignment = Enum.TextXAlignment.Left,
            Font = Enum.Font.Gotham, TextSize = 11, BorderSizePixel = 0, ZIndex = 5,
        })
        corner(row, 6)
        row.MouseButton1Click:Connect(function() selectPlayer(p) end)
        trollRows[p] = row
    end
    listFrame.Size = UDim2.new(1, 0, 0, i * 31)
    paintRows()
    setStatus(#sorted .. " players na lista")
end

button(pTroll, "carregar / atualizar lista", buildTrollList)

local function tgtRoot()
    if not selected or not selected.Parent then return nil end
    local c = selected.Character
    return c, c and c:FindFirstChild("HumanoidRootPart")
end

section(pTroll, "acoes")

local gridTroll = new("Frame", { Parent = pTroll, Size = UDim2.new(1, 0, 0, 150), BackgroundTransparency = 1, ZIndex = 5 })
new("UIGridLayout", {
    Parent = gridTroll,
    CellSize = UDim2.new(0, 128, 0, 30),
    CellPadding = UDim2.new(0, 4, 0, 4),
    SortOrder = Enum.SortOrder.LayoutOrder,
})

local function actBtn(label, fn)
    local b = new("TextButton", {
        Parent = gridTroll, BackgroundColor3 = PANEL2, Text = label, TextColor3 = TXT,
        Font = Enum.Font.GothamMedium, TextSize = 10, BorderSizePixel = 0,
        AutoButtonColor = false, ZIndex = 5,
    })
    corner(b, 7)
    new("UIStroke", { Parent = b, Color = ACCENT, Thickness = 1, Transparency = 0.7 })
    b.MouseButton1Click:Connect(function()
        if not selected then setStatus("seleciona um player primeiro") return end
        local ok, err = pcall(fn)
        if not ok then setStatus("erro: " .. tostring(err)) end
    end)
    return b
end

actBtn("tp pra ele", function()
    local _, tr = tgtRoot()
    if not tr then setStatus("tp: alvo sem root") return end
    tpTo(tr.CFrame * CFrame.new(0, 0, 3))
    setStatus("tp: fui pro " .. selected.Name)
end)

actBtn("seguir", function()
    S.FollowTarget = selected
    S.OrbitTarget = nil
    setStatus("seguindo " .. selected.Name)
end)

actBtn("orbitar", function()
    S.OrbitTarget = selected
    S.FollowTarget = nil
    setStatus("orbitando " .. selected.Name)
end)

actBtn("parar de seguir", function()
    S.FollowTarget = nil
    S.OrbitTarget = nil
    setStatus("parei")
end)

actBtn("fling (ram)", function()
    local _, tr = tgtRoot()
    local myRoot = rootOf(LP)
    local myChar = getChar()
    if not (tr and myRoot) then setStatus("fling: sem root") return end

    for _, d in next, myChar:GetDescendants() do
        if d:IsA("BasePart") then d.CanCollide = true end
    end

    myRoot.CFrame = tr.CFrame * CFrame.new(0, 0, 0.6)
    for _ = 1, 25 do
        myRoot.AssemblyAngularVelocity = Vector3.new(5e4, 5e4, 5e4)
        myRoot.AssemblyLinearVelocity = Vector3.new(
            math.random(-60, 60), 12, math.random(-60, 60)
        )
        RunService.Heartbeat:Wait()
    end
    myRoot.AssemblyAngularVelocity = Vector3.zero
    setStatus("fling: ram aplicado em " .. selected.Name)
end)

actBtn("jogar pro alto", function()
    local _, tr = tgtRoot()
    local myRoot = rootOf(LP)
    local myChar = getChar()
    if not (tr and myRoot) then setStatus("alto: sem root") return end
    for _, d in next, myChar:GetDescendants() do
        if d:IsA("BasePart") then d.CanCollide = true end
    end
    myRoot.CFrame = tr.CFrame * CFrame.new(0, -3.4, 0)
    for _ = 1, 18 do
        myRoot.AssemblyAngularVelocity = Vector3.new(4e4, 4e4, 4e4)
        myRoot.AssemblyLinearVelocity = Vector3.new(0, 90, 0)
        RunService.Heartbeat:Wait()
    end
    myRoot.AssemblyAngularVelocity = Vector3.zero
    setStatus("alto: impulso aplicado")
end)

actBtn("fling aura", function()
    local myRoot = rootOf(LP)
    if not myRoot then return end
    local targets = {}
    for _, plr in next, Players:GetPlayers() do
        if plr ~= LP then
            local tr = rootOf(plr)
            if tr and (tr.Position - myRoot.Position).Magnitude <= S.AuraRadius then
                table.insert(targets, tr)
            end
        end
    end
    for _, tr in next, targets do
        myRoot.CFrame = tr.CFrame * CFrame.new(0, 0, 1.0)
        for _ = 1, 8 do
            myRoot.AssemblyAngularVelocity = Vector3.new(5e4, 5e4, 5e4)
            RunService.Heartbeat:Wait()
        end
        myRoot.AssemblyAngularVelocity = Vector3.zero
    end
    setStatus("aura: " .. #targets .. " players no raio")
end)

actBtn("copiar aparencia", function()
    local myChar = getChar()
    local tChar = selected and selected.Character
    local myHum = getHum()
    local tHum = tChar and tChar:FindFirstChildOfClass("Humanoid")
    if not (myChar and tChar and myHum and tHum) then
        setStatus("aparencia: faltou char/humanoid")
        return
    end

    local ok = false
    pcall(function()
        local desc = tHum:GetAppliedDescription()
        myHum:ApplyDescription(desc)
        ok = true
    end)

    if not ok then
        pcall(function()
            for _, cls in next, { "Shirt", "Pants" } do
                local src = tChar:FindFirstChildOfClass(cls)
                local dst = myChar:FindFirstChildOfClass(cls)
                if src then
                    if not dst then
                        dst = Instance.new(cls)
                        dst.Parent = myChar
                    end
                    if cls == "Shirt" then
                        dst.ShirtTemplate = src.ShirtTemplate
                    else
                        dst.PantsTemplate = src.PantsTemplate
                    end
                end
            end
            local srcBC = tChar:FindFirstChildOfClass("BodyColors")
            local dstBC = myChar:FindFirstChildOfClass("BodyColors")
            if srcBC and dstBC then
                for _, p in next, {
                    "HeadColor", "TorsoColor", "LeftArmColor",
                    "RightArmColor", "LeftLegColor", "RightLegColor",
                } do
                    dstBC[p] = srcBC[p]
                end
            end
            for _, d in next, tChar:GetDescendants() do
                if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then
                    local mine = myChar:FindFirstChild(d.Name)
                    if mine and mine:IsA("BasePart") then mine.Color = d.Color end
                end
            end
        end)
    end
    setStatus(ok and "aparencia: description aplicada" or "aparencia: fallback roupa/cor")
end)

section(pTroll, "carregar player")

local gridCarry = new("Frame", { Parent = pTroll, Size = UDim2.new(1, 0, 0, 38), BackgroundTransparency = 1, ZIndex = 5 })
new("UIGridLayout", {
    Parent = gridCarry,
    CellSize = UDim2.new(0, 128, 0, 30),
    CellPadding = UDim2.new(0, 4, 0, 4),
    SortOrder = Enum.SortOrder.LayoutOrder,
})

local function carryBtn(label, fn)
    local b = new("TextButton", {
        Parent = gridCarry, BackgroundColor3 = PANEL2, Text = label, TextColor3 = TXT,
        Font = Enum.Font.GothamMedium, TextSize = 10, BorderSizePixel = 0,
        AutoButtonColor = false, ZIndex = 5,
    })
    corner(b, 7)
    new("UIStroke", { Parent = b, Color = ACCENT2, Thickness = 1, Transparency = 0.6 })
    b.MouseButton1Click:Connect(function()
        local ok, err = pcall(fn)
        if not ok then setStatus("erro: " .. tostring(err)) end
    end)
    return b
end

local CARRY_WORDS   = { "carry", "pick", "grab", "hold", "lift", "pickup", "piggy" }
local RELEASE_WORDS = { "drop", "release", "putdown", "letgo", "throw", "uncarry" }

local function nameHas(name, words)
    local n = name:lower()
    for _, w in next, words do
        if n:find(w, 1, true) then return true end
    end
    return false
end

local carryTarget = nil
local carryAcc = 0

local function firePrompt(p)
    if not p then return false end
    pcall(function() p:InputHoldBegin() end)
    task.wait(0.12)
    pcall(function() p:InputHoldEnd() end)
    return true
end

local function findPrompt(char, words)
    if not char then return nil end
    for _, d in next, char:GetDescendants() do
        if d:IsA("ProximityPrompt") and nameHas(d.Name, words) then
            return d
        end
    end
    return nil
end

local remoteCache = nil
local function carryRemotes()
    if remoteCache then return remoteCache end
    remoteCache = {}
    for _, d in next, game:GetDescendants() do
        if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then
            if nameHas(d.Name, CARRY_WORDS) or nameHas(d.Name, RELEASE_WORDS) then
                table.insert(remoteCache, d)
            end
        end
    end
    return remoteCache
end

local function isCarrying(plr)
    local myChar = getChar()
    local tChar = plr and plr.Character
    if not (myChar and tChar) then return false end
    for _, d in next, myChar:GetDescendants() do
        if d:IsA("Weld") or d:IsA("WeldConstraint") or d:IsA("Motor6D") then
            local a, b = d.Part0, d.Part1
            if a and b then
                if a:FindFirstAncestorOfClass("Model") == tChar
                or b:FindFirstAncestorOfClass("Model") == tChar then
                    return true
                end
            end
        end
    end
    return false
end

-- captura do remote real (feita uma vez, vale pra sempre)
local function getCapture()
    return genv().BrookCapture
end

local function remapArg(a, plr)
    if typeof(a) == "Instance" then
        if a:IsA("Player") then return plr end
        if a:IsA("Model") and a:FindFirstChildOfClass("Humanoid") then
            return plr.Character
        end
        if a:IsA("BasePart") then
            local model = a:FindFirstAncestorOfClass("Model")
            if model and model:FindFirstChildOfClass("Humanoid") then
                local c = plr.Character
                return c and (c:FindFirstChild(a.Name) or c) or a
            end
        end
        return a
    end
    return a
end

local function replayCapture(plr)
    local cap = getCapture()
    if not cap or not cap.remote or not cap.remote.Parent then return false end
    local out = {}
    for i, a in next, cap.args do out[i] = remapArg(a, plr) end
    pcall(function()
        if cap.remote:IsA("RemoteEvent") then
            cap.remote:FireServer(unpackFn(out))
        else
            cap.remote:InvokeServer(unpackFn(out))
        end
    end)
    return true
end

local function fireCarryRemotes(plr)
    local n = 0
    for _, r in next, carryRemotes() do
        n = n + 1
        pcall(function()
            if r:IsA("RemoteEvent") then
                r:FireServer(plr)
                r:FireServer(plr.Character)
                r:FireServer(plr.Character and plr.Character.HumanoidRootPart)
            else
                r:InvokeServer(plr)
            end
        end)
    end
    return n
end

local function attemptCarry(plr)
    local myRoot = rootOf(LP)
    local tr = rootOf(plr)
    if not (myRoot and tr) then
        setStatus("carry: alvo sem root")
        return
    end

    if (myRoot.Position - tr.Position).Magnitude > 7 then
        myRoot.CFrame = tr.CFrame * CFrame.new(0, 0, 1.8)
        RunService.Heartbeat:Wait()
    end

    local p = findPrompt(plr.Character, CARRY_WORDS)
    if p then
        firePrompt(p)
        setStatus("carry: prompt '" .. p.Name .. "' disparado")
        return
    end

    if replayCapture(plr) then
        setStatus("carry: replay do remote capturado")
        return
    end

    local n = fireCarryRemotes(plr)
    setStatus("carry: sem prompt, " .. n .. " remotes tentados")
end

local function releaseCarry()
    local target = carryTarget
    carryTarget = nil
    local p = findPrompt(getChar(), RELEASE_WORDS)
    if p then firePrompt(p) end
    local cap = getCapture()
    if cap and cap.release then
        pcall(function() cap.release:FireServer(target) end)
    end
    for _, r in next, carryRemotes() do
        pcall(function()
            if r:IsA("RemoteEvent") then
                r:FireServer(target)
                r:FireServer()
            end
        end)
    end
    setStatus("carry: soltei")
end

carryBtn("CARREGAR", function()
    if not selected then setStatus("seleciona um player") return end
    carryTarget = selected
    attemptCarry(selected)
end)

carryBtn("SOLTAR", function()
    releaseCarry()
end)

section(pTroll, "captura de remote")
hint(pTroll, "1. liga o sniffer\n2. pega alguem no colo na mao, do jeito normal\n3. toca CAPTURAR\n4. agora o CARREGAR usa esse remote em qualquer player")

local gridCap = new("Frame", { Parent = pTroll, Size = UDim2.new(1, 0, 0, 68), BackgroundTransparency = 1, ZIndex = 5 })
new("UIGridLayout", {
    Parent = gridCap,
    CellSize = UDim2.new(0, 128, 0, 30),
    CellPadding = UDim2.new(0, 4, 0, 4),
    SortOrder = Enum.SortOrder.LayoutOrder,
})

local function capBtn(label, fn)
    local b = new("TextButton", {
        Parent = gridCap, BackgroundColor3 = PANEL2, Text = label, TextColor3 = TXT,
        Font = Enum.Font.GothamMedium, TextSize = 10, BorderSizePixel = 0,
        AutoButtonColor = false, ZIndex = 5,
    })
    corner(b, 7)
    new("UIStroke", { Parent = b, Color = ACCENT, Thickness = 1, Transparency = 0.6 })
    b.MouseButton1Click:Connect(fn)
    return b
end

capBtn("CAPTURAR", function()
    local lc = genv().BrookLastRemote
    if not lc or not lc.remote then
        setStatus("captura: nada no log ainda")
        return
    end
    genv().BrookCapture = { remote = lc.remote, args = lc.args }
    setStatus("capturado: " .. lc.remote.Name)
end)

capBtn("replay no alvo", function()
    if not selected then setStatus("seleciona um player") return end
    if replayCapture(selected) then
        setStatus("replay enviado")
    else
        setStatus("captura: nada salvo")
    end
end)

capBtn("limpar captura", function()
    genv().BrookCapture = nil
    setStatus("captura limpa")
end)

section(pTroll, "self")

local gridSelf = new("Frame", { Parent = pTroll, Size = UDim2.new(1, 0, 0, 110), BackgroundTransparency = 1, ZIndex = 5 })
new("UIGridLayout", {
    Parent = gridSelf,
    CellSize = UDim2.new(0, 128, 0, 30),
    CellPadding = UDim2.new(0, 4, 0, 4),
    SortOrder = Enum.SortOrder.LayoutOrder,
})

local function selfBtn(label, fn)
    local b = new("TextButton", {
        Parent = gridSelf, BackgroundColor3 = PANEL2, Text = label, TextColor3 = TXT,
        Font = Enum.Font.GothamMedium, TextSize = 10, BorderSizePixel = 0,
        AutoButtonColor = false, ZIndex = 5,
    })
    corner(b, 7)
    new("UIStroke", { Parent = b, Color = ACCENT, Thickness = 1, Transparency = 0.6 })
    b.MouseButton1Click:Connect(fn)
    return b
end

local ghostCache = {}

local function applyGhost()
    local char = getChar()
    if not char then return end
    for _, d in next, char:GetDescendants() do
        if d:IsA("BasePart") then
            if ghostCache[d] == nil and d.Transparency ~= 1 then ghostCache[d] = d.Transparency end
            if d.Transparency ~= 1 then d.Transparency = 1 end
            d.LocalTransparencyModifier = 1
        elseif d:IsA("Decal") or d:IsA("Texture") then
            if ghostCache[d] == nil then ghostCache[d] = d.Transparency end
            if d.Transparency ~= 1 then d.Transparency = 1 end
        elseif d:IsA("Highlight") then
            d:Destroy()
        end
    end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        if hum.NameDisplayDistance ~= 0 then hum.NameDisplayDistance = 0 end
        if hum.HealthDisplayDistance ~= 0 then hum.HealthDisplayDistance = 0 end
    end
end

local function clearGhost()
    for obj, t in next, ghostCache do
        if typeof(obj) == "Instance" and obj.Parent then
            pcall(function() obj.Transparency = t end)
        end
    end
    ghostCache = {}
    local hum = getHum()
    if hum then
        hum.NameDisplayDistance = S._nd or 100
        hum.HealthDisplayDistance = S._hd or 100
    end
end

selfBtn("ghost ON", function()
    local hum = getHum()
    if hum then S._nd, S._hd = hum.NameDisplayDistance, hum.HealthDisplayDistance end
    ghostCache = {}
    S.Ghost = true
    setStatus("ghost ligado")
end)

selfBtn("ghost OFF", function()
    S.Ghost = false
    clearGhost()
    setStatus("ghost desligado")
end)

selfBtn("spectate", function()
    if not selected then setStatus("seleciona um player") return end
    local tHum = selected.Character and selected.Character:FindFirstChildOfClass("Humanoid")
    if tHum then
        workspace.CurrentCamera.CameraSubject = tHum
        workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
        setStatus("camera em " .. selected.Name)
    else
        setStatus("spectate: alvo sem humanoid")
    end
end)

selfBtn("camera voltar", function()
    local myHum = getHum()
    if myHum then workspace.CurrentCamera.CameraSubject = myHum end
    setStatus("camera de volta")
end)

section(pTroll, "ajuste")
slider(pTroll, "aura alcance", 5, 100, 25, function(v) S.AuraRadius = v end)

section(pTroll, "sniffer de remote")

local logLbl = new("TextLabel", {
    Parent = pTroll, Size = UDim2.new(1, 0, 0, 120), BackgroundColor3 = PANEL,
    BorderSizePixel = 0, Text = "(vazio)", TextColor3 = MUTED,
    TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
    Font = Enum.Font.Code, TextSize = 9, TextWrapped = true, ZIndex = 5,
})
corner(logLbl, 6)
new("UIPadding", { Parent = logLbl, PaddingLeft = UDim.new(0, 6), PaddingTop = UDim.new(0, 4) })

local remoteLog = {}
local snifferOn = false
local logAcc = 0

local gridSnif = new("Frame", { Parent = pTroll, Size = UDim2.new(1, 0, 0, 68), BackgroundTransparency = 1, ZIndex = 5 })
new("UIGridLayout", {
    Parent = gridSnif,
    CellSize = UDim2.new(0, 128, 0, 30),
    CellPadding = UDim2.new(0, 4, 0, 4),
    SortOrder = Enum.SortOrder.LayoutOrder,
})

local function snifBtn(label, fn)
    local b = new("TextButton", {
        Parent = gridSnif, BackgroundColor3 = PANEL2, Text = label, TextColor3 = TXT,
        Font = Enum.Font.GothamMedium, TextSize = 10, BorderSizePixel = 0,
        AutoButtonColor = false, ZIndex = 5,
    })
    corner(b, 7)
    new("UIStroke", { Parent = b, Color = ACCENT2, Thickness = 1, Transparency = 0.6 })
    b.MouseButton1Click:Connect(fn)
    return b
end

local function renderLog()
    if #remoteLog == 0 then
        logLbl.Text = "(vazio)"
        return
    end
    local out = {}
    for i = 1, math.min(#remoteLog, 10) do
        out[i] = remoteLog[i]
    end
    logLbl.Text = table.concat(out, "\n")
end

snifBtn("sniffer ON", function()
    snifferOn = true
    setStatus("sniffer ligado")
end)
snifBtn("sniffer OFF", function()
    snifferOn = false
    setStatus("sniffer desligado")
end)
snifBtn("limpar log", function()
    remoteLog = {}
    logLbl.Text = "(vazio)"
end)
snifBtn("reset remotes", function()
    remoteCache = nil
    setStatus("cache de remotes limpo")
end)

local snifferReady = false
do
    pcall(function()
        local hookMM = hookmetamethod
        local getNamecall = getnamecallmethod
        if typeof(hookMM) ~= "function" or typeof(getNamecall) ~= "function" then return end

        local old
        old = hookMM(game, "__namecall", function(self, ...)
            local method = getNamecall()
            if snifferOn and (method == "FireServer" or method == "InvokeServer") then
                local args = { ... }
                genv().BrookLastRemote = { remote = self, args = args }

                local shown = {}
                for i = 1, math.min(#args, 2) do
                    shown[i] = tostring(args[i])
                end
                table.insert(remoteLog, 1,
                    self.Name .. " " .. table.concat(shown, ", "))
                if #remoteLog > 24 then table.remove(remoteLog) end
            end
            return old(self, ...)
        end)
        snifferReady = true
    end)
end

hint(pTroll, snifferReady
    and "sniffer pronto (hook __namecall)."
    or "executor sem hookmetamethod — sniffer indisponivel.")


-- ============================================================
-- INPUT
-- ============================================================
track(UserInputService.JumpRequest:Connect(function()
    if S.InfJump then
        local hum = getHum()
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end))

track(LP.Idled:Connect(function()
    if not S.AutoAfk then return end
    VirtualUser:CaptureController()
    VirtualUser:ClickButton2(Vector2.new())
end))

-- ============================================================
-- MAIN LOOP
-- ============================================================
local spawnFrame = nil
local flyVel = nil
local carVel, carForce = nil, nil
local lastCarBase = nil
local orbitAngle = 0

local function onChar(char)
    local hum  = char:WaitForChild("Humanoid")
    local root = char:WaitForChild("HumanoidRootPart")
    spawnFrame = root.CFrame
    if flyVel then flyVel:Destroy() flyVel = nil end
    invisCache = {}
    S.Invisible = false
    hum.Died:Connect(function()
        destroyESP()
        invisCache = {}
    end)
end

if LP.Character then onChar(LP.Character) end
track(LP.CharacterAdded:Connect(onChar))

track(RunService.Heartbeat:Connect(function(dt)
    local char = getChar()
    local hum  = getHum()
    local root = getRoot()
    if not (char and hum and root) then return end

    hum.UseJumpPower = true
    if hum.WalkSpeed ~= S.WalkSpeed then hum.WalkSpeed = S.WalkSpeed end
    if hum.JumpPower ~= S.JumpPower then hum.JumpPower = S.JumpPower end

    if S.Noclip then applyNoclip() end
    if S.Ghost then applyGhost() end

    if snifferOn then
        logAcc = logAcc + dt
        if logAcc >= 0.5 then
            logAcc = 0
            pcall(renderLog)
        end
    end

    -- carry: re-grab se escapou
    if carryTarget then
        carryAcc = carryAcc + dt
        if carryAcc >= 0.5 then
            carryAcc = 0
            if not isCarrying(carryTarget) then attemptCarry(carryTarget) end
        end
    end

    -- fly
    if S.Fly then
        if not flyVel then
            flyVel = Instance.new("BodyVelocity")
            flyVel.Name = "BrookFly"
            flyVel.MaxForce = Vector3.new(1e7, 1e7, 1e7)
            flyVel.Velocity = Vector3.zero
        end
        flyVel.Parent = root

        local cam = workspace.CurrentCamera
        local dir = hum.MoveDirection
        if flyInput.up then dir = dir + Vector3.new(0, 1, 0) end
        if flyInput.down then dir = dir - Vector3.new(0, 1, 0) end
        if flyInput.left then dir = dir - cam.CFrame.RightVector end
        if flyInput.right then dir = dir + cam.CFrame.RightVector end

        if dir.Magnitude > 0 then
            flyVel.Velocity = dir.Unit * S.FlySpeed
        else
            flyVel.Velocity = Vector3.zero
        end

        if hum.PlatformStand ~= true then hum.PlatformStand = true end
    elseif flyVel then
        flyVel:Destroy()
        flyVel = nil
        if hum.PlatformStand then hum.PlatformStand = false end
    end

    if S.AntiFling then
        if root.AssemblyAngularVelocity.Magnitude > 40 then
            root.AssemblyAngularVelocity = Vector3.zero
        end
        if root.AssemblyLinearVelocity.Magnitude > 300 then
            root.AssemblyLinearVelocity = Vector3.zero
        end
    end

    -- follow / orbit (meu personagem, replica normal)
    if S.FollowTarget then
        local tr = rootOf(S.FollowTarget)
        if tr then
            root.CFrame = tr.CFrame * CFrame.new(0, 0, 4)
            root.AssemblyLinearVelocity = Vector3.zero
        else
            S.FollowTarget = nil
        end
    elseif S.OrbitTarget then
        local tr = rootOf(S.OrbitTarget)
        if tr then
            orbitAngle = orbitAngle + dt * 2
            root.CFrame = tr.CFrame * CFrame.new(
                math.cos(orbitAngle) * 6, 2, math.sin(orbitAngle) * 6
            )
            root.AssemblyLinearVelocity = Vector3.zero
        else
            S.OrbitTarget = nil
        end
    end

    if S.AntiVoid and spawnFrame and root.Position.Y < -50 then
        root.CFrame = spawnFrame + Vector3.new(0, 5, 0)
        root.AssemblyLinearVelocity = Vector3.zero
    end

    -- vehicle
    local model, seat = getVehicle()
    local base = model and vehicleBase(model, seat)

    if base then
        if base ~= lastCarBase then
            clearCarMovers()
            carVel, carForce = nil, nil
            lastCarBase = base
        end

        if S.CarSpeed and seat then
            pcall(function() seat.MaxSpeed = S.CarSpeedVal end)
            pcall(function() seat.Torque = 1e6 end)
        end

        if S.CarNoclip then
            setNoCollide(model, true)
        end

        if S.CarSpeed or S.CarFloat or S.CarFly then
            if not carVel then
                carVel = Instance.new("BodyVelocity")
                carVel.Name = "BrookCarVel"
                carVel.MaxForce = Vector3.new(1e7, 1e7, 1e7)
                carVel.Parent = base
                carMovers[#carMovers + 1] = carVel
            end
            carVel.Parent = base

            if S.CarFly then
                local dir = hum.MoveDirection
                if flyInput.up then dir = dir + Vector3.new(0, 1, 0) end
                if flyInput.down then dir = dir - Vector3.new(0, 1, 0) end
                if dir.Magnitude > 0 then
                    carVel.Velocity = dir.Unit * (S.CarFlySpeed * 22)
                else
                    carVel.Velocity = Vector3.zero
                end
            elseif S.CarFloat then
                carVel.Velocity = Vector3.new(0, 3, 0)
            elseif S.CarSpeed then
                local v = base.AssemblyLinearVelocity
                if v.Magnitude > 1 then
                    carVel.Velocity = v.Unit * S.CarSpeedVal
                else
                    carVel.Velocity = Vector3.zero
                end
            end
        elseif carVel then
            carVel:Destroy()
            carVel = nil
        end

        if S.CarNoGrav then
            if not carForce then
                carForce = Instance.new("BodyForce")
                carForce.Name = "BrookCarGrav"
                carForce.Parent = base
                carMovers[#carMovers + 1] = carForce
            end
            carForce.Parent = base
            carForce.Force = Vector3.new(0, workspace.Gravity * base:GetMass(), 0)
        elseif carForce then
            carForce:Destroy()
            carForce = nil
        end
    elseif carVel or carForce then
        clearCarMovers()
        carVel, carForce = nil, nil
        lastCarBase = nil
    end
end))

track(RunService.RenderStepped:Connect(function()
    if ESP.Enabled then pcall(espUpdate) end
end))

track(Players.PlayerRemoving:Connect(function(p)
    local e = espEntries[p]
    if e then
        dropEntry(e)
        espEntries[p] = nil
    end
end))

-- ============================================================
-- UNLOAD
-- ============================================================
genv().BrookHub = {
    Unload = function()
        for _, c in next, connections do pcall(function() c:Disconnect() end) end
        connections = {}
        if flyVel then pcall(function() flyVel:Destroy() end) end
        clearCarMovers()
        destroyESP()
        setInvisible(false)
        pcall(clearGhost)
        pcall(releaseCarry)
        if Win then pcall(function() Win:Destroy() end) end
        local hum = getHum()
        if hum then
            hum.WalkSpeed = 16
            hum.JumpPower = 50
            hum.PlatformStand = false
        end
        if S._oldBr then
            Lighting.Brightness = S._oldBr
            Lighting.Ambient = S._oldAm
            Lighting.OutdoorAmbient = S._oldOut
        end
        genv().BrookHub = nil
    end,
    State = S,
    Waypoints = waypoints,
    Release = releaseCarry,
}
