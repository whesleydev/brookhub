--[[
    BrookHub  —  single file
    target    : Brookhaven RP
    executor  : Arceus X / Delta / Fluxus
    ui        : custom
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

-- ============================================================
-- state
-- ============================================================
local S = {
    WalkSpeed    = 16,
    JumpPower    = 50,
    InfJump      = false,
    Noclip       = false,
    NoclipCarry  = false,
    NoclipRadius = 6,
    Ghost        = false,
    Invisible    = false,
    AntiFling    = false,
    AntiVoid     = false,
    AutoAfk      = false,
    Fly          = false,
    FlySpeed     = 60,
    CarSpeed     = false,
    CarSpeedVal  = 200,
    CarNoclip    = false,
    CarFloat     = false,
    CarFly       = false,
    CarFlySpeed  = 5,
    CarNoGrav    = false,
    AuraRadius   = 25,
    GrabRadius   = 12,
    FollowTarget = nil,
    OrbitTarget  = nil,
}

local CFG = {
    Lang      = "pt",
    Accent    = "roxo",
    Scale     = 1,
    Opacity   = 1,
    PadX      = nil,
    PadY      = nil,
    UseLib    = false,
}

do
    pcall(function()
        if type(readfile) ~= "function" or type(isfile) ~= "function" then return end
        if not isfile("BrookHub/config.lua") then return end
        local t = loadstring(readfile("BrookHub/config.lua"))()
        if type(t) == "table" then
            for k, v in next, t do
                if CFG[k] ~= nil then CFG[k] = v end
            end
        end
    end)
end

local connections = {}
local function track(c) connections[#connections + 1] = c return c end

-- ============================================================
-- helpers
-- ============================================================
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
local TAB_NAMES = { "player", "car", "esp", "troll", "configs" }
local TABS = {}
local Rayfield, RFWindow, MODE = nil, nil, "custom"

do
    local okLoad, lib = false, nil
    if CFG.UseLib then
        okLoad, lib = pcall(function()
            return loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
        end)
    else
        print("[brook] ui mode = custom (lib desligada)")
    end

    if okLoad and lib and lib.CreateWindow then
        local okWin, win = pcall(function()
            return lib:CreateWindow({
                Name = "brook hub",
                LoadingTitle = "brook hub",
                LoadingSubtitle = "brookhaven rp",
                Theme = "Default",
                ConfigurationSaving = { Enabled = false },
                KeySystem = false,
            })
        end)

        if okWin and win then
            task.wait(2.5)

            local built = 0
            for _, n in next, TAB_NAMES do
                local okTab, tab = pcall(function()
                    return win:CreateTab(n, nil)
                end)
                if okTab and tab then
                    TABS[n] = tab
                    built = built + 1
                else
                    warn("[brook] tab " .. n .. " falhou: " .. tostring(tab))
                end
            end
            print("[brook] rayfield tabs = " .. built .. "/" .. #TAB_NAMES)

            if built >= 6 then
                Rayfield = lib
                RFWindow = win
                MODE = "rayfield"
            else
                pcall(function() win:Destroy() end)
                pcall(function() lib:Destroy() end)
                warn("[brook] rayfield incompleto, usando ui reserva")
            end
        else
            warn("[brook] rayfield window falhou: " .. tostring(win))
        end
    else
        warn("[brook] rayfield nao carregou: " .. tostring(lib))
    end

    print("[brook] ui mode = " .. MODE)
end

task.delay(9, function()
    if genv().BrookHubReady then return end
    warn("[brook] as paginas nao terminaram de carregar")
    pcall(function()
        local g = Instance.new("ScreenGui")
        g.Name = "BrookErr"
        g.IgnoreGuiInset = true
        if not pcall(function() g.Parent = CoreGui end) then
            g.Parent = LP:WaitForChild("PlayerGui")
        end
        local t = Instance.new("TextLabel")
        t.Size = UDim2.new(1, -40, 0, 64)
        t.Position = UDim2.new(0, 20, 0, 140)
        t.BackgroundColor3 = Color3.fromRGB(45, 12, 18)
        t.BackgroundTransparency = 0.1
        t.TextColor3 = Color3.fromRGB(255, 190, 190)
        t.Font = Enum.Font.GothamBold
        t.TextSize = 12
        t.TextWrapped = true
        t.Text = "brook hub: a ui nao carregou. abre o console (F9) e manda a ultima linha [brook]."
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 10)
        c.Parent = t
        t.Parent = g
        task.delay(30, function() g:Destroy() end)
    end)
end)

local new, showMenu, notify, textbox, corner
local Win, Main, tabButtons, pages, activeTab
local makeTab, section, toggle, slider, button, hint
local ACCENT, ACCENT2, BG, PANEL, PANEL2, TXT, MUTED

if MODE == "custom" then
function new(class, props)
    local o = Instance.new(class)
    for k, v in next, props do
        if k ~= "Parent" then o[k] = v end
    end
    if props.Parent then o.Parent = props.Parent end
    return o
end

Win = new("ScreenGui", {
    Name = "BrookHub",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 9999,
})
if not pcall(function() Win.Parent = CoreGui end) then
    Win.Parent = LP:WaitForChild("PlayerGui")
end

ACCENT = Color3.fromRGB(120, 90, 255)
BG     = Color3.fromRGB(18, 18, 24)
local PANEL  = Color3.fromRGB(28, 28, 38)
local TXT    = Color3.fromRGB(235, 235, 245)
local MUTED  = Color3.fromRGB(150, 150, 170)

Main = new("Frame", {
    Parent = Win,
    Size = UDim2.new(0, 336, 0, 500),
    Position = UDim2.new(0, 15, 0, 40),
    BackgroundColor3 = BG,
    BorderSizePixel = 0,
    ClipsDescendants = true,
})
new("UICorner", {Parent = Main, CornerRadius = UDim.new(0, 10)})
new("UIStroke", {Parent = Main, Color = ACCENT, Thickness = 1, Transparency = 0.55})

local Header = new("Frame", {
    Parent = Main,
    Size = UDim2.new(1, 0, 0, 34),
    BackgroundColor3 = PANEL,
    BorderSizePixel = 0,
    ZIndex = 5,
})
new("UICorner", {Parent = Header, CornerRadius = UDim.new(0, 10)})

new("TextLabel", {
    Parent = Header,
    Size = UDim2.new(1, -90, 1, 0),
    Position = UDim2.new(0, 12, 0, 0),
    BackgroundTransparency = 1,
    Text = "brook hub",
    TextColor3 = TXT,
    TextXAlignment = Enum.TextXAlignment.Left,
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    ZIndex = 5,
})

local MinBtn = new("TextButton", {
    Parent = Header, Size = UDim2.new(0, 24, 0, 24), Position = UDim2.new(1, -58, 0, 5),
    BackgroundColor3 = Color3.fromRGB(40, 40, 54), Text = "-", TextColor3 = TXT,
    TextSize = 16, Font = Enum.Font.GothamBold, BorderSizePixel = 0, ZIndex = 5,
})
new("UICorner", {Parent = MinBtn, CornerRadius = UDim.new(0, 6)})

local CloseBtn = new("TextButton", {
    Parent = Header, Size = UDim2.new(0, 24, 0, 24), Position = UDim2.new(1, -30, 0, 5),
    BackgroundColor3 = Color3.fromRGB(60, 30, 40), Text = "x", TextColor3 = TXT,
    TextSize = 14, Font = Enum.Font.GothamBold, BorderSizePixel = 0, ZIndex = 5,
})
new("UICorner", {Parent = CloseBtn, CornerRadius = UDim.new(0, 6)})

local OpenBtn = new("TextButton", {
    Parent = Win, Size = UDim2.new(0, 44, 0, 44), Position = UDim2.new(0, 15, 0, 50),
    BackgroundColor3 = ACCENT, Text = "B", TextColor3 = TXT,
    Font = Enum.Font.GothamBold, TextSize = 18, BorderSizePixel = 0, Visible = false,
})
new("UICorner", {Parent = OpenBtn, CornerRadius = UDim.new(1, 0)})

function showMenu(v)
    Main.Visible = v
    OpenBtn.Visible = not v
end
OpenBtn.MouseButton1Click:Connect(function() showMenu(true) end)
MinBtn.MouseButton1Click:Connect(function() showMenu(false) end)
CloseBtn.MouseButton1Click:Connect(function() showMenu(false) end)

-- drag
do
    local dragging, startInput, startPos
    Header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            startInput = input.Position
            startPos = Main.Position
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
        end
    end))
end

-- tab bar
local TabBar = new("ScrollingFrame", {
    Parent = Main,
    Size = UDim2.new(1, -16, 0, 26),
    Position = UDim2.new(0, 8, 0, 40),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 0,
    ScrollingDirection = Enum.ScrollingDirection.X,
    CanvasSize = UDim2.new(0, 0, 0, 26),
})
local tabLayout = new("UIListLayout", {
    Parent = TabBar, FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder,
})
tabLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    TabBar.CanvasSize = UDim2.new(0, tabLayout.AbsoluteContentSize.X + 4, 0, 26)
end)

local Content = new("Frame", {
    Parent = Main,
    Size = UDim2.new(1, -16, 1, -74),
    Position = UDim2.new(0, 8, 0, 70),
    BackgroundTransparency = 1,
    ClipsDescendants = true,
})

local pages, activeTab = {}, nil

function makeTab(name)
    local btn = new("TextButton", {
        Parent = TabBar, Size = UDim2.new(0, #name * 7 + 22, 1, -4), BackgroundColor3 = PANEL,
        Text = name, TextColor3 = MUTED, Font = Enum.Font.GothamBold,
        TextSize = 11, BorderSizePixel = 0, AutoButtonColor = false,
    })
    new("UICorner", {Parent = btn, CornerRadius = UDim.new(0, 6)})

    local page = new("ScrollingFrame", {
        Parent = Content,
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = ACCENT,
        ScrollBarImageTransparency = 0.2,
        CanvasSize = UDim2.new(0, 0, 0, 600),
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ScrollingEnabled = true,
        Visible = false,
    })
    local layout = new("UIListLayout", {
        Parent = page, Padding = UDim.new(0, 6),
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
        for _, b in next, TabBar:GetChildren() do
            if b:IsA("TextButton") then
                b.TextColor3 = (b == btn) and TXT or MUTED
                b.BackgroundColor3 = (b == btn) and ACCENT or PANEL
            end
        end
        activeTab = name
    end)

    if not activeTab then
        activeTab = name
        page.Visible = true
        btn.TextColor3 = TXT
        btn.BackgroundColor3 = ACCENT
    end
    return page
end

function section(parent, title)
    return new("TextLabel", {
        Parent = parent, Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1,
        Text = title:upper(), TextColor3 = ACCENT,
        TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.GothamBold, TextSize = 11,
    })
end

function toggle(parent, label, default, callback)
    local row = new("TextButton", {
        Parent = parent, Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = PANEL,
        Text = "", BorderSizePixel = 0, AutoButtonColor = false,
    })
    new("UICorner", {Parent = row, CornerRadius = UDim.new(0, 6)})
    new("TextLabel", {
        Parent = row, Size = UDim2.new(1, -66, 1, 0), Position = UDim2.new(0, 12, 0, 0),
        BackgroundTransparency = 1, Text = label, TextColor3 = TXT,
        TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.Gotham, TextSize = 11,
    })
    local pill = new("Frame", {
        Parent = row, Size = UDim2.new(0, 32, 0, 17),
        Position = UDim2.new(1, -42, 0.5, -8),
        BackgroundColor3 = Color3.fromRGB(50, 50, 62), BorderSizePixel = 0,
    })
    new("UICorner", {Parent = pill, CornerRadius = UDim.new(1, 0)})
    local dot = new("Frame", {
        Parent = pill, Size = UDim2.new(0, 13, 0, 13),
        Position = UDim2.new(0, 2, 0.5, -6),
        BackgroundColor3 = TXT, BorderSizePixel = 0,
    })
    new("UICorner", {Parent = dot, CornerRadius = UDim.new(1, 0)})

    local state = default and true or false
    local function render()
        pill.BackgroundColor3 = state and ACCENT or Color3.fromRGB(50, 50, 62)
        dot.Position = state and UDim2.new(1, -15, 0.5, -6) or UDim2.new(0, 2, 0.5, -6)
    end
    render()

    row.MouseButton1Click:Connect(function()
        state = not state
        render()
        callback(state)
    end)
    return row
end

function slider(parent, label, min, max, default, callback)
    local row = new("Frame", {
        Parent = parent, Size = UDim2.new(1, 0, 0, 46),
        BackgroundColor3 = PANEL, BorderSizePixel = 0,
    })
    new("UICorner", {Parent = row, CornerRadius = UDim.new(0, 6)})

    local valLbl = new("TextLabel", {
        Parent = row, Size = UDim2.new(0, 70, 0, 20), Position = UDim2.new(1, -78, 0, 4),
        BackgroundTransparency = 1, Text = tostring(default), TextColor3 = ACCENT,
        TextXAlignment = Enum.TextXAlignment.Right, Font = Enum.Font.GothamBold, TextSize = 11,
    })
    new("TextLabel", {
        Parent = row, Size = UDim2.new(1, -90, 0, 20), Position = UDim2.new(0, 10, 0, 4),
        BackgroundTransparency = 1, Text = label, TextColor3 = TXT,
        TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.Gotham, TextSize = 11,
    })

    local hit = new("Frame", {
        Parent = row, Size = UDim2.new(1, -20, 0, 18), Position = UDim2.new(0, 10, 0, 24),
        BackgroundTransparency = 1, BorderSizePixel = 0,
    })
    local bar = new("Frame", {
        Parent = hit, Size = UDim2.new(1, 0, 0, 6), Position = UDim2.new(0, 0, 0.5, -3),
        BackgroundColor3 = Color3.fromRGB(50, 50, 62), BorderSizePixel = 0,
    })
    new("UICorner", {Parent = bar, CornerRadius = UDim.new(1, 0)})
    local fill = new("Frame", {
        Parent = bar, Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = ACCENT, BorderSizePixel = 0,
    })
    new("UICorner", {Parent = fill, CornerRadius = UDim.new(1, 0)})

    local function set(v)
        v = math.clamp(v, min, max)
        fill.Size = UDim2.new((v - min) / (max - min), 0, 1, 0)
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

function button(parent, label, callback)
    local b = new("TextButton", {
        Parent = parent, Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = PANEL,
        Text = label, TextColor3 = TXT, Font = Enum.Font.GothamMedium,
        TextSize = 11, BorderSizePixel = 0, AutoButtonColor = false,
    })
    new("UICorner", {Parent = b, CornerRadius = UDim.new(0, 6)})
    b.MouseButton1Click:Connect(callback)
    return b
end

function hint(parent, text)
    return new("TextLabel", {
        Parent = parent, Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1,
        Text = text, TextColor3 = MUTED, TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.Gotham, TextSize = 10, TextWrapped = true,
    })
end


PANEL2 = Color3.fromRGB(31, 31, 44)

function corner(obj, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r)
    c.Parent = obj
    return c
end

local ToastHolder = new("Frame", {
    Parent = Win, Size = UDim2.new(0, 270, 0, 28),
    Position = UDim2.new(0.5, -135, 0, 8),
    BackgroundColor3 = PANEL, BorderSizePixel = 0, Visible = false, ZIndex = 50,
})
corner(ToastHolder, 7)
local ToastLbl = new("TextLabel", {
    Parent = ToastHolder, Size = UDim2.new(1, -12, 1, 0), Position = UDim2.new(0, 6, 0, 0),
    BackgroundTransparency = 1, Text = "", TextColor3 = TXT,
    TextXAlignment = Enum.TextXAlignment.Center,
    Font = Enum.Font.GothamMedium, TextSize = 11, ZIndex = 51,
})
local toastToken = 0
function notify(msg)
    toastToken = toastToken + 1
    local mine = toastToken
    ToastLbl.Text = tostring(msg)
    ToastHolder.Visible = true
    task.delay(3, function()
        if toastToken == mine then ToastHolder.Visible = false end
    end)
end

function textbox(parent, placeholder, callback)
    local box = new("TextBox", {
        Parent = parent, Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = PANEL,
        BorderSizePixel = 0, Text = "", PlaceholderText = placeholder,
        PlaceholderColor3 = MUTED, TextColor3 = TXT, Font = Enum.Font.Gotham,
        TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false, ZIndex = 5,
    })
    corner(box, 8)
    new("UIStroke", { Parent = box, Color = Color3.fromRGB(48, 48, 66), Thickness = 1, Transparency = 0.6 })
    new("UIPadding", { Parent = box, PaddingLeft = UDim.new(0, 10) })
    box.FocusLost:Connect(function()
        callback(box.Text)
    end)
    return box
end

else

    ACCENT  = Color3.fromRGB(140, 100, 255)
    ACCENT2 = Color3.fromRGB(80, 200, 255)
    BG      = Color3.fromRGB(13, 13, 19)
    PANEL   = Color3.fromRGB(24, 24, 34)
    PANEL2  = Color3.fromRGB(31, 31, 44)
    TXT     = Color3.fromRGB(240, 240, 250)
    MUTED   = Color3.fromRGB(140, 140, 165)

    function new() return nil end
    function corner() end
    function showMenu() end

    local function guard(what, fn)
        local ok, res = pcall(fn)
        if not ok then
            warn("[brook] " .. what .. ": " .. tostring(res))
            return nil
        end
        return res
    end

    function makeTab(name)
        local pre = TABS[tostring(name)]
        if pre then return pre end
        return guard("tab " .. tostring(name), function()
            return RFWindow:CreateTab(tostring(name), nil)
        end)
    end
    function section(tab, title)
        if not tab then return end
        guard("section " .. tostring(title), function() tab:CreateSection(tostring(title)) end)
    end
    function toggle(tab, label, default, callback)
        if not tab then return end
        guard("toggle " .. tostring(label), function()
            tab:CreateToggle({ Name = tostring(label), CurrentValue = default, Callback = callback })
        end)
    end
    function slider(tab, label, min, max, default, callback)
        if not tab then return end
        local inc = (max - min) / 100
        if inc >= 1 then inc = math.floor(inc) end
        if inc <= 0 then inc = 1 end
        guard("slider " .. tostring(label), function()
            tab:CreateSlider({
                Name = tostring(label),
                Range = { min, max },
                Increment = inc,
                Suffix = "",
                CurrentValue = default,
                Callback = callback,
            })
        end)
    end
    function button(tab, label, callback)
        if not tab then return end
        guard("button " .. tostring(label), function()
            tab:CreateButton({ Name = tostring(label), Callback = callback })
        end)
    end
    function hint(tab, text)
        if not tab then return end
        guard("hint", function()
            tab:CreateParagraph({ Title = "info", Content = tostring(text) })
        end)
    end
    function textbox(tab, placeholder, callback)
        if not tab then return end
        guard("textbox " .. tostring(placeholder), function()
            tab:CreateInput({
                Name = tostring(placeholder),
                PlaceholderText = tostring(placeholder),
                RemoveTextAfterFocusLost = false,
                Callback = callback,
            })
        end)
    end
    function notify(msg)
        pcall(function()
            Rayfield:Notify({ Title = "brook hub", Content = tostring(msg), Duration = 3 })
        end)
    end

end

-- ============================================================
-- MODAL PICKER
-- ============================================================
S.Allies = S.Allies or {}

local modalGui = Instance.new("ScreenGui")
modalGui.Name = "BrookModal"
modalGui.ResetOnSpawn = false
modalGui.IgnoreGuiInset = true
modalGui.DisplayOrder = 9999
if not pcall(function() modalGui.Parent = CoreGui end) then
    modalGui.Parent = LP:WaitForChild("PlayerGui")
end

local shade = Instance.new("TextButton")
shade.Parent = modalGui
shade.Size = UDim2.new(1, 0, 1, 0)
shade.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
shade.BackgroundTransparency = 0.45
shade.Text = ""
shade.AutoButtonColor = false
shade.BorderSizePixel = 0
shade.Visible = false

local card = Instance.new("Frame")
card.Parent = shade
card.AnchorPoint = Vector2.new(0.5, 0.5)
card.Position = UDim2.new(0.5, 0, 0.5, 0)
card.Size = UDim2.new(0, 300, 0, 400)
card.BackgroundColor3 = Color3.fromRGB(22, 22, 30)
card.BorderSizePixel = 0

local cardCorner = Instance.new("UICorner")
cardCorner.CornerRadius = UDim.new(0, 14)
cardCorner.Parent = card

local cardStroke = Instance.new("UIStroke")
cardStroke.Color = Color3.fromRGB(140, 100, 255)
cardStroke.Thickness = 1
cardStroke.Transparency = 0.35
cardStroke.Parent = card

local mTitle = Instance.new("TextLabel")
mTitle.Parent = card
mTitle.Size = UDim2.new(1, -20, 0, 40)
mTitle.Position = UDim2.new(0, 14, 0, 8)
mTitle.BackgroundTransparency = 1
mTitle.Text = "escolher"
mTitle.TextColor3 = Color3.fromRGB(240, 240, 250)
mTitle.Font = Enum.Font.GothamBold
mTitle.TextSize = 14
mTitle.TextXAlignment = Enum.TextXAlignment.Left

local mClose = Instance.new("TextButton")
mClose.Parent = card
mClose.Size = UDim2.new(0, 28, 0, 28)
mClose.Position = UDim2.new(1, -36, 0, 12)
mClose.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
mClose.Text = "x"
mClose.TextColor3 = Color3.fromRGB(240, 240, 250)
mClose.Font = Enum.Font.GothamBold
mClose.TextSize = 13
mClose.BorderSizePixel = 0
local mCloseCorner = Instance.new("UICorner")
mCloseCorner.CornerRadius = UDim.new(0, 8)
mCloseCorner.Parent = mClose

local mList = Instance.new("ScrollingFrame")
mList.Parent = card
mList.Size = UDim2.new(1, -20, 1, -70)
mList.Position = UDim2.new(0, 10, 0, 48)
mList.BackgroundTransparency = 1
mList.BorderSizePixel = 0
mList.ScrollBarThickness = 3
mList.CanvasSize = UDim2.new(0, 0, 0, 0)
mList.AutomaticCanvasSize = Enum.AutomaticSize.Y
mList.ScrollBarImageColor3 = Color3.fromRGB(140, 100, 255)

local mPad = Instance.new("UIPadding")
mPad.PaddingRight = UDim.new(0, 4)
mPad.Parent = mList

local mLayout = Instance.new("UIListLayout")
mLayout.Parent = mList
mLayout.Padding = UDim.new(0, 5)
mLayout.SortOrder = Enum.SortOrder.LayoutOrder

local mConfirm = Instance.new("TextButton")
mConfirm.Parent = card
mConfirm.Size = UDim2.new(1, -20, 0, 36)
mConfirm.Position = UDim2.new(0, 10, 1, -44)
mConfirm.BackgroundColor3 = Color3.fromRGB(140, 100, 255)
mConfirm.Text = "confirmar"
mConfirm.TextColor3 = Color3.fromRGB(255, 255, 255)
mConfirm.Font = Enum.Font.GothamBold
mConfirm.TextSize = 12
mConfirm.BorderSizePixel = 0
mConfirm.Visible = false
local mConfCorner = Instance.new("UICorner")
mConfCorner.CornerRadius = UDim.new(0, 9)
mConfCorner.Parent = mConfirm

local mConfirmConn

local function closeModal()
    shade.Visible = false
    for _, c in next, mList:GetChildren() do
        if c:IsA("TextButton") then c:Destroy() end
    end
end

shade.MouseButton1Click:Connect(function()
    closeModal()
end)
mClose.MouseButton1Click:Connect(function()
    closeModal()
end)

-- single: picks one and closes. multi: toggles and confirms.
local function pickModal(title, items, onPick, multi)
    closeModal()
    mTitle.Text = title
    mConfirm.Visible = multi == true

    local picked = {}
    local rows = {}

    if #items == 0 then
        local empty = Instance.new("TextLabel")
        empty.Size = UDim2.new(1, 0, 0, 26)
        empty.BackgroundTransparency = 1
        empty.Text = "nada aqui"
        empty.TextColor3 = Color3.fromRGB(150, 150, 170)
        empty.Font = Enum.Font.Gotham
        empty.TextSize = 11
        empty.Parent = mList
        items = {}
    end

    for i, name in next, items do
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1, 0, 0, 36)
        b.BackgroundColor3 = Color3.fromRGB(34, 34, 46)
        b.Text = "  " .. tostring(name)
        b.TextColor3 = Color3.fromRGB(235, 235, 245)
        b.TextXAlignment = Enum.TextXAlignment.Left
        b.Font = Enum.Font.Gotham
        b.TextSize = 12
        b.BorderSizePixel = 0
        b.LayoutOrder = i
        b.Parent = mList

        local bc = Instance.new("UICorner")
        bc.CornerRadius = UDim.new(0, 8)
        bc.Parent = b

        local mark = Instance.new("TextLabel")
        mark.Parent = b
        mark.Size = UDim2.new(0, 24, 1, 0)
        mark.Position = UDim2.new(1, -28, 0, 0)
        mark.BackgroundTransparency = 1
        mark.Text = ""
        mark.TextColor3 = Color3.fromRGB(140, 255, 190)
        mark.Font = Enum.Font.GothamBold
        mark.TextSize = 13

        rows[name] = { btn = b, mark = mark }

        b.MouseButton1Click:Connect(function()
            if multi then
                picked[name] = not picked[name]
                mark.Text = picked[name] and "x" or ""
                b.BackgroundColor3 = picked[name] and Color3.fromRGB(60, 50, 95) or Color3.fromRGB(34, 34, 46)
            else
                closeModal()
                pcall(onPick, name)
            end
        end)
    end

    if mConfirmConn then pcall(function() mConfirmConn:Disconnect() end) end
    mConfirmConn = mConfirm.MouseButton1Click:Connect(function()
        local out = {}
        for name, v in next, picked do
            if v then out[#out + 1] = name end
        end
        closeModal()
        pcall(onPick, out)
    end)

    shade.Visible = true
end

genv().BrookHubPick = pickModal

-- ============================================================
-- ESP  (Drawing)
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

local C = {
    box    = Color3.fromRGB(140, 100, 255),
    nick   = Color3.fromRGB(255, 255, 255),
    dist   = Color3.fromRGB(190, 190, 205),
    skel   = Color3.fromRGB(0, 255, 170),
    tracer = Color3.fromRGB(255, 70, 70),
    hp     = Color3.fromRGB(0, 255, 90),
    flame  = Color3.fromRGB(255, 120, 0),
}

local ALLY = {
    box    = Color3.fromRGB(70, 240, 140),
    nick   = Color3.fromRGB(150, 255, 200),
    dist   = Color3.fromRGB(150, 240, 190),
    skel   = Color3.fromRGB(70, 255, 170),
    tracer = Color3.fromRGB(70, 240, 140),
    hp     = Color3.fromRGB(0, 255, 90),
    flame  = Color3.fromRGB(70, 240, 140),
}

local espEntries = {}
local espVersion = 0
local function bumpESP() espVersion = espVersion + 1 end

local SKEL_R15 = {
    { "Head", "UpperTorso" }, { "UpperTorso", "LowerTorso" },
    { "UpperTorso", "LeftUpperArm" }, { "LeftUpperArm", "LeftLowerArm" }, { "LeftLowerArm", "LeftHand" },
    { "UpperTorso", "RightUpperArm" }, { "RightUpperArm", "RightLowerArm" }, { "RightLowerArm", "RightHand" },
    { "LowerTorso", "LeftUpperLeg" }, { "LeftUpperLeg", "LeftLowerLeg" }, { "LeftLowerLeg", "LeftFoot" },
    { "LowerTorso", "RightUpperLeg" }, { "RightUpperLeg", "RightLowerLeg" }, { "RightLowerLeg", "RightFoot" },
}
local SKEL_R6 = {
    { "Head", "Torso" }, { "Torso", "Left Arm" },
    { "Torso", "Right Arm" }, { "Torso", "Left Leg" }, { "Torso", "Right Leg" },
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
    local function add(o) v.all[#v.all + 1] = o return o end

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
    if ESP.Tracer then v.tracer = add(mkLine()) end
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
    for _, o in next, v.all do pcall(function() o:Remove() end) end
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
    local sp = cam:WorldToViewportPoint(p)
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

local function charBox(char)
    local ok, cf, size = pcall(function() return char:GetBoundingBox() end)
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
    local C = (S.Allies and S.Allies[plr.UserId]) and ALLY or C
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
    if dist > ESP.MaxDist then hideVisuals(v) return end

    local cf, size = charBox(char)
    if not cf then hideVisuals(v) return end

    local hx, hy, hz = size.X / 2, size.Y / 2, size.Z / 2
    local corners = {}
    local minX, minY, maxX, maxY
    for i = 1, 8 do
        local sx = (i % 2 == 1) and -hx or hx
        local sy = ((i <= 2) or (i >= 7)) and -hy or hy
        local sz = (i % 4 <= 1) and -hz or hz
        local sp = project(cam, (cf * CFrame.new(sx, sy, sz)).Position)
        corners[i] = sp
        if sp then
            minX = math.min(minX or sp.X, sp.X)
            maxX = math.max(maxX or sp.X, sp.X)
            minY = math.min(minY or sp.Y, sp.Y)
            maxY = math.max(maxY or sp.Y, sp.Y)
        end
    end

    if v.box then
        if ESP.Box3D then
            local edges = {
                { 1, 2 }, { 2, 4 }, { 4, 3 }, { 3, 1 },
                { 5, 6 }, { 6, 8 }, { 8, 7 }, { 7, 5 },
                { 1, 5 }, { 2, 6 }, { 3, 7 }, { 4, 8 },
            }
            for i, ed in next, edges do
                setLine(v.box[i], corners[ed[1]], corners[ed[2]], C.box, 1)
            end
        elseif minX then
            local tl = Vector2.new(minX, minY)
            local tr = Vector2.new(maxX, minY)
            local br = Vector2.new(maxX, maxY)
            local bl = Vector2.new(minX, maxY)
            setLine(v.box[1], tl, tr, C.box, 1)
            setLine(v.box[2], tr, br, C.box, 1)
            setLine(v.box[3], br, bl, C.box, 1)
            setLine(v.box[4], bl, tl, C.box, 1)
        end
    end

    if v.corner and minX then
        local w, h = maxX - minX, maxY - minY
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
            setLine(v.corner[idx], p, Vector2.new(p.X + cw * sx, p.Y), C.box, 2)
            idx = idx + 1
            setLine(v.corner[idx], p, Vector2.new(p.X, p.Y + chh * sy), C.box, 2)
            idx = idx + 1
        end
    end

    if v.skel then
        local list = char:FindFirstChild("UpperTorso") and SKEL_R15 or SKEL_R6
        for i, pr in next, list do
            local a = char:FindFirstChild(pr[1])
            local b = char:FindFirstChild(pr[2])
            if a and b and v.skel[i] then
                setLine(v.skel[i], project(cam, a.Position), project(cam, b.Position), C.skel, 1)
            elseif v.skel[i] and v.skel[i].Visible then
                v.skel[i].Visible = false
            end
        end
        for i = #list + 1, #v.skel do
            if v.skel[i].Visible then v.skel[i].Visible = false end
        end
    end

    if v.hp and minX then
        local frac = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
        local x = minX - 5
        setLine(v.hpBg, Vector2.new(x, minY), Vector2.new(x, maxY), Color3.fromRGB(20, 20, 20), 3)
        setLine(v.hp, Vector2.new(x, minY + (maxY - minY) * (1 - frac)), Vector2.new(x, maxY), C.hp, 3)
    end

    if v.tracer then
        local vp = cam.ViewportSize
        setLine(v.tracer, Vector2.new(vp.X / 2, vp.Y), project(cam, head.Position), C.tracer, 1)
    end

    if v.nick then
        local p = project(cam, head.Position + Vector3.new(0, 1.4, 0))
        if p then
            v.nick.Text = (plr.DisplayName ~= "" and plr.DisplayName) or plr.Name
            v.nick.Position = p
            v.nick.Color = C.nick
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
            v.dist.Color = C.dist
            v.dist.Visible = true
        else
            v.dist.Visible = false
        end
    end

    if ESP.Chams then
        if not e.hl or not e.hl.Parent then
            local h = Instance.new("Highlight")
            h.FillTransparency = 0.65
            h.OutlineTransparency = 0.1
            h.Parent = char
            e.hl = h
        end
        e.hl.Adornee = char
        e.hl.FillColor = C.box
        e.hl.OutlineColor = C.box
    elseif e.hl then
        pcall(function() e.hl:Destroy() end)
        e.hl = nil
    end

    if ESP.Flame then
        if not e.fire or not e.fire.Parent then
            local host = char:FindFirstChild("UpperTorso")
                or char:FindFirstChild("Torso")
                or char:FindFirstChild("HumanoidRootPart")
            if host then
                local f = Instance.new("Fire")
                f.Size = 8
                f.Heat = 12
                f.Parent = host
                e.fire = f
            end
        end
        if e.fire then
            e.fire.Color = C.flame
            e.fire.SecondaryColor = C.flame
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
-- OBJECT ESP (npc / carro / item / casa)
-- ============================================================
local OBJ = {
    Npc     = false,
    Vehicle = false,
    Item    = false,
    House   = false,
    MaxDist = 400,
}

local OBJC = {
    npc     = Color3.fromRGB(255, 210, 80),
    vehicle = Color3.fromRGB(90, 200, 255),
    item    = Color3.fromRGB(120, 255, 140),
    house   = Color3.fromRGB(255, 130, 200),
}

local objTags = {}

local function clearObjEsp()
    for inst, bb in next, objTags do
        pcall(function() bb:Destroy() end)
    end
    objTags = {}
end

local function tagInstance(inst, text, color)
    local host = inst
    if inst:IsA("Model") then
        host = inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart")
    end
    if not host then return end

    local bb = objTags[host]
    if not bb or not bb.Parent then
        bb = Instance.new("BillboardGui")
        bb.Size = UDim2.new(0, 170, 0, 26)
        bb.AlwaysOnTop = true
        bb.StudsOffset = Vector3.new(0, 2.2, 0)
        bb.MaxDistance = OBJ.MaxDist

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, 0, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 12
        lbl.TextStrokeTransparency = 0.5
        lbl.TextWrapped = true
        lbl.Parent = bb

        bb.Parent = host
        objTags[host] = bb
    end
    local lbl = bb:FindFirstChildOfClass("TextLabel")
    if lbl then
        lbl.Text = text
        lbl.TextColor3 = color
    end
    bb.MaxDistance = OBJ.MaxDist
end

local ITEM_WORDS = {
    "cash", "money", "food", "pizza", "burger", "donut", "drink",
    "ice", "clothes", "shirt", "pants", "hat", "hair", "accessory",
    "gift", "toy", "ball", "apple",
}

local function isPlayerModel(model)
    return Players:GetPlayerFromCharacter(model) ~= nil
end

local function objEspUpdate()
    local root = getRoot()
    if not root then return end
    local myPos = root.Position
    local wanted = {}

    local counts = { npc = 0, vehicle = 0, item = 0, house = 0 }
    local CAP = 30

    for _, d in next, workspace:GetDescendants() do
        if d:IsA("Model") then
            local hum = d:FindFirstChildOfClass("Humanoid")
            local seat = d:FindFirstChildWhichIsA("VehicleSeat", true)
            local nameL = d.Name:lower()

            local ok, cf = pcall(function() return (d:GetBoundingBox()) end)
            local dist = (ok and cf) and (cf.Position - myPos).Magnitude or 9999
            if dist <= OBJ.MaxDist then
                if OBJ.Npc and hum and not isPlayerModel(d) and counts.npc < CAP then
                    counts.npc = counts.npc + 1
                    wanted[d] = { text = "NPC  " .. d.Name .. "  [" .. math.floor(dist) .. "m]", color = OBJC.npc }
                elseif OBJ.Vehicle and seat and counts.vehicle < CAP then
                    counts.vehicle = counts.vehicle + 1
                    local driver = "sem dono"
                    local h = seat.Occupant
                    if h then
                        local plr = Players:GetPlayerFromCharacter(h.Parent)
                        driver = plr and plr.Name or h.Parent.Name
                    end
                    wanted[d] = {
                        text = d.Name .. "  [" .. driver .. "]  " .. math.floor(dist) .. "m",
                        color = OBJC.vehicle,
                    }
                elseif OBJ.House and counts.house < CAP then
                    if nameL:find("house") or nameL:find("home") or d:FindFirstChild("Door") then
                        counts.house = counts.house + 1
                        wanted[d] = {
                            text = d.Name .. "  " .. math.floor(dist) .. "m",
                            color = OBJC.house,
                        }
                    end
                end
            end
        elseif OBJ.Item and d:IsA("BasePart") and counts.item < CAP then
            local n = d.Name:lower()
            local hitWord = false
            for _, w in next, ITEM_WORDS do
                if n:find(w, 1, true) then hitWord = true break end
            end
            if hitWord then
                local dist = (d.Position - myPos).Magnitude
                if dist <= OBJ.MaxDist then
                    counts.item = counts.item + 1
                    wanted[d] = {
                        text = d.Name .. "  " .. math.floor(dist) .. "m",
                        color = OBJC.item,
                    }
                end
            end
        end
    end

    for host, bb in next, objTags do
        if not wanted[host] or host.Parent == nil then
            pcall(function() bb:Destroy() end)
            objTags[host] = nil
        end
    end
    for inst, data in next, wanted do
        tagInstance(inst, data.text, data.color)
    end
end

-- ============================================================
-- CROSSHAIR / FOV / SPIN
-- ============================================================
local CH = { Enabled = false, Size = 10, Gap = 4, Thick = 1.5 }
local CHColor = Color3.fromRGB(140, 100, 255)
local chGui = nil
local chParts = {}

local function buildCrosshair()
    if chGui then chGui:Destroy() end
    chGui = Instance.new("ScreenGui")
    chGui.Name = "BrookCross"
    chGui.ResetOnSpawn = false
    chGui.IgnoreGuiInset = true
    chGui.DisplayOrder = 9997
    if not pcall(function() chGui.Parent = CoreGui end) then
        chGui.Parent = LP:WaitForChild("PlayerGui")
    end

    chParts = {}
    local function bar(size, pos)
        local f = Instance.new("Frame")
        f.BackgroundColor3 = CHColor
        f.BorderSizePixel = 0
        f.Size = size
        f.Position = pos
        f.Parent = chGui
        chParts[#chParts + 1] = f
        return f
    end
    -- 4 traços + ponto
    bar(UDim2.new(0, CH.Thick, 0, CH.Size), UDim2.new(0.5, -CH.Thick / 2, 0.5, -CH.Size - CH.Gap))
    bar(UDim2.new(0, CH.Thick, 0, CH.Size), UDim2.new(0.5, -CH.Thick / 2, 0.5, CH.Gap))
    bar(UDim2.new(0, CH.Size, 0, CH.Thick), UDim2.new(0.5, -CH.Size - CH.Gap, 0.5, -CH.Thick / 2))
    bar(UDim2.new(0, CH.Size, 0, CH.Thick), UDim2.new(0.5, CH.Gap, 0.5, -CH.Thick / 2))
    bar(UDim2.new(0, 2, 0, 2), UDim2.new(0.5, -1, 0.5, -1))
end

local function refreshCrosshair()
    if CH.Enabled then
        buildCrosshair()
        showCross(CH.Enabled)
    else
        showCross(false)
    end
end

function showCross(v)
    if chGui then chGui.Enabled = v end
end

local FOV = { Enabled = false, Value = 70, Old = nil }
local Spin = { Enabled = false, Speed = 5 }

function applyFov()
    local cam = workspace.CurrentCamera
    if not cam then return end
    if FOV.Enabled then
        cam.FieldOfView = FOV.Value
    elseif FOV.Old then
        cam.FieldOfView = FOV.Old
    end
end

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

    if not S.NoclipCarry then return end
    for _, plr in next, Players:GetPlayers() do
        if plr ~= LP and plr.Character then
            local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
            if hrp and (hrp.Position - root.Position).Magnitude <= S.NoclipRadius then
                setNoCollide(plr.Character, true)
            end
        end
    end
end

-- ============================================================
-- GHOST / INVISIBLE
-- ============================================================
local ghostCache = {}

local function applyGhost()
    local char = getChar()
    if not char then return end
    for _, d in next, char:GetDescendants() do
        if d:IsA("BasePart") then
            if ghostCache[d] == nil then ghostCache[d] = d.Transparency end
            d.Transparency = 1
            d.LocalTransparencyModifier = 1
            d.CastShadow = false
        elseif d:IsA("Decal") or d:IsA("Texture") then
            if ghostCache[d] == nil then ghostCache[d] = d.Transparency end
            d.Transparency = 1
        elseif d:IsA("BillboardGui") or d:IsA("Highlight") or d:IsA("ParticleEmitter")
            or d:IsA("Trail") or d:IsA("Beam") then
            ghostCache[d] = true
            d.Enabled = false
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
            if t == true then
                pcall(function() obj.Enabled = true end)
            else
                pcall(function() obj.Transparency = t end)
            end
            pcall(function() obj.LocalTransparencyModifier = 0 end)
            pcall(function() obj.CastShadow = true end)
        end
    end
    ghostCache = {}
    local hum = getHum()
    if hum then
        hum.NameDisplayDistance = S._nd or 100
        hum.HealthDisplayDistance = S._hd or 100
    end
end

-- ============================================================
-- VEHICLE
-- ============================================================
local function getVehicle()
    local hum = getHum()
    local seat = hum and hum.SeatPart
    if not seat then return nil, nil end

    local node, best = seat, nil
    for _ = 1, 6 do
        node = node.Parent
        if not node or node == workspace then break end
        if node:IsA("Model") then
            local parts = 0
            for _, d in next, node:GetDescendants() do
                if d:IsA("BasePart") then parts = parts + 1 end
            end
            if parts >= 2 and parts <= 400 then best = node end
        end
    end
    return best, seat
end

local function carPartsOf(model)
    local out = {}
    if not model then return out end
    for _, d in next, model:GetDescendants() do
        if d:IsA("BasePart") and not d.Anchored then
            out[#out + 1] = d
        end
    end
    return out
end

local CAR_MOVERS = { "BrookCarVel", "BrookCarGrav", "BrookCarPos" }

local function clearCarMovers(model)
    if not model then return end
    for _, d in next, model:GetDescendants() do
        for _, n in next, CAR_MOVERS do
            local m = d:FindFirstChild(n)
            if m then pcall(function() m:Destroy() end) end
        end
    end
end

local function moverFor(part, name, class)
    local m = part:FindFirstChild(name)
    if not m or not m:IsA(class) then
        if m then m:Destroy() end
        m = Instance.new(class)
        m.Name = name
        if class == "BodyVelocity" then
            m.MaxForce = Vector3.new(1e7, 1e7, 1e7)
        elseif class == "BodyPosition" then
            m.MaxForce = Vector3.new(1e7, 1e7, 1e7)
            m.P = 20000
            m.D = 1500
        end
        m.Parent = part
    end
    return m
end

local function antiGrav(parts)
    for _, p in next, parts do
        local f = moverFor(p, "BrookCarGrav", "BodyForce")
        f.Force = Vector3.new(0, workspace.Gravity * p:GetMass(), 0)
    end
end

local function dropAntiGrav(parts)
    for _, p in next, parts do
        local f = p:FindFirstChild("BrookCarGrav")
        if f then f:Destroy() end
    end
end

-- ---------------- grab car --------------------------------
local grab = { model = nil, hold = nil }

local function findCarNear(radius)
    local myRoot = getRoot()
    if not myRoot then return nil end
    local best, bestD
    for _, m in next, workspace:GetDescendants() do
        if m:IsA("Model") and m ~= getChar() then
            if m:FindFirstChildWhichIsA("VehicleSeat", true) then
                local ok, cf = pcall(function() return (m:GetBoundingBox()) end)
                if ok and cf then
                    local d = (cf.Position - myRoot.Position).Magnitude
                    if d <= radius and (not bestD or d < bestD) then
                        best, bestD = m, d
                    end
                end
            end
        end
    end
    return best
end

local function dropGrab(thrown, dir)
    local model = grab.model
    local parts = carPartsOf(model)
    if thrown and model then
        for _, p in next, parts do
            local bp = p:FindFirstChild("BrookCarPos")
            if bp then bp:Destroy() end
            local bv = moverFor(p, "BrookCarVel", "BodyVelocity")
            bv.Velocity = dir or Vector3.new(0, 120, 0)
        end
        task.delay(1.2, function()
            for _, p in next, parts do
                local bv = p:FindFirstChild("BrookCarVel")
                if bv then pcall(function() bv:Destroy() end) end
            end
        end)
    end
    if grab.hold then pcall(function() grab.hold:Destroy() end) end
    if model then
        for _, p in next, parts do
            local bp = p:FindFirstChild("BrookCarPos")
            if bp then pcall(function() bp:Destroy() end) end
            pcall(function() p.CanCollide = true end)
        end
    end
    grab.hold = nil
    grab.model = nil
end

local function grabCar(model)
    if not model then return false end
    dropGrab(false)
    local myRoot = getRoot()
    if not myRoot then return false end

    local hold = Instance.new("Part")
    hold.Name = "BrookHold"
    hold.Size = Vector3.new(1, 1, 1)
    hold.Transparency = 1
    hold.CanCollide = false
    hold.Massless = true
    hold.Anchored = false
    hold.Parent = workspace

    local weld = Instance.new("Weld")
    weld.Part0 = myRoot
    weld.Part1 = hold
    weld.C0 = CFrame.new(0, 1, -6)
    weld.Parent = hold

    grab.hold = hold
    grab.model = model
    return true
end

local function grabStep()
    if not (grab.model and grab.hold) then return end
    local parts = carPartsOf(grab.model)
    local base = grab.model.PrimaryPart
    if not base then base = parts[1] end
    if not base then return end

    local bp = moverFor(base, "BrookCarPos", "BodyPosition")
    bp.Position = grab.hold.Position
    bp.MaxForce = Vector3.new(1e7, 1e7, 1e7)

    for _, p in next, parts do p.CanCollide = false end
    antiGrav(parts)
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
-- BROOK API  (exposed as getgenv().Brook)
-- ============================================================
local Brook = { _version = "1.0" }

Brook.Money     = {}
Brook.Job       = {}
Brook.House     = {}
Brook.Car       = {}
Brook.Inventory = {}
Brook.Social    = {}
Brook.Util      = {}
Brook.Debug     = {}

-- ---------- remote index ------------------------------------
local rList, rMap = nil, nil

local function buildRemoteIndex()
    if rList then return end
    rList, rMap = {}, {}
    for _, d in next, game:GetDescendants() do
        if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then
            rList[#rList + 1] = d
            local k = d.Name:lower()
            if not rMap[k] then rMap[k] = d end
        end
    end
end

local function findRemote(...)
    buildRemoteIndex()
    local words = { ... }
    for _, w in next, words do
        local k = tostring(w):lower()
        for _, r in next, rList do
            if r.Name:lower():find(k, 1, true) then return r end
        end
    end
    return nil
end

local function invoke(keywords, ...)
    local r = findRemote(table.unpack(keywords))
    if not r then
        return nil, "remote nao encontrado: " .. table.concat(keywords, "/")
    end
    local args = { ... }
    local ok, res = pcall(function()
        if r:IsA("RemoteEvent") then
            r:FireServer(table.unpack(args))
            return true
        end
        return r:InvokeServer(table.unpack(args))
    end)
    if not ok then return nil, "falha ao chamar " .. r.Name end
    return res == nil and true or res
end

-- ---------- money -------------------------------------------
function Brook.Money.Get()
    local stats = LP:FindFirstChild("leaderstats")
    if stats then
        for _, v in next, stats:GetChildren() do
            local n = v.Name:lower()
            if n:find("cash") or n:find("money") then return v.Value end
        end
    end
    return nil, "saldo nao exposto ao cliente (nao existe leaderstat)"
end

function Brook.Money.ClaimDaily()
    return invoke({ "daily", "claim", "reward", "login" })
end

function Brook.Money.ClaimSalary()
    return invoke({ "salary", "paycheck", "wage" })
end

function Brook.Money.SellAll()
    return invoke({ "sellall", "sell" })
end

function Brook.Money.Transfer(plr, amount)
    return invoke({ "transfer", "give", "pay" }, plr, amount)
end

function Brook.Money.Deposit(amount)
    return invoke({ "deposit", "bank" }, amount)
end

function Brook.Money.Withdraw(amount)
    return invoke({ "withdraw", "bank" }, amount)
end

-- ---------- job ---------------------------------------------
function Brook.Job.GetCurrent()
    return nil, "emprego nao exposto ao cliente"
end

function Brook.Job.Apply(name)
    return invoke({ "apply", "job", "hire" }, name)
end

function Brook.Job.ClockIn()
    return invoke({ "clock", "shift", "work" })
end

function Brook.Job.Quit()
    return invoke({ "quit", "resign", "leavejob" })
end

function Brook.Job.CompleteTask(id)
    return invoke({ "task", "complete" }, id)
end

-- ---------- prompt farming (real) ---------------------------
local function promptsNear(radius, keywords)
    local out = {}
    local root = getRoot()
    if not root then return out end
    for _, d in next, workspace:GetDescendants() do
        if d:IsA("ProximityPrompt") then
            local host = d.Parent
            if host and host:IsA("BasePart") then
                local dist = (host.Position - root.Position).Magnitude
                if dist <= radius then
                    local okName = true
                    if keywords then
                        okName = nameHasAny(d.Name .. " " .. host.Name, keywords)
                    end
                    if okName then out[#out + 1] = { prompt = d, part = host, dist = dist } end
                end
            end
        end
    end
    table.sort(out, function(a, b) return a.dist < b.dist end)
    return out
end

function nameHasAny(text, words)
    local t = text:lower()
    for _, w in next, words do
        if t:find(w:lower(), 1, true) then return true end
    end
    return false
end

local function firePrompt(p)
    pcall(function() p:InputHoldBegin() end)
    task.wait(0.08)
    pcall(function() p:InputHoldEnd() end)
end

local autoWorkOn = false
local autoWorkTask = nil

function Brook.Job.AutoWork(keywords, radius)
    if autoWorkOn then return true end
    autoWorkOn = true
    autoWorkTask = task.spawn(function()
        while autoWorkOn do
            local list = promptsNear(radius or 200, keywords)
            for _, item in next, list do
                if not autoWorkOn then break end
                local root = getRoot()
                if root then
                    root.CFrame = item.part.CFrame * CFrame.new(0, 3, 0)
                    task.wait(0.08)
                    firePrompt(item.prompt)
                    task.wait(0.35)
                end
            end
            task.wait(0.5)
        end
    end)
    return true
end

function Brook.Job.StopAutoWork()
    autoWorkOn = false
    return true
end

-- ---------- house -------------------------------------------
function Brook.House.Get() return nil, "nao exposto" end
function Brook.House.Buy(id) return invoke({ "buyhouse", "housebuy" }, id) end
function Brook.House.PayRent() return invoke({ "rent", "payrent" }) end
function Brook.House.Lock() return invoke({ "lock", "door" }) end
function Brook.House.Furnish(id, pos) return invoke({ "furnish", "place" }, id, pos) end
function Brook.House.Invite(plr) return invoke({ "invite", "house" }, plr) end

-- ---------- car ---------------------------------------------
function Brook.Car.List()
    local out = {}
    for _, m in next, workspace:GetDescendants() do
        if m:IsA("Model") and m:FindFirstChildWhichIsA("VehicleSeat", true) then
            out[#out + 1] = m.Name
        end
    end
    return out
end

function Brook.Car.Spawn(id) return invoke({ "spawncar", "carspawn", "vehicle" }, id) end
function Brook.Car.Despawn() return invoke({ "despawn", "removecar" }) end
function Brook.Car.Repair() return invoke({ "repair", "fixcar" }) end
function Brook.Car.Refuel() return invoke({ "refuel", "gas", "fuel" }) end

function Brook.Car.DriveTo(pos)
    local model = getVehicle()
    if not model then return nil, "nao estou em um carro" end
    local base = model.PrimaryPart
    if not base then return nil, "carro sem PrimaryPart" end
    local bp = moverFor(base, "BrookCarPos", "BodyPosition")
    bp.Position = pos
    return true
end

-- ---------- inventory ---------------------------------------
function Brook.Inventory.List()
    local backpack = LP:FindFirstChild("Backpack")
    local out = {}
    if backpack then
        for _, t in next, backpack:GetChildren() do
            if t:IsA("Tool") then out[#out + 1] = t.Name end
        end
    end
    local char = getChar()
    if char then
        for _, t in next, char:GetChildren() do
            if t:IsA("Tool") then out[#out + 1] = t.Name .. " (equipado)" end
        end
    end
    return out
end

function Brook.Inventory.Use(id) return invoke({ "use", "consume" }, id) end
function Brook.Inventory.Equip(id)
    local backpack = LP:FindFirstChild("Backpack")
    local hum = getHum()
    if backpack and hum then
        local tool = backpack:FindFirstChild(id)
        if tool then
            hum:EquipTool(tool)
            return true
        end
    end
    return nil, "tool nao encontrada"
end
function Brook.Inventory.Drop(id, count) return invoke({ "drop", "dropitem" }, id, count) end
function Brook.Inventory.Give(plr, id, count) return invoke({ "giveitem", "trade" }, plr, id, count) end

-- ---------- social ------------------------------------------
function Brook.Social.Emote(name)
    local char = getChar()
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        pcall(function() hum:ChangeState(Enum.HumanoidStateType.Landed) end)
    end
    return invoke({ "emote", "dance" }, name)
end
function Brook.Social.Sit()
    local hum = getHum()
    if hum then hum.Sit = true return true end
    return nil, "sem humanoid"
end
function Brook.Social.Sleep()
    local hum = getHum()
    if hum then hum.Sit = true return true end
    return nil, "sem humanoid"
end
function Brook.Social.Hug(plr) return invoke({ "hug", "hugplayer" }, plr) end
function Brook.Social.Kiss(plr) return invoke({ "kiss" }, plr) end
function Brook.Social.Call(plr) return invoke({ "call", "phone" }, plr) end

-- ---------- util --------------------------------------------
local waypointMap = {}

function Brook.Util.TeleportTo(pos)
    local root = getRoot()
    if not root then return nil, "sem char" end
    root.CFrame = CFrame.new(pos)
    return true
end

function Brook.Util.TeleportToPlayer(plr)
    local tr = rootOf(plr)
    if not tr then return nil, "player sem root" end
    getRoot().CFrame = tr.CFrame * CFrame.new(0, 0, 3)
    return true
end

function Brook.Util.SetWaypoint(name)
    local root = getRoot()
    if root then
        waypointMap[name] = root.CFrame
        return true
    end
    return nil, "sem char"
end

function Brook.Util.TeleportToWaypoint(name)
    local cf = waypointMap[name]
    if not cf then return nil, "waypoint nao existe: " .. tostring(name) end
    getRoot().CFrame = cf
    return true
end

function Brook.Util.WaypointList()
    local out = {}
    for k in next, waypointMap do out[#out + 1] = k end
    return out
end

function Brook.Util.Noclip(enable)
    S.Noclip = enable and true or false
    return true
end

function Brook.Util.Fly(enable)
    S.Fly = enable and true or false
    return true
end

function Brook.Util.Speed(v) S.WalkSpeed = v return true end
function Brook.Util.Jump(v) S.JumpPower = v return true end

function Brook.Util.GodMode(enable)
    S.GodMode = enable and true or false
    return true
end

function Brook.Util.InfStamina(enable)
    S.InfStamina = enable and true or false
    return true
end

function Brook.Util.AutoHeal()
    local hum = getHum()
    if hum and hum.Health < hum.MaxHealth then
        hum.Health = hum.MaxHealth
        return true
    end
    return false
end

function Brook.Util.AutoEat()
    return Brook.Job.AutoWork({ "eat", "food", "pizza", "burger", "drink" }, 60)
end

function Brook.Util.AutoPayRent()
    return invoke({ "rent", "payrent" })
end

function Brook.Util.AutoRefuel()
    return invoke({ "refuel", "gas" })
end

function Brook.Util.PartyTeleport()
    local root = getRoot()
    if not root then return nil, "sem char" end
    return invoke({ "teleport", "bring" })
end

function Brook.Util.EmoteLoop(enable)
    S.EmoteLoop = enable and true or false
    return true
end

function Brook.Util.MoneyTracker()
    local last = Brook.Money.Get()
    if type(last) ~= "number" then return nil, "saldo nao legivel" end
    task.delay(60, function()
        local now = Brook.Money.Get()
        if type(now) == "number" then
            notify("ganho/min: " .. (now - last))
        end
    end)
    return true
end

function Brook.Util.SafeFarm()
    local root = getRoot()
    if not root then return nil, "sem char" end
    for _, plr in next, Players:GetPlayers() do
        if plr ~= LP then
            local tr = rootOf(plr)
            if tr and (tr.Position - root.Position).Magnitude < 40 then
                return nil, "player por perto: " .. plr.Name
            end
        end
    end
    return true
end

-- ---------- debug -------------------------------------------
function Brook.Debug.ListRemotes()
    buildRemoteIndex()
    local out = {}
    for _, r in next, rList do out[#out + 1] = r.Name end
    table.sort(out)
    return out
end

function Brook.Debug.FindRemote(word)
    local r = findRemote(word)
    if r then return r:GetFullName() end
    return nil, "nao encontrado"
end

function Brook.Debug.DumpPrompts(radius)
    local list = promptsNear(radius or 50)
    local out = {}
    for _, item in next, list do
        out[#out + 1] = item.prompt.Name .. " @ " .. item.part.Name
    end
    return out
end

genv().Brook = Brook

-- ============================================================
-- CARRY / SNIFFER
-- ============================================================
local unpackFn = table.unpack or unpack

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
        if d:IsA("ProximityPrompt") and nameHas(d.Name, words) then return d end
    end
    return nil
end

local allRemotes = nil
local function remoteList()
    if allRemotes then return allRemotes end
    allRemotes = {}
    for _, d in next, game:GetDescendants() do
        if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then
            allRemotes[#allRemotes + 1] = d
        end
    end
    return allRemotes
end

local function namedRemotes()
    local out = {}
    for _, r in next, remoteList() do
        if nameHas(r.Name, CARRY_WORDS) or nameHas(r.Name, RELEASE_WORDS) then
            out[#out + 1] = r
        end
    end
    return out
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

local function remapArg(a, plr)
    if typeof(a) == "Instance" then
        if a:IsA("Player") then return plr end
        if a:IsA("Model") and a:FindFirstChildOfClass("Humanoid") then return plr.Character end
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
    local cap = genv().BrookCapture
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

-- dispara TODOS os remotes com o alvo: e o que faz funcionar quando
-- o nome do remote do jogo nao e conhecido
local function bruteCarry(plr)
    local tChar = plr.Character
    local hrp = tChar and tChar:FindFirstChild("HumanoidRootPart")
    local fired = 0
    for _, r in next, remoteList() do
        pcall(function()
            if r:IsA("RemoteEvent") then
                r:FireServer(plr)
                r:FireServer(tChar)
                if hrp then r:FireServer(hrp) end
            end
        end)
        fired = fired + 1
        if fired % 60 == 0 then task.wait() end
    end
    return fired
end

local function attemptCarry(plr)
    local myRoot = rootOf(LP)
    local tr = rootOf(plr)
    if not (myRoot and tr) then return "alvo sem root" end

    if (myRoot.Position - tr.Position).Magnitude > 7 then
        myRoot.CFrame = tr.CFrame * CFrame.new(0, 0, 1.8)
        RunService.Heartbeat:Wait()
    end

    local p = findPrompt(plr.Character, CARRY_WORDS)
    if p then
        firePrompt(p)
        return "prompt '" .. p.Name .. "'"
    end

    if replayCapture(plr) then
        if isCarrying(plr) then return "replay capturado" end
    end

    for _, r in next, namedRemotes() do
        pcall(function()
            if r:IsA("RemoteEvent") then
                r:FireServer(plr)
                r:FireServer(plr.Character)
            end
        end)
    end
    if isCarrying(plr) then return "remote por nome" end

    local n = bruteCarry(plr)
    return "brute: " .. n .. " remotes"
end

local function releaseCarry()
    local target = carryTarget
    carryTarget = nil
    local p = findPrompt(getChar(), RELEASE_WORDS)
    if p then firePrompt(p) end
    for _, r in next, namedRemotes() do
        pcall(function()
            if r:IsA("RemoteEvent") then
                r:FireServer(target)
                r:FireServer()
            end
        end)
    end
end

-- ============================================================
-- FLY PAD
-- ============================================================
local flyInput = { up = false, down = false, left = false, right = false }

local PadGui = Instance.new("ScreenGui")
PadGui.Name = "BrookPad"
PadGui.ResetOnSpawn = false
PadGui.IgnoreGuiInset = true
PadGui.DisplayOrder = 9998
if not pcall(function() PadGui.Parent = CoreGui end) then
    PadGui.Parent = LP:WaitForChild("PlayerGui")
end

local Pad = Instance.new("Frame")
Pad.Parent = PadGui
Pad.Size = UDim2.new(0, 150, 0, 150)
Pad.Position = UDim2.new(1, -170, 1, -200)
Pad.BackgroundTransparency = 1
Pad.Visible = false

local function padBtn(label, pos, key)
    local b = Instance.new("TextButton")
    b.Parent = Pad
    b.Size = UDim2.new(0, 46, 0, 46)
    b.Position = pos
    b.BackgroundColor3 = Color3.fromRGB(140, 100, 255)
    b.BackgroundTransparency = 0.45
    b.Text = label
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 20
    b.BorderSizePixel = 0
    b.AutoButtonColor = false
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(1, 0)
    c.Parent = b

    b.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            flyInput[key] = true
            b.BackgroundTransparency = 0.15
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    flyInput[key] = false
                    b.BackgroundTransparency = 0.45
                end
            end)
        end
    end)
    b.MouseButton1Up:Connect(function()
        flyInput[key] = false
        b.BackgroundTransparency = 0.45
    end)
    return b
end

padBtn("^", UDim2.new(0, 52, 0, 0), "up")
padBtn("v", UDim2.new(0, 52, 0, 104), "down")
padBtn("<", UDim2.new(0, 0, 0, 52), "left")
padBtn(">", UDim2.new(0, 104, 0, 52), "right")

local padHandle = Instance.new("TextButton")
padHandle.Parent = Pad
padHandle.Size = UDim2.new(0, 46, 0, 46)
padHandle.Position = UDim2.new(0, 52, 0, 52)
padHandle.BackgroundColor3 = Color3.fromRGB(60, 55, 85)
padHandle.BackgroundTransparency = 0.35
padHandle.Text = "::"
padHandle.TextColor3 = Color3.fromRGB(220, 215, 240)
padHandle.Font = Enum.Font.GothamBold
padHandle.TextSize = 16
padHandle.BorderSizePixel = 0
padHandle.AutoButtonColor = false
local padHandleCorner = Instance.new("UICorner")
padHandleCorner.CornerRadius = UDim.new(1, 0)
padHandleCorner.Parent = padHandle

if CFG.PadX and CFG.PadY then
    Pad.Position = UDim2.new(0, CFG.PadX, 0, CFG.PadY)
end

local padDrag, padDragStart, padDragPos
padHandle.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        padDrag = true
        padDragStart = input.Position
        padDragPos = Pad.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                padDrag = false
                CFG.PadX = Pad.Position.X.Offset
                CFG.PadY = Pad.Position.Y.Offset
            end
        end)
    end
end)

track(UserInputService.InputChanged:Connect(function(input)
    if not padDrag then return end
    if input.UserInputType ~= Enum.UserInputType.MouseMovement
    and input.UserInputType ~= Enum.UserInputType.Touch then return end
    local d = input.Position - padDragStart
    Pad.Position = UDim2.new(
        padDragPos.X.Scale, padDragPos.X.Offset + d.X,
        padDragPos.Y.Scale, padDragPos.Y.Offset + d.Y
    )
end))

-- cada pedido de pulo vira um degrau quando o hover esta ligado
track(UserInputService.JumpRequest:Connect(function()
    if not S.Hover or S.Fly then return end
    local hum = getHum()
    local root = getRoot()
    if not (hum and root) then return end
    if hum.FloorMaterial ~= Enum.Material.Air then return end
    local v = root.AssemblyLinearVelocity
    root.AssemblyLinearVelocity = Vector3.new(v.X, 40, v.Z)
end))

-- ============================================================
-- PAGES
-- ============================================================
local pPlayer = makeTab("player")
local pFly    = pPlayer
print("[brook] tab player -> " .. tostring(pPlayer ~= nil))
local pCar    = makeTab("car")
print("[brook] tab car -> " .. tostring(pCar ~= nil))
local pEsp    = makeTab("esp")
print("[brook] tab esp -> " .. tostring(pEsp ~= nil))
local pMisc   = makeTab("troll")
print("[brook] tab troll -> " .. tostring(pMisc ~= nil))
local pTp, pTroll, pExtra = pMisc, pMisc, pMisc
local pDash   = makeTab("configs")
local pConfig = pDash
print("[brook] tab configs -> " .. tostring(pDash ~= nil))

-- ---------------- PLAYER -----------------------------------
section(pPlayer, "player — movimento")
slider(pPlayer, "walkspeed", 16, 400, 16, function(v) S.WalkSpeed = v end)

section(pPlayer, "player — spin")
toggle(pPlayer, "spin ligado", false, function(v)
    Spin.Enabled = v
    notify(v and "girando" or "spin desligado")
end)
slider(pPlayer, "velocidade do spin", 1, 20, 5, function(v) Spin.Speed = v end)
slider(pPlayer, "jumppower", 50, 600, 50, function(v) S.JumpPower = v end)
toggle(pPlayer, "infinite jump", false, function(v) S.InfJump = v end)

section(pPlayer, "player — noclip")
toggle(pPlayer, "noclip paredes", false, function(v) S.Noclip = v end)
toggle(pPlayer, "afetar players carregados", false, function(v) S.NoclipCarry = v end)
slider(pPlayer, "noclip alcance", 2, 20, 6, function(v) S.NoclipRadius = v end)

section(pPlayer, "player — stealth")
toggle(pPlayer, "ghost (invisivel real)", false, function(v)
    if v then
        local hum = getHum()
        if hum then S._nd, S._hd = hum.NameDisplayDistance, hum.HealthDisplayDistance end
        ghostCache = {}
        S.Ghost = true
        local n = 0
        local char = getChar()
        if char then
            for _, d in next, char:GetDescendants() do
                if d:IsA("BasePart") then n = n + 1 end
            end
        end
        print("[brook] ghost on, " .. n .. " partes")
    else
        S.Ghost = false
        clearGhost()
    end
    notify("ghost " .. (v and "on" or "off"))
end)
toggle(pPlayer, "invisivel simples (local)", false, function(v) S.Invisible = v end)

section(pPlayer, "player — protecao")
toggle(pPlayer, "anti-fling", false, function(v) S.AntiFling = v end)
toggle(pPlayer, "anti-void", false, function(v) S.AntiVoid = v end)
toggle(pPlayer, "auto-afk", false, function(v) S.AutoAfk = v end)

-- ---------------- FLY --------------------------------------
section(pFly, "fly — voar")
toggle(pFly, "fly", false, function(v)
    S.Fly = v
    Pad.Visible = v
    if not v then
        flyInput.up, flyInput.down, flyInput.left, flyInput.right = false, false, false, false
    end
end)
slider(pFly, "velocidade", 10, 300, 60, function(v) S.FlySpeed = v end)
section(pFly, "fly — controle")
hint(pFly, "arrasta a alca do pad pra mover ele onde quiser.\n^ sobe   v desce   < > strafe")

section(pFly, "fly — pulo no ar")
toggle(pFly, "pular sem cair", false, function(v)
    S.Hover = v
    notify(v and "pula e fica no ar" or "gravidade normal")
end)
button(pFly, "subir um degrau", function()
    local root = getRoot()
    if not root then return end
    root.AssemblyLinearVelocity = Vector3.new(0, 40, 0)
end)
button(pFly, "descer um degrau", function()
    local root = getRoot()
    if not root then return end
    root.AssemblyLinearVelocity = Vector3.new(0, -18, 0)
end)
hint(pFly, "pula normal. nao desce mais, e cada pulo sobe um degrau.\nnao mexe no seu andar nem no estado do personagem.")

-- ---------------- CAR --------------------------------------
section(pCar, "speed")
toggle(pCar, "super speed", false, function(v) S.CarSpeed = v end)
slider(pCar, "speed value", 50, 600, 200, function(v) S.CarSpeedVal = v end)

section(pCar, "physics")
toggle(pCar, "car noclip (atravessa parede)", false, function(v) S.CarNoclip = v end)
toggle(pCar, "car float", false, function(v) S.CarFloat = v end)
toggle(pCar, "car no gravity", false, function(v) S.CarNoGrav = v end)
toggle(pCar, "car fly", false, function(v) S.CarFly = v end)
slider(pCar, "car fly speed", 1, 20, 5, function(v) S.CarFlySpeed = v end)
button(pCar, "reset car physics", function()
    S.CarSpeed, S.CarNoclip, S.CarFloat = false, false, false
    S.CarFly, S.CarNoGrav = false, false
    local model = getVehicle()
    if model then
        clearCarMovers(model)
        for _, p in next, carPartsOf(model) do p.CanCollide = true end
    end
    notify("carro resetado")
end)

section(pCar, "dirigir")

toggle(pCar, "dirigir com a camera", false, function(v)
    S.CarDrive = v
    local model = getVehicle()
    if not model then notify("senta num carro primeiro") end
end)
slider(pCar, "velocidade da direcao", 20, 300, 90, function(v) S.CarDriveSpeed = v end)
button(pCar, "TESTAR CARRO (ver no f9)", function()
    local model, seat = getVehicle()
    if not model then
        print("[brook] carro: nenhum. hum.SeatPart = " .. tostring(getHum() and getHum().SeatPart))
        notify("nao to em nenhum carro")
        return
    end
    local parts, anchored, scripts = 0, 0, 0
    for _, d in next, model:GetDescendants() do
        if d:IsA("BasePart") then
            parts = parts + 1
            if d.Anchored then anchored = anchored + 1 end
        elseif d:IsA("Script") or d:IsA("ModuleScript") then
            scripts = scripts + 1
        end
    end
    print("[brook] carro: " .. model.Name ..
        " | parts " .. parts ..
        " | anchored " .. anchored ..
        " | scripts " .. scripts ..
        " | seat " .. tostring(seat and seat.Name))
    local base = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
    if base then
        local ok, owner = pcall(function() return base:GetNetworkOwnership() end)
        print("[brook] carro: primary " .. base.Name .. " | owner " .. tostring(ok and owner or "?"))
    end
    notify("f9: " .. model.Name .. " / " .. parts .. " parts")
end)

section(pCar, "pegar carro na mao")
slider(pCar, "raio de busca", 5, 60, 12, function(v) S.GrabRadius = v end)
button(pCar, "PEGAR CARRO PERTO", function()
    local model = findCarNear(S.GrabRadius)
    if not model then return notify("nenhum carro no raio") end
    if grabCar(model) then notify("peguei: " .. model.Name) end
end)
button(pCar, "ARREMESSAR CARRO", function()
    if not grab.model then return notify("nao to segurando carro") end
    local cam = workspace.CurrentCamera
    dropGrab(true, cam.CFrame.LookVector * 450 + Vector3.new(0, 150, 0))
    notify("arremessei")
end)
button(pCar, "SOLTAR CARRO", function()
    dropGrab(false)
    notify("soltei")
end)
hint(pCar, "noclip do carro liga anti-gravidade automatico.\nsenao ele cai pelo chao.")

-- ---------------- ESP --------------------------------------
section(pEsp, "geral")
toggle(pEsp, "esp ligado", false, function(v)
    ESP.Enabled = v
    if not v then destroyESP() end
end)
if not hasDrawing then
    hint(pEsp, "executor sem Drawing API — box/esqueleto/tracer nao aparecem.")
end

section(pEsp, "elementos")
toggle(pEsp, "nick", true, function(v) ESP.Nick = v bumpESP() end)
toggle(pEsp, "distancia", true, function(v) ESP.Dist = v bumpESP() end)
toggle(pEsp, "barra de vida", false, function(v) ESP.Health = v bumpESP() end)
toggle(pEsp, "box 2d", true, function(v) ESP.Box2D = v bumpESP() end)
toggle(pEsp, "box 3d", false, function(v) ESP.Box3D = v bumpESP() end)
toggle(pEsp, "bordas L", false, function(v) ESP.Corners = v bumpESP() end)
toggle(pEsp, "esqueleto", true, function(v) ESP.Skeleton = v bumpESP() end)
toggle(pEsp, "tracer", false, function(v) ESP.Tracer = v bumpESP() end)
toggle(pEsp, "chams", false, function(v) ESP.Chams = v bumpESP() end)
toggle(pEsp, "flame", false, function(v) ESP.Flame = v bumpESP() end)

section(pEsp, "objetos")
toggle(pEsp, "npc esp", false, function(v) OBJ.Npc = v if not v then clearObjEsp() end end)
toggle(pEsp, "vehicle esp", false, function(v) OBJ.Vehicle = v if not v then clearObjEsp() end end)
toggle(pEsp, "item esp", false, function(v) OBJ.Item = v if not v then clearObjEsp() end end)
toggle(pEsp, "house esp", false, function(v) OBJ.House = v if not v then clearObjEsp() end end)

section(pEsp, "alcance")
slider(pEsp, "distancia maxima", 50, 2000, 600, function(v) ESP.MaxDist = v end)
slider(pEsp, "alcance objetos", 50, 1000, 400, function(v) OBJ.MaxDist = v end)

section(pEsp, "cores")

local function colorPicker(label, key)
    if MODE == "rayfield" then
        pcall(function()
            pEsp:CreateColorPicker({
                Name = label,
                Color = C[key],
                Callback = function(color)
                    C[key] = color
                    bumpESP()
                end,
            })
        end)
        return
    end

    local row = new("Frame", {
        Parent = pEsp, Size = UDim2.new(1, 0, 0, 26),
        BackgroundColor3 = PANEL, BorderSizePixel = 0, ZIndex = 5,
    })
    corner(row, 7)
    new("TextLabel", {
        Parent = row, Size = UDim2.new(1, -46, 1, 0), Position = UDim2.new(0, 12, 0, 0),
        BackgroundTransparency = 1, Text = label, TextColor3 = TXT,
        TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.Gotham, TextSize = 11, ZIndex = 5,
    })
    local sw = new("Frame", {
        Parent = row, Size = UDim2.new(0, 26, 0, 14), Position = UDim2.new(1, -34, 0.5, -7),
        BackgroundColor3 = C[key], BorderSizePixel = 0, ZIndex = 5,
    })
    corner(sw, 3)

    local function setch(i)
        return function(v)
            local c = C[key]
            local r = math.floor(c.R * 255)
            local g = math.floor(c.G * 255)
            local b = math.floor(c.B * 255)
            local n = math.floor(v)
            if i == 1 then r = n elseif i == 2 then g = n else b = n end
            C[key] = Color3.fromRGB(r, g, b)
            sw.BackgroundColor3 = C[key]
            bumpESP()
        end
    end
    slider(pEsp, "  R", 0, 255, math.floor(C[key].R * 255), setch(1))
    slider(pEsp, "  G", 0, 255, math.floor(C[key].G * 255), setch(2))
    slider(pEsp, "  B", 0, 255, math.floor(C[key].B * 255), setch(3))
end

colorPicker("cor da box", "box")
colorPicker("cor do nick", "nick")
colorPicker("cor da distancia", "dist")
colorPicker("cor do esqueleto", "skel")
colorPicker("cor do tracer", "tracer")
colorPicker("cor da vida", "hp")
colorPicker("cor do flame", "flame")

section(pEsp, "mundo")
toggle(pEsp, "fullbright", false, function(v)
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

-- ---------------- TP ---------------------------------------
local tpSelected = nil

section(pTp, "teleporte — players")

local tpTarget

button(pTp, "ESCOLHER PLAYER", function()
    local names = {}
    for _, p in next, Players:GetPlayers() do
        if p ~= LP then names[#names + 1] = p.Name end
    end
    table.sort(names)
    pickModal("teleportar para", names, function(name)
        local plr = Players:FindFirstChild(name)
        if not plr then return notify("player saiu") end
        local tr = rootOf(plr)
        if tr then
            tpTo(tr.CFrame * CFrame.new(0, 0, 3))
            notify("tp: " .. name)
        else
            notify("sem personagem")
        end
    end)
end)

section(pTp, "teleporte — posicao")
button(pTp, "teleportar pra mira (camera)", function() tpTo(CFrame.new(aimPosition())) end)
button(pTp, "salvar waypoint aqui", function()
    local root = getRoot()
    if root then
        waypoints[#waypoints + 1] = root.CFrame
        if #waypoints > 6 then table.remove(waypoints, 1) end
        notify("waypoint salvo")
    end
end)
button(pTp, "ir pro ultimo waypoint", function()
    if waypoints[#waypoints] then tpTo(waypoints[#waypoints]) end
end)

-- ---------------- TROLL ------------------------------------
local trollSelected = nil
local selLbl

local function selectPlayer(plr)
    trollSelected = plr
    if selLbl then
        selLbl.Text = plr and ("alvo: " .. plr.Name) or "alvo: nenhum"
    end
end

section(pTroll, "troll — escolher alvo")

if MODE == "custom" then
    selLbl = new("TextLabel", {
        Parent = pTroll, Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1,
        Text = "alvo: nenhum", TextColor3 = MUTED,
        TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.GothamBold, TextSize = 11, ZIndex = 5,
    })
end

button(pTroll, "ESCOLHER PLAYER", function()
    local names = {}
    for _, p in next, Players:GetPlayers() do
        if p ~= LP then names[#names + 1] = p.Name end
    end
    table.sort(names)
    pickModal("escolher alvo", names, function(name)
        local plr = Players:FindFirstChild(name)
        if not plr then return notify("player saiu") end
        selectPlayer(plr)
        notify("alvo: " .. name)
    end)
end)

section(pTroll, "troll — acoes")

local gridTroll
if MODE == "custom" then
    gridTroll = new("Frame", {
        Parent = pTroll, Size = UDim2.new(1, 0, 0, 170),
        BackgroundTransparency = 1, ZIndex = 5,
    })
    new("UIGridLayout", {
        Parent = gridTroll,
        CellSize = UDim2.new(0, 128, 0, 30),
        CellPadding = UDim2.new(0, 4, 0, 4),
        SortOrder = Enum.SortOrder.LayoutOrder,
    })
end

local function actBtn(label, fn)
    local function wrapped()
        if not trollSelected then return notify("seleciona um player") end
        local ok, err = pcall(fn)
        if not ok then notify("erro: " .. tostring(err)) end
    end

    if MODE == "rayfield" then
        return button(pTroll, label, wrapped)
    end

    local b = new("TextButton", {
        Parent = gridTroll, BackgroundColor3 = PANEL2, Text = label, TextColor3 = TXT,
        Font = Enum.Font.GothamMedium, TextSize = 10, BorderSizePixel = 0,
        AutoButtonColor = false, ZIndex = 5,
    })
    corner(b, 7)
    new("UIStroke", { Parent = b, Color = ACCENT, Thickness = 1, Transparency = 0.7 })
    b.MouseButton1Click:Connect(wrapped)
    return b
end

actBtn("tp pra ele", function()
    local tr = rootOf(trollSelected)
    if tr then
        tpTo(tr.CFrame * CFrame.new(0, 0, 3))
        notify("tp: " .. trollSelected.Name)
    end
end)
actBtn("seguir", function()
    S.FollowTarget = trollSelected
    S.OrbitTarget = nil
    notify("seguindo")
end)
actBtn("orbitar", function()
    S.OrbitTarget = trollSelected
    S.FollowTarget = nil
    notify("orbitando")
end)
actBtn("parar de seguir", function()
    S.FollowTarget = nil
    S.OrbitTarget = nil
    notify("parei")
end)
actBtn("fling (ram)", function()
    local tr = rootOf(trollSelected)
    local myRoot = rootOf(LP)
    local myChar = getChar()
    if not (tr and myRoot) then return notify("sem root") end
    for _, d in next, myChar:GetDescendants() do
        if d:IsA("BasePart") then d.CanCollide = true end
    end
    myRoot.CFrame = tr.CFrame * CFrame.new(0, 0, 0.6)
    for _ = 1, 25 do
        myRoot.AssemblyAngularVelocity = Vector3.new(5e4, 5e4, 5e4)
        myRoot.AssemblyLinearVelocity = Vector3.new(math.random(-60, 60), 12, math.random(-60, 60))
        RunService.Heartbeat:Wait()
    end
    myRoot.AssemblyAngularVelocity = Vector3.zero
    notify("fling aplicado")
end)
actBtn("fling aura", function()
    local myRoot = rootOf(LP)
    if not myRoot then return end
    local n = 0
    for _, plr in next, Players:GetPlayers() do
        if plr ~= LP then
            local tr = rootOf(plr)
            if tr and (tr.Position - myRoot.Position).Magnitude <= S.AuraRadius then
                n = n + 1
                myRoot.CFrame = tr.CFrame * CFrame.new(0, 0, 1.0)
                for _ = 1, 8 do
                    myRoot.AssemblyAngularVelocity = Vector3.new(5e4, 5e4, 5e4)
                    RunService.Heartbeat:Wait()
                end
                myRoot.AssemblyAngularVelocity = Vector3.zero
            end
        end
    end
    notify("aura: " .. n .. " players")
end)
actBtn("copiar aparencia", function()
    local myChar = getChar()
    local tChar = trollSelected.Character
    local myHum = getHum()
    local tHum = tChar and tChar:FindFirstChildOfClass("Humanoid")
    if not (myChar and tChar and myHum and tHum) then return notify("faltou char") end
    local ok = false
    pcall(function()
        myHum:ApplyDescription(tHum:GetAppliedDescription())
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
        end)
    end
    notify(ok and "aparencia: description" or "aparencia: roupa/cor")
end)
actBtn("spectate", function()
    local tHum = trollSelected.Character and trollSelected.Character:FindFirstChildOfClass("Humanoid")
    if tHum then
        workspace.CurrentCamera.CameraSubject = tHum
        workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
        notify("camera em " .. trollSelected.Name)
    end
end)
actBtn("camera voltar", function()
    local myHum = getHum()
    if myHum then workspace.CurrentCamera.CameraSubject = myHum end
    notify("camera de volta")
end)

section(pTroll, "liberar — casas")

local doorCache = {}

local function scanByWords(words)
    local out = {}
    for _, d in next, workspace:GetDescendants() do
        if d:IsA("Model") then
            local n = d.Name:lower()
            for _, w in next, words do
                if n:find(w) then
                    local ok, piv = pcall(function() return d:GetPivot().Position end)
                    if ok and piv then out[#out + 1] = { model = d, pos = piv } end
                    break
                end
            end
        end
    end
    return out
end

local function nearest(list, myPos)
    local best, bd = nil, math.huge
    for _, h in next, list do
        local d = (h.pos - myPos).Magnitude
        if d < bd then bd, best = d, h end
    end
    return best
end

button(pTroll, "ENTRAR NA CASA MAIS PROXIMA", function()
    local root = getRoot()
    if not root then return end
    local list = scanByWords({ "house", "home", "mansion", "casa", "apartment" })
    local best = nearest(list, root.Position)
    if not best then return notify("nenhuma casa encontrada") end
    tpTo(CFrame.new(best.pos + Vector3.new(0, 6, 0)))
    notify("dentro de: " .. best.model.Name)
end)

button(pTroll, "ESCOLHER CASA", function()
    local root = getRoot()
    if not root then return end
    local list = scanByWords({ "house", "home", "mansion", "casa", "apartment" })
    table.sort(list, function(a, b) return a.model.Name < b.model.Name end)
    local names = {}
    for i, h in next, list do names[i] = h.model.Name .. "  #" .. i end
    pickModal("casas", names, function(pick)
        local i = tonumber(pick:match("#(%d+)$"))
        local h = i and list[i]
        if h then
            tpTo(CFrame.new(h.pos + Vector3.new(0, 6, 0)))
            notify("ir: " .. h.model.Name)
        end
    end)
end)

toggle(pTroll, "destrancar portas", false, function(v)
    if v then
        for _, d in next, workspace:GetDescendants() do
            if d:IsA("BasePart") then
                local n = d.Name:lower()
                if n:find("door") or n:find("porta") or n:find("gate") then
                    if doorCache[d] == nil then doorCache[d] = d.CanCollide end
                    d.CanCollide = false
                end
            end
        end
        notify("portas destrancadas")
    else
        for obj, c in next, doorCache do
            if obj.Parent then pcall(function() obj.CanCollide = c end) end
        end
        doorCache = {}
        notify("portas normais")
    end
end)

section(pTroll, "liberar — carros")

local function scanSeats()
    local out = {}
    for _, d in next, workspace:GetDescendants() do
        if d:IsA("VehicleSeat") then
            local model = d:FindFirstAncestorOfClass("Model")
            out[#out + 1] = {
                seat = d,
                pos = d.Position,
                name = model and model.Name or d.Name,
            }
        end
    end
    return out
end

button(pTroll, "ENTRAR NO CARRO MAIS PROXIMO", function()
    local root = getRoot()
    if not root then return end
    local best = nearest(scanSeats(), root.Position)
    if not best then return notify("nenhum carro na cena") end
    tpTo(best.seat.CFrame * CFrame.new(0, 3, 0))
    notify("carro: " .. best.name)
end)

button(pTroll, "ESCOLHER CARRO", function()
    local root = getRoot()
    if not root then return end
    local list = scanSeats()
    table.sort(list, function(a, b) return a.name < b.name end)
    local names = {}
    for i, c in next, list do names[i] = c.name .. "  #" .. i end
    pickModal("carros", names, function(pick)
        local i = tonumber(pick:match("#(%d+)$"))
        local c = i and list[i]
        if c and c.seat.Parent then
            tpTo(c.seat.CFrame * CFrame.new(0, 3, 0))
            notify("carro: " .. c.name)
        end
    end)
end)

section(pTroll, "liberar — spawnar carro")

local function vehicleModels()
    local seen, out = {}, {}
    for _, d in next, workspace:GetDescendants() do
        if d:IsA("VehicleSeat") then
            local model = d:FindFirstAncestorOfClass("Model")
            if model and not seen[model.Name] then
                seen[model.Name] = true
                out[#out + 1] = model
            end
        end
    end
    table.sort(out, function(a, b) return a.Name < b.Name end)
    return out
end

local function spawnVehicle(template)
    local root = getRoot()
    if not root then return nil end

    local clone = template:Clone()
    for _, d in next, clone:GetDescendants() do
        if d:IsA("Script") or d:IsA("LocalScript") or d:IsA("ModuleScript") then
            d:Destroy()
        end
    end
    for _, d in next, clone:GetDescendants() do
        if d:IsA("BasePart") then
            d.Anchored = false
            d.CanCollide = true
            pcall(function() d:SetNetworkOwner(nil) end)
        end
    end

    clone:PivotTo(root.CFrame * CFrame.new(0, 2, -12))
    clone.Parent = workspace

    for _, d in next, clone:GetDescendants() do
        if d:IsA("VehicleSeat") then
            task.wait(0.15)
            tpTo(d.CFrame * CFrame.new(0, 3, 0))
            break
        end
    end
    return clone
end

button(pTroll, "SPAWNAR CARRO (modelo mais proximo)", function()
    local root = getRoot()
    if not root then return end
    local list = vehicleModels()
    if #list == 0 then return notify("nenhum modelo de carro na cena") end
    local best, bd = nil, math.huge
    for _, m in next, list do
        local ok, piv = pcall(function() return m:GetPivot().Position end)
        if ok and piv then
            local d = (piv - root.Position).Magnitude
            if d < bd then bd, best = d, m end
        end
    end
    if not best then return end
    local c = spawnVehicle(best)
    notify(c and ("spawnado: " .. best.Name) or "falhou")
end)

button(pTroll, "ESCOLHER CARRO PRA SPAWNAR", function()
    local list = vehicleModels()
    if #list == 0 then return notify("nenhum modelo de carro na cena") end
    local names = {}
    for i, m in next, list do names[i] = m.Name .. "  #" .. i end
    pickModal("spawnar carro", names, function(pick)
        local i = tonumber(pick:match("#(%d+)$"))
        local m = i and list[i]
        if not m then return end
        local c = spawnVehicle(m)
        notify(c and ("spawnado: " .. m.Name) or "falhou")
    end)
end)

hint(pTroll, "o carro spawnado e seu (criado no cliente), entao os outros nao veem.\nvoce senta nele automaticamente. usa o fly/noclip de carro pra mover.")

hint(pTroll, "vip e compras de carro/casa sao do servidor (gamepass e saldo real).\nessas funcoes te levam pra dentro e abrem as portas de verdade, sem comprar.")

section(pTroll, "troll — ajuste")
slider(pTroll, "aura alcance", 5, 100, 25, function(v) S.AuraRadius = v end)


-- ---------------- EXTRA ------------------------------------
section(pExtra, "extras — crosshair")
toggle(pExtra, "crosshair custom", false, function(v)
    CH.Enabled = v
    if v then
        buildCrosshair()
        showCross(true)
    else
        showCross(false)
    end
end)
slider(pExtra, "tamanho", 4, 40, 10, function(v) CH.Size = v if CH.Enabled then refreshCrosshair() end end)
slider(pExtra, "gap", 0, 20, 4, function(v) CH.Gap = v if CH.Enabled then refreshCrosshair() end end)
slider(pExtra, "espessura", 1, 5, 2, function(v) CH.Thick = v if CH.Enabled then refreshCrosshair() end end)
slider(pExtra, "cor R", 0, 255, 140, function(v)
    CHColor = Color3.fromRGB(v, CHColor.G * 255, CHColor.B * 255)
    if CH.Enabled then refreshCrosshair() end
end)
slider(pExtra, "cor G", 0, 255, 100, function(v)
    CHColor = Color3.fromRGB(CHColor.R * 255, v, CHColor.B * 255)
    if CH.Enabled then refreshCrosshair() end
end)
slider(pExtra, "cor B", 0, 255, 255, function(v)
    CHColor = Color3.fromRGB(CHColor.R * 255, CHColor.G * 255, v)
    if CH.Enabled then refreshCrosshair() end
end)

section(pExtra, "extras — camera")
toggle(pExtra, "fov changer", false, function(v)
    local cam = workspace.CurrentCamera
    if v then
        FOV.Old = cam and cam.FieldOfView or 70
        FOV.Enabled = true
    else
        FOV.Enabled = false
    end
    applyFov()
end)
slider(pExtra, "fov", 40, 120, 70, function(v)
    FOV.Value = v
    if FOV.Enabled then applyFov() end
end)



section(pExtra, "extras — auto work")
button(pExtra, "AUTOWORK (prompts perto)", function()
    Brook.Job.AutoWork({ "work", "job", "order", "cook", "deliver", "serve" }, 120)
    notify("autowork ligado")
end)
button(pExtra, "PARAR autowork", function()
    Brook.Job.StopAutoWork()
    notify("autowork parado")
end)
slider(pExtra, "auto eat raio", 20, 200, 60, function(v) S.AutoEatRadius = v end)
button(pExtra, "auto eat on", function()
    Brook.Util.AutoEat()
    notify("procurando comida perto")
end)

section(pExtra, "extras — brook api")
button(pExtra, "contar remotes do jogo", function()
    local list = Brook.Debug.ListRemotes()
    notify(#list .. " remotes encontrados")
end)
button(pExtra, "listar prompts perto", function()
    local list = Brook.Debug.DumpPrompts(30)
    notify(#list .. " prompts (print no console)")
    for _, v in next, list do print(v) end
end)
button(pExtra, "ver saldo (Money.Get)", function()
    local v, err = Brook.Money.Get()
    notify(v and ("saldo: " .. tostring(v)) or ("erro: " .. tostring(err)))
end)
button(pExtra, "claim daily", function()
    local ok, err = Brook.Money.ClaimDaily()
    notify(ok and "daily enviado" or ("erro: " .. tostring(err)))
end)
hint(pExtra, "todo Brook.* esta em getgenv().Brook\nex: Brook.Debug.ListRemotes()")


-- ---------------- DASHBOARD --------------------------------
local Dash = { acc = 0 }

local function dashRow(label)
    if MODE == "custom" then
        local r = new("Frame", {
            Parent = pDash, Size = UDim2.new(1, 0, 0, 26),
            BackgroundColor3 = PANEL, BorderSizePixel = 0, ZIndex = 5,
        })
        corner(r, 6)
        new("TextLabel", {
            Parent = r, Size = UDim2.new(0, 116, 1, 0), Position = UDim2.new(0, 10, 0, 0),
            BackgroundTransparency = 1, Text = label, TextColor3 = MUTED,
            TextXAlignment = Enum.TextXAlignment.Left,
            Font = Enum.Font.Gotham, TextSize = 10, ZIndex = 5,
        })
        local v = new("TextLabel", {
            Parent = r, Size = UDim2.new(1, -136, 1, 0), Position = UDim2.new(0, 126, 0, 0),
            BackgroundTransparency = 1, Text = "-", TextColor3 = TXT,
            TextXAlignment = Enum.TextXAlignment.Right,
            Font = Enum.Font.GothamBold, TextSize = 10, ZIndex = 5,
        })
        return { set = function(t) v.Text = tostring(t) end }
    end
    local para = pDash:CreateParagraph({ Title = label, Content = "-" })
    return {
        set = function(t)
            pcall(function() para:Set({ Title = label, Content = tostring(t) }) end)
        end,
    }
end

section(pDash, "dados — voce")
local dName  = dashRow("nome")
local dUser  = dashRow("usuario")
local dId    = dashRow("user id")
local dAge   = dashRow("conta")
local dHp    = dashRow("vida")
local dSpeed = dashRow("walkspeed")
local dPos   = dashRow("posicao")
local dCash  = dashRow("saldo")

section(pDash, "dados — servidor")
local dPlayers = dashRow("players")
local dPing    = dashRow("ping")
local dFps     = dashRow("fps")
local dPhys    = dashRow("physics fps")
local dUp      = dashRow("sessao")
local dJob     = dashRow("server id")

local statsService = game:GetService("Stats")
local fpsFrames, fpsLast, fpsVal = 0, os.clock(), 0
local startedAt = os.clock()

local function pingText()
    local ok, item = pcall(function()
        return statsService.Network.ServerStatsItem["Data Ping"]
    end)
    if ok and item then
        local ok2, v = pcall(function() return item:GetValueString() end)
        if ok2 and v then return v end
    end
    return "n/d"
end

local function dashUpdate()
    dName.set(LP.DisplayName)
    dUser.set("@" .. LP.Name)
    dId.set(LP.UserId)
    dAge.set(LP.AccountAge .. " dias")

    local hum = getHum()
    local root = getRoot()
    if hum then
        dHp.set(math.floor(hum.Health) .. "/" .. math.floor(hum.MaxHealth))
        dSpeed.set(math.floor(hum.WalkSpeed))
    end
    if root then
        local pp = root.Position
        dPos.set(string.format("%d, %d, %d", math.floor(pp.X), math.floor(pp.Y), math.floor(pp.Z)))
    end

    local cash = Brook.Money.Get()
    dCash.set(cash and tostring(cash) or "n/d")

    dPlayers.set(#Players:GetPlayers() .. "/" .. Players.MaxPlayers)
    dPing.set(pingText())
    dFps.set(fpsVal)
    local okPhys, phys = pcall(function() return workspace:GetRealPhysicsFPS() end)
    dPhys.set(okPhys and math.floor(phys) or "n/d")
    local secs = math.floor(os.clock() - startedAt)
    dUp.set(string.format("%02d:%02d", math.floor(secs / 60), secs % 60))
    local job = game.JobId
    dJob.set((job and job ~= "") and job:sub(1, 8) or "studio")
end

track(RunService.RenderStepped:Connect(function(dt)
    fpsFrames = fpsFrames + 1
    local now = os.clock()
    if now - fpsLast >= 1 then
        fpsVal = math.floor(fpsFrames / (now - fpsLast))
        fpsFrames = 0
        fpsLast = now
    end
    Dash.acc = Dash.acc + dt
    if Dash.acc >= 0.5 then
        Dash.acc = 0
        pcall(dashUpdate)
    end
end))

button(pDash, "atualizar agora", function()
    dashUpdate()
    notify("atualizado")
end)

section(pDash, "dados — aliados")
button(pDash, "ESCOLHER ALIADOS", function()
    local names = {}
    for _, p in next, Players:GetPlayers() do
        if p ~= LP then names[#names + 1] = p.Name end
    end
    table.sort(names)
    pickModal("aliados", names, function(list)
        S.Allies = {}
        for _, name in next, list do
            local plr = Players:FindFirstChild(name)
            if plr then S.Allies[plr.UserId] = true end
        end
        notify(#list .. " aliados")
    end, true)
end)
do
    local n = 0
    for _, p in next, Players:GetPlayers() do
        if S.Allies[p.UserId] then n = n + 1 end
    end
    hint(pDash, n .. " aliados marcados. eles ficam com box verde no esp.")
end

genv().BrookHubReady = true

-- ---------------- CONFIG ----------------------------------
local ACCENTS = {
    roxo    = Color3.fromRGB(140, 100, 255),
    azul    = Color3.fromRGB(70, 160, 255),
    verde   = Color3.fromRGB(60, 215, 140),
    laranja = Color3.fromRGB(255, 150, 60),
    rosa    = Color3.fromRGB(255, 90, 170),
    vermelho= Color3.fromRGB(255, 80, 90),
}

local CFG_PATH = "BrookHub/config.lua"

local function cfgFiles()
    return type(writefile) == "function"
        and type(readfile) == "function"
        and type(isfile) == "function"
end

local function uiRoot()
    if MODE == "custom" then return Main end

    local places = { CoreGui, LP:FindFirstChild("PlayerGui") }
    local ok, hidden = pcall(function() return gethui() end)
    if ok and hidden then places[#places + 1] = hidden end

    for _, holder in next, places do
        if holder then
            for _, gui in next, holder:GetChildren() do
                if gui:IsA("ScreenGui") and gui.Name ~= "BrookModal" then
                    local main = gui:FindFirstChild("Main")
                    if main and main:FindFirstChild("Topbar") then
                        return main
                    end
                end
            end
        end
    end
    return nil
end

local function applyScale()
    local root = uiRoot()
    if not root then return false end
    local sc = root:FindFirstChild("BrookScale")
    if not sc then
        sc = Instance.new("UIScale")
        sc.Name = "BrookScale"
        sc.Parent = root
    end
    sc.Scale = CFG.Scale
    return true
end

local function applyAccent()
    ACCENT = ACCENTS[CFG.Accent] or ACCENTS.roxo
    if MODE ~= "custom" then return end
    pcall(function()
        local st = Main:FindFirstChildOfClass("UIStroke")
        if st then
            local g = st:FindFirstChildOfClass("UIGradient")
            if g then g.Color = ColorSequence.new(ACCENT, ACCENT2) end
        end
        for name, b in next, tabButtons do
            if b.TextColor3 == TXT then
                b.BackgroundColor3 = ACCENT
            end
        end
    end)
end

local function applyOpacity()
    if MODE ~= "custom" then return end
    pcall(function()
        Main.BackgroundTransparency = 1 - CFG.Opacity
    end)
end

local function saveConfig()
    if not cfgFiles() then return false, "executor sem writefile" end
    if type(makefolder) == "function" and type(isfolder) == "function" then
        if not isfolder("BrookHub") then pcall(makefolder, "BrookHub") end
    end
    local body = table.concat({
        "return {",
        string.format("Lang = %q,", CFG.Lang),
        string.format("Accent = %q,", CFG.Accent),
        string.format("Scale = %s,", tostring(CFG.Scale)),
        string.format("Opacity = %s,", tostring(CFG.Opacity)),
        string.format("PadX = %s,", tostring(CFG.PadX or "nil")),
        string.format("PadY = %s,", tostring(CFG.PadY or "nil")),
        "}",
    }, "\n")
    local ok = pcall(writefile, CFG_PATH, body)
    return ok, ok and "config salva" or "falha ao salvar"
end

local function loadConfig()
    if not (cfgFiles() and isfile(CFG_PATH)) then return false end
    local ok, data = pcall(function()
        return loadstring(readfile(CFG_PATH))()
    end)
    if not ok or type(data) ~= "table" then return false end
    for k, v in next, data do
        if CFG[k] ~= nil then CFG[k] = v end
    end
    return true
end

-- config salva é carregada antes das paginas usarem
pcall(loadConfig)

section(pConfig, "ajustes — idioma")
button(pConfig, "ESCOLHER IDIOMA", function()
    pickModal("idioma", {
        "portugues", "english", "espanol", "francais",
        "deutsch", "italiano", "nederlands", "polski",
        "russkiy", "turkce", "arabic", "hindi",
        "japanese", "korean", "chinese",
    }, function(name)
        CFG.Lang = name
        notify("idioma: " .. name)
    end)
end)
hint(pConfig, "troca as mensagens do hub.\npara traduzir todas as abas, executa o script de novo.")

section(pConfig, "ajustes — aparencia")
toggle(pConfig, "usar a lib (rayfield)", CFG.UseLib, function(v)
    CFG.UseLib = v
    notify(v and "liga no proximo run" or "ui propria no proximo run")
end)
hint(pConfig, "a ui propria deixa eu controlar tamanho, fonte e espaco.\na lib tem tamanho fixo dela. troca e executa de novo pra comparar.")

if MODE == "custom" then
    button(pConfig, "roxo", function() CFG.Accent = "roxo" applyAccent() notify("tema roxo") end)
    button(pConfig, "azul", function() CFG.Accent = "azul" applyAccent() notify("tema azul") end)
    button(pConfig, "verde", function() CFG.Accent = "verde" applyAccent() notify("tema verde") end)
    button(pConfig, "laranja", function() CFG.Accent = "laranja" applyAccent() notify("tema laranja") end)
    button(pConfig, "rosa", function() CFG.Accent = "rosa" applyAccent() notify("tema rosa") end)
    button(pConfig, "vermelho", function() CFG.Accent = "vermelho" applyAccent() notify("tema vermelho") end)
else
    hint(pConfig, "tema da lib: toca na engrenagem no topo da janela.\nopções: Default, Ocean, AmberGlow, Light, Amethyst, Green, Bloom, DarkBlue, Serenity")
end

slider(pConfig, "escala do menu", 0.75, 1.5, CFG.Scale, function(v)
    CFG.Scale = math.floor(v * 20 + 0.5) / 20
    applyScale()
end)
button(pConfig, "pequeno  (0.85)", function()
    CFG.Scale = 0.85 applyScale() notify("escala 0.85")
end)
button(pConfig, "medio  (1.00)", function()
    CFG.Scale = 1 applyScale() notify("escala 1.00")
end)
button(pConfig, "grande  (1.20)", function()
    CFG.Scale = 1.2 applyScale() notify("escala 1.20")
end)

if MODE == "custom" then
    slider(pConfig, "opacidade do menu", 0.4, 1, CFG.Opacity, function(v)
        CFG.Opacity = v
        applyOpacity()
    end)
end

section(pConfig, "ajustes — arquivo")
button(pConfig, "salvar config", function()
    local ok, msg = saveConfig()
    notify(ok and "config salva" or ("erro: " .. tostring(msg)))
end)
button(pConfig, "carregar config", function()
    if loadConfig() then
        applyScale()
        applyAccent()
        applyOpacity()
        notify("config carregada")
    else
        notify("nenhuma config salva")
    end
end)
button(pConfig, "resetar config", function()
    CFG.Lang, CFG.Accent = "pt", "roxo"
    CFG.Scale, CFG.Opacity = 1, 1
    applyScale()
    applyAccent()
    applyOpacity()
    notify("config resetada")
end)

section(pConfig, "ajustes — sobre")
hint(pConfig, ("brook hub  v18\nui: %s\ndrawing: %s\nwritefile: %s"):format(
    MODE,
    tostring(hasDrawing),
    tostring(cfgFiles())
))

applyScale()
applyAccent()
applyOpacity()

task.spawn(function()
    for _ = 1, 8 do
        if applyScale() then break end
        task.wait(0.75)
    end
end)

track(LP.CharacterAdded:Connect(function()
    task.wait(0.5)
    applyScale()
end))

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
-- LOOP
-- ============================================================
local spawnFrame = nil
local flyVel = nil
local orbitAngle = 0
local wasInCar = false
local objAcc = 0
local emoteAcc = 0
local spinAngle = 0

local function clearCarAll()
    for _, d in next, workspace:GetDescendants() do
        local mv = d:FindFirstChild("BrookCarVel")
        if mv then mv:Destroy() end
        local fg = d:FindFirstChild("BrookCarGrav")
        if fg then fg:Destroy() end
    end
end

local function onChar(char)
    local hum = char:WaitForChild("Humanoid")
    local root = char:WaitForChild("HumanoidRootPart")
    spawnFrame = root.CFrame
    if flyVel then flyVel:Destroy() flyVel = nil end
    ghostCache = {}
    if S.Ghost then applyGhost() end
    hum.Died:Connect(function() destroyESP() end)
end

if LP.Character then onChar(LP.Character) end
track(LP.CharacterAdded:Connect(onChar))

local invisCache = {}

track(RunService.Heartbeat:Connect(function(dt)
    local char = getChar()
    local hum = getHum()
    local root = getRoot()
    if not (char and hum and root) then return end

    hum.UseJumpPower = true
    if hum.WalkSpeed ~= S.WalkSpeed then hum.WalkSpeed = S.WalkSpeed end
    if hum.JumpPower ~= S.JumpPower then hum.JumpPower = S.JumpPower end

    if S.Noclip then applyNoclip() end
    if S.Ghost then applyGhost() end

    -- simple invisible (local only)
    if S.Invisible then
        for _, d in next, char:GetDescendants() do
            if d:IsA("BasePart") then
                if invisCache[d] == nil then invisCache[d] = d.Transparency end
                d.Transparency = 1
            end
        end
    elseif next(invisCache) then
        for obj, t in next, invisCache do
            if obj and obj.Parent then pcall(function() obj.Transparency = t end) end
        end
        invisCache = {}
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
        flyVel.Velocity = dir.Magnitude > 0 and (dir.Unit * S.FlySpeed) or Vector3.zero
        if hum.PlatformStand ~= true then hum.PlatformStand = true end
    elseif flyVel then
        flyVel:Destroy()
        flyVel = nil
        if hum.PlatformStand then hum.PlatformStand = false end
    end

    -- pulo sem cair: cada pulo sobe um degrau e voce nao desce
    if S.Hover and not S.Fly then
        local v = root.AssemblyLinearVelocity
        if v.Y < 0 then
            root.AssemblyLinearVelocity = Vector3.new(v.X, 0, v.Z)
        end
        if hum.PlatformStand then hum.PlatformStand = false end
    end

    -- anti fling / void
    if S.AntiFling then
        if root.AssemblyAngularVelocity.Magnitude > 40 then
            root.AssemblyAngularVelocity = Vector3.zero
        end
        if root.AssemblyLinearVelocity.Magnitude > 300 then
            root.AssemblyLinearVelocity = Vector3.zero
        end
    end
    if S.AntiVoid and spawnFrame and root.Position.Y < -50 then
        root.CFrame = spawnFrame + Vector3.new(0, 5, 0)
        root.AssemblyLinearVelocity = Vector3.zero
    end

    -- follow / orbit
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

    -- spin
    if Spin.Enabled then
        if hum.AutoRotate then hum.AutoRotate = false end
        spinAngle = spinAngle + math.rad(Spin.Speed * 60 * dt)
        root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, spinAngle, 0)
    elseif not hum.AutoRotate then
        hum.AutoRotate = true
    end

    -- god mode / stamina
    if S.GodMode and hum.Health < hum.MaxHealth then hum.Health = hum.MaxHealth end

    -- emote loop
    if S.EmoteLoop then
        emoteAcc = emoteAcc + dt
        if emoteAcc >= 4 then
            emoteAcc = 0
            pcall(function() Brook.Social.Emote("dance") end)
        end
    end

    -- object esp
    objAcc = objAcc + dt
    if objAcc >= 0.5 then
        objAcc = 0
        if OBJ.Npc or OBJ.Vehicle or OBJ.Item or OBJ.House then
            pcall(objEspUpdate)
        else
            if next(objTags) then clearObjEsp() end
        end
    end

    -- sniffer log
    if snifferOn then
        logAcc = logAcc + dt
        if logAcc >= 0.6 then
            logAcc = 0
            pcall(function()
                logPara:Set({
                    Title = "log",
                    Content = #remoteLog == 0 and "(vazio)" or table.concat(remoteLog, "\n"),
                })
            end)
        end
    end

    -- carry re-grab
    if carryTarget then
        carryAcc = carryAcc + dt
        if carryAcc >= 0.5 then
            carryAcc = 0
            if not isCarrying(carryTarget) then attemptCarry(carryTarget) end
        end
    end

    -- vehicle
    if grab.model and grab.hold then grabStep() end

    local model, seat = getVehicle()
    if model then
        local parts = carPartsOf(model)
        local base = model.PrimaryPart or parts[1]

        if S.CarNoclip then
            for _, p in next, parts do p.CanCollide = false end
            antiGrav(parts)
        end

        if S.CarSpeed and seat and seat:IsA("VehicleSeat") then
            pcall(function() seat.MaxSpeed = S.CarSpeedVal end)
            pcall(function() seat.Torque = 1e6 end)
        end

        if S.CarSpeed then
            if base then
                local v = base.AssemblyLinearVelocity
                local dir
                if v.Magnitude > 2 then
                    dir = v.Unit
                else
                    dir = base.CFrame.LookVector
                end
                for _, p in next, parts do
                    p.AssemblyLinearVelocity = dir * S.CarSpeedVal
                end
            end
        end

        if S.CarDrive then
            local cam = workspace.CurrentCamera
            local f, r = 0, 0
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then f = 1 end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then f = -1 end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then r = 1 end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then r = -1 end
            local look = cam.CFrame.LookVector
            local right = cam.CFrame.RightVector
            local dir = (look * f + right * r)
            local speed = S.CarDriveSpeed or 90
            local vel = dir.Magnitude > 0 and (dir.Unit * speed) or Vector3.zero
            for _, p in next, parts do
                moverFor(p, "BrookCarVel", "BodyVelocity").Velocity = vel
            end
            antiGrav(parts)
            if base then base.AssemblyAngularVelocity = Vector3.zero end
        elseif S.CarFly then
            local dir = hum.MoveDirection
            if flyInput.up then dir = dir + Vector3.new(0, 1, 0) end
            if flyInput.down then dir = dir - Vector3.new(0, 1, 0) end
            local vel = dir.Magnitude > 0 and (dir.Unit * (S.CarFlySpeed * 22)) or Vector3.zero
            for _, p in next, parts do
                moverFor(p, "BrookCarVel", "BodyVelocity").Velocity = vel
            end
            antiGrav(parts)
        elseif S.CarFloat then
            for _, p in next, parts do
                moverFor(p, "BrookCarVel", "BodyVelocity").Velocity = Vector3.new(0, 4, 0)
            end
            antiGrav(parts)
        else
            for _, p in next, parts do
                local mv = p:FindFirstChild("BrookCarVel")
                if mv then mv:Destroy() end
            end
        end

        if S.CarNoGrav then
            antiGrav(parts)
        elseif not (S.CarNoclip or S.CarFly or S.CarFloat) then
            dropAntiGrav(parts)
        end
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
    if trollSelected == p then trollSelected = nil end
    if selected == p then selected = nil end
    if carryTarget == p then carryTarget = nil end
end))

-- ============================================================
-- UNLOAD
-- ============================================================
genv().BrookHub = {
    Unload = function()
        for _, c in next, connections do pcall(function() c:Disconnect() end) end
        connections = {}
        if flyVel then pcall(function() flyVel:Destroy() end) end
        pcall(function() dropGrab(false) end)
        pcall(clearCarAll)
        destroyESP()
        pcall(clearObjEsp)
        pcall(showCross, false)
        if chGui then pcall(function() chGui:Destroy() end) end
        pcall(function() Brook.Job.StopAutoWork() end)
        pcall(clearGhost)
        pcall(releaseCarry)
        pcall(function() PadGui:Destroy() end)
        if modalGui then pcall(function() modalGui:Destroy() end) end
        if Rayfield then pcall(function() Rayfield:Destroy() end) end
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
}
