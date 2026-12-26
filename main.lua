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
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CoreGui           = game:GetService("CoreGui")

local LP   = Players.LocalPlayer
local genv = getgenv or function() return _G end

if genv().BrookHub and genv().BrookHub.Unload then
    pcall(genv().BrookHub.Unload)
end

local S = {
    WalkSpeed   = 16,
    JumpPower   = 50,
    Fly         = false,
    FlySpeed    = 3,
    Noclip      = false,
    InfJump     = false,
    AntiFling   = false,
    AntiVoid    = false,
    AutoAfk     = false,
    Invisible   = false,
    ESP         = false,
    Fullbright  = false,
    CarSpeed    = false,
    CarSpeedVal = 150,
    CarNoclip   = false,
    CarFloat    = false,
    CarFly      = false,
    CarFlySpeed = 5,
    CarNoGrav   = false,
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

-- ============================================================
-- UI
-- ============================================================
local Win = new("ScreenGui", {
    Name = "BrookHub",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
if not pcall(function() Win.Parent = CoreGui end) then
    Win.Parent = LP:WaitForChild("PlayerGui")
end

local ACCENT = Color3.fromRGB(120, 90, 255)
local BG     = Color3.fromRGB(18, 18, 24)
local PANEL  = Color3.fromRGB(28, 28, 38)
local TXT    = Color3.fromRGB(235, 235, 245)
local MUTED  = Color3.fromRGB(150, 150, 170)

local Main = new("Frame", {
    Parent = Win,
    Size = UDim2.new(0, 290, 0, 400),
    Position = UDim2.new(0, 20, 0, 60),
    BackgroundColor3 = BG,
    BorderSizePixel = 0,
    ClipsDescendants = true,
})
new("UICorner", {Parent = Main, CornerRadius = UDim.new(0, 10)})
new("UIStroke", {Parent = Main, Color = ACCENT, Thickness = 1, Transparency = 0.55})

local Header = new("Frame", {
    Parent = Main,
    Size = UDim2.new(1, 0, 0, 36),
    BackgroundColor3 = PANEL,
    BorderSizePixel = 0,
})
new("UICorner", {Parent = Header, CornerRadius = UDim.new(0, 10)})

new("TextLabel", {
    Parent = Header,
    Size = UDim2.new(1, -80, 1, 0),
    Position = UDim2.new(0, 14, 0, 0),
    BackgroundTransparency = 1,
    Text = "brook hub",
    TextColor3 = TXT,
    TextXAlignment = Enum.TextXAlignment.Left,
    Font = Enum.Font.GothamBold,
    TextSize = 15,
})

local HideBtn = new("TextButton", {
    Parent = Header,
    Size = UDim2.new(0, 26, 0, 26),
    Position = UDim2.new(1, -62, 0, 5),
    BackgroundColor3 = Color3.fromRGB(40, 40, 54),
    Text = "-",
    TextColor3 = TXT,
    TextSize = 16,
    Font = Enum.Font.GothamBold,
    BorderSizePixel = 0,
})
new("UICorner", {Parent = HideBtn, CornerRadius = UDim.new(0, 6)})

local CloseBtn = new("TextButton", {
    Parent = Header,
    Size = UDim2.new(0, 26, 0, 26),
    Position = UDim2.new(1, -32, 0, 5),
    BackgroundColor3 = Color3.fromRGB(60, 30, 40),
    Text = "x",
    TextColor3 = TXT,
    TextSize = 16,
    Font = Enum.Font.GothamBold,
    BorderSizePixel = 0,
})
new("UICorner", {Parent = CloseBtn, CornerRadius = UDim.new(0, 6)})

local OpenBtn = new("TextButton", {
    Parent = Win,
    Size = UDim2.new(0, 44, 0, 44),
    Position = UDim2.new(0, 20, 0, 60),
    BackgroundColor3 = ACCENT,
    Text = "B",
    TextColor3 = TXT,
    Font = Enum.Font.GothamBold,
    TextSize = 18,
    BorderSizePixel = 0,
    Visible = false,
})
new("UICorner", {Parent = OpenBtn, CornerRadius = UDim.new(1, 0)})
OpenBtn.MouseButton1Click:Connect(function()
    Main.Visible = true
    OpenBtn.Visible = false
end)
HideBtn.MouseButton1Click:Connect(function()
    Main.Visible = false
    OpenBtn.Visible = true
end)
CloseBtn.MouseButton1Click:Connect(function()
    Main.Visible = false
    OpenBtn.Visible = true
end)

-- drag (mouse + touch)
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

local TabBar = new("Frame", {
    Parent = Main,
    Size = UDim2.new(1, -20, 0, 28),
    Position = UDim2.new(0, 10, 0, 44),
    BackgroundTransparency = 1,
})
new("UIListLayout", {
    Parent = TabBar,
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 5),
    SortOrder = Enum.SortOrder.LayoutOrder,
})

local Content = new("Frame", {
    Parent = Main,
    Size = UDim2.new(1, -20, 1, -84),
    Position = UDim2.new(0, 10, 0, 78),
    BackgroundTransparency = 1,
})

local pages, activeTab = {}, nil

local function makeTab(name)
    local btn = new("TextButton", {
        Parent = TabBar,
        Size = UDim2.new(0, 64, 1, 0),
        BackgroundColor3 = PANEL,
        Text = name,
        TextColor3 = MUTED,
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        BorderSizePixel = 0,
    })
    new("UICorner", {Parent = btn, CornerRadius = UDim.new(0, 6)})

    local page = new("ScrollingFrame", {
        Parent = Content,
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = ACCENT,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        Visible = false,
    })
    new("UIListLayout", {
        Parent = page,
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
    })
    new("UIPadding", {
        Parent = page,
        PaddingRight = UDim.new(0, 6),
        PaddingBottom = UDim.new(0, 8),
    })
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

local function section(parent, title)
    return new("TextLabel", {
        Parent = parent,
        Size = UDim2.new(1, 0, 0, 22),
        BackgroundTransparency = 1,
        Text = title:upper(),
        TextColor3 = ACCENT,
        TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
    })
end

local function toggle(parent, label, default, callback)
    local row = new("TextButton", {
        Parent = parent,
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = PANEL,
        Text = "",
        BorderSizePixel = 0,
        AutoButtonColor = false,
    })
    new("UICorner", {Parent = row, CornerRadius = UDim.new(0, 6)})

    new("TextLabel", {
        Parent = row,
        Size = UDim2.new(1, -60, 1, 0),
        Position = UDim2.new(0, 10, 0, 0),
        BackgroundTransparency = 1,
        Text = label,
        TextColor3 = TXT,
        TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.Gotham,
        TextSize = 12,
    })

    local pill = new("Frame", {
        Parent = row,
        Size = UDim2.new(0, 34, 0, 18),
        Position = UDim2.new(1, -44, 0.5, -9),
        BackgroundColor3 = Color3.fromRGB(50, 50, 62),
        BorderSizePixel = 0,
    })
    new("UICorner", {Parent = pill, CornerRadius = UDim.new(1, 0)})

    local dot = new("Frame", {
        Parent = pill,
        Size = UDim2.new(0, 14, 0, 14),
        Position = UDim2.new(0, 2, 0.5, -7),
        BackgroundColor3 = TXT,
        BorderSizePixel = 0,
    })
    new("UICorner", {Parent = dot, CornerRadius = UDim.new(1, 0)})

    local state = default and true or false
    local function render()
        pill.BackgroundColor3 = state and ACCENT or Color3.fromRGB(50, 50, 62)
        dot.Position = state and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
    end
    render()

    row.MouseButton1Click:Connect(function()
        state = not state
        render()
        callback(state)
    end)
end

local function slider(parent, label, min, max, default, callback)
    local row = new("Frame", {
        Parent = parent,
        Size = UDim2.new(1, 0, 0, 46),
        BackgroundColor3 = PANEL,
        BorderSizePixel = 0,
    })
    new("UICorner", {Parent = row, CornerRadius = UDim.new(0, 6)})

    local valLbl = new("TextLabel", {
        Parent = row,
        Size = UDim2.new(0, 70, 0, 22),
        Position = UDim2.new(1, -80, 0, 6),
        BackgroundTransparency = 1,
        Text = tostring(default),
        TextColor3 = ACCENT,
        TextXAlignment = Enum.TextXAlignment.Right,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
    })

    new("TextLabel", {
        Parent = row,
        Size = UDim2.new(1, -90, 0, 22),
        Position = UDim2.new(0, 10, 0, 6),
        BackgroundTransparency = 1,
        Text = label,
        TextColor3 = TXT,
        TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.Gotham,
        TextSize = 12,
    })

    local hit = new("Frame", {
        Parent = row,
        Size = UDim2.new(1, -20, 0, 20),
        Position = UDim2.new(0, 10, 0, 24),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    })

    local bar = new("Frame", {
        Parent = hit,
        Size = UDim2.new(1, 0, 0, 6),
        Position = UDim2.new(0, 0, 0.5, -3),
        BackgroundColor3 = Color3.fromRGB(50, 50, 62),
        BorderSizePixel = 0,
    })
    new("UICorner", {Parent = bar, CornerRadius = UDim.new(1, 0)})

    local fill = new("Frame", {
        Parent = bar,
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = ACCENT,
        BorderSizePixel = 0,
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
end

local function button(parent, label, callback)
    local b = new("TextButton", {
        Parent = parent,
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundColor3 = PANEL,
        Text = label,
        TextColor3 = TXT,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        BorderSizePixel = 0,
    })
    new("UICorner", {Parent = b, CornerRadius = UDim.new(0, 6)})
    b.MouseButton1Click:Connect(callback)
    return b
end

-- ============================================================
-- FEATURES — invisibility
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
        for obj, vals in next, invisCache do
            if obj and obj.Parent then
                pcall(function()
                    if obj:IsA("BasePart") then
                        obj.Transparency = vals[1]
                        obj.LocalTransparencyModifier = vals[2]
                    else
                        obj.Transparency = vals[1]
                    end
                end)
            end
        end
        invisCache = {}
        S.Invisible = false
    end
end

-- ============================================================
-- FEATURES — ESP
-- ============================================================
local function destroyESP()
    for _, plr in next, Players:GetPlayers() do
        local c = plr.Character
        if c then
            for _, n in next, { "BrookESP", "BrookHL" } do
                local o = c:FindFirstChild(n, true)
                if o then o:Destroy() end
            end
        end
    end
end

local function applyESP()
    for _, plr in next, Players:GetPlayers() do
        if plr ~= LP and plr.Character then
            local c = plr.Character
            local hrp = c:FindFirstChild("HumanoidRootPart")
            if hrp then
                if not hrp:FindFirstChild("BrookESP") then
                    local bb = new("BillboardGui", {
                        Name = "BrookESP",
                        Parent = hrp,
                        Size = UDim2.new(0, 170, 0, 32),
                        StudsOffset = Vector3.new(0, 2.6, 0),
                        AlwaysOnTop = true,
                    })
                    new("TextLabel", {
                        Parent = bb,
                        Size = UDim2.new(1, 0, 1, 0),
                        BackgroundTransparency = 1,
                        TextColor3 = ACCENT,
                        Font = Enum.Font.GothamBold,
                        TextSize = 13,
                        TextStrokeTransparency = 0.5,
                    })
                end
                if not c:FindFirstChild("BrookHL") then
                    pcall(function()
                        local h = new("Highlight", {
                            Name = "BrookHL",
                            Parent = c,
                            FillColor = ACCENT,
                            FillTransparency = 0.75,
                            OutlineColor = ACCENT,
                            OutlineTransparency = 0,
                        })
                        h.Adornee = c
                    end)
                end
            end
        end
    end
end

-- ============================================================
-- FEATURES — vehicle
-- ============================================================
local function getVehicle()
    local hum = getHum()
    local seat = hum and hum.SeatPart
    if not seat then return nil end
    return seat:FindFirstAncestorOfClass("Model"), seat
end

local carObjs = {}
local function clearCar()
    for _, o in next, carObjs do pcall(function() o:Destroy() end) end
    carObjs = {}
    local model = getVehicle()
    if model then
        for _, d in next, model:GetDescendants() do
            if d:IsA("BasePart") then d.CanCollide = true end
        end
    end
end

-- ============================================================
-- FEATURES — teleport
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
    local hit = workspace:Raycast(ray.Origin, ray.Direction * 500, params)
    return hit and (hit.Position + Vector3.new(0, 3.5, 0)) or (ray.Origin + ray.Direction * 30)
end

-- ============================================================
-- PAGES
-- ============================================================
local pPlayer = makeTab("player")
local pCar    = makeTab("car")
local pVisual = makeTab("visual")
local pTp     = makeTab("tp")

-- PLAYER
section(pPlayer, "movement")
slider(pPlayer, "walkspeed", 16, 400, 16, function(v) S.WalkSpeed = v end)
slider(pPlayer, "jumppower", 50, 600, 50, function(v) S.JumpPower = v end)
toggle(pPlayer, "infinite jump", false, function(v) S.InfJump = v end)
toggle(pPlayer, "fly", false, function(v) S.Fly = v end)
slider(pPlayer, "fly speed", 1, 20, 3, function(v) S.FlySpeed = v end)
toggle(pPlayer, "noclip (atravessar paredes)", false, function(v) S.Noclip = v end)

section(pPlayer, "stealth")
toggle(pPlayer, "invisible", false, function(v) setInvisible(v) end)

section(pPlayer, "protection")
toggle(pPlayer, "anti-fling", false, function(v) S.AntiFling = v end)
toggle(pPlayer, "anti-void", false, function(v) S.AntiVoid = v end)
toggle(pPlayer, "auto-afk", false, function(v) S.AutoAfk = v end)

-- CAR
section(pCar, "velocity")
toggle(pCar, "super speed", false, function(v) S.CarSpeed = v end)
slider(pCar, "speed value", 50, 600, 150, function(v) S.CarSpeedVal = v end)

section(pCar, "physics")
toggle(pCar, "car noclip", false, function(v)
    S.CarNoclip = v
    if not v then clearCar() end
end)
toggle(pCar, "car float", false, function(v) S.CarFloat = v end)
toggle(pCar, "car no gravity", false, function(v) S.CarNoGrav = v end)
toggle(pCar, "car fly", false, function(v) S.CarFly = v end)
slider(pCar, "car fly speed", 1, 20, 5, function(v) S.CarFlySpeed = v end)
button(pCar, "reset car physics", function()
    S.CarSpeed, S.CarNoclip, S.CarFloat = false, false, false
    S.CarFly, S.CarNoGrav = false, false
    clearCar()
end)

-- VISUAL
section(pVisual, "esp")
toggle(pVisual, "player esp", false, function(v)
    S.ESP = v
    if not v then destroyESP() end
end)
button(pVisual, "refresh esp", function()
    destroyESP()
    if S.ESP then applyESP() end
end)

section(pVisual, "world")
toggle(pVisual, "fullbright", false, function(v)
    if v then
        S.Fullbright = true
        S._oldBr, S._oldAm, S._oldOut = Lighting.Brightness, Lighting.Ambient, Lighting.OutdoorAmbient
        Lighting.Brightness = 3
        Lighting.Ambient = Color3.fromRGB(200, 200, 200)
        Lighting.OutdoorAmbient = Color3.fromRGB(200, 200, 200)
    elseif S._oldBr then
        S.Fullbright = false
        Lighting.Brightness = S._oldBr
        Lighting.Ambient = S._oldAm
        Lighting.OutdoorAmbient = S._oldOut
    end
end)

-- TELEPORT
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
            Parent = tpList,
            Size = UDim2.new(1, 0, 0, 28),
            BackgroundColor3 = PANEL,
            Text = "  " .. p.Name .. "   >",
            TextColor3 = TXT,
            TextXAlignment = Enum.TextXAlignment.Left,
            Font = Enum.Font.Gotham,
            TextSize = 11,
            BorderSizePixel = 0,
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
local espAcc = 0
local flyVel = nil
local carVel, carForce = nil, nil

local function onChar(char)
    local hum  = char:WaitForChild("Humanoid")
    local root = char:WaitForChild("HumanoidRootPart")
    spawnFrame = root.CFrame
    if flyVel then flyVel:Destroy() flyVel = nil end
    invisCache = {}
    S.Invisible = false
    hum.Died:Connect(function()
        if S.ESP then destroyESP() end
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

    -- noclip
    if S.Noclip then
        for _, part in next, char:GetDescendants() do
            if part:IsA("BasePart") and part.CanCollide then part.CanCollide = false end
        end
    end

    -- fly
    if S.Fly then
        if not flyVel then
            flyVel = Instance.new("BodyVelocity")
            flyVel.Name = "BrookFly"
            flyVel.MaxForce = Vector3.new(1e6, 1e6, 1e6)
            flyVel.Velocity = Vector3.zero
        end
        flyVel.Parent = root
        local v = hum.MoveDirection * (S.FlySpeed * 18)
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) or hum.Jump then
            v = v + Vector3.new(0, S.FlySpeed * 18, 0)
        end
        flyVel.Velocity = v
    elseif flyVel then
        flyVel:Destroy()
        flyVel = nil
    end

    -- anti-fling
    if S.AntiFling then
        if root.AssemblyAngularVelocity.Magnitude > 40 then
            root.AssemblyAngularVelocity = Vector3.zero
        end
        if root.AssemblyLinearVelocity.Magnitude > 300 then
            root.AssemblyLinearVelocity = Vector3.zero
        end
    end

    -- anti-void
    if S.AntiVoid and spawnFrame and root.Position.Y < -50 then
        root.CFrame = spawnFrame + Vector3.new(0, 5, 0)
        root.AssemblyLinearVelocity = Vector3.zero
    end

    -- ESP
    if S.ESP then
        espAcc = espAcc + dt
        if espAcc >= 0.25 then
            espAcc = 0
            applyESP()
            local rp = root.Position
            for _, plr in next, Players:GetPlayers() do
                if plr ~= LP and plr.Character then
                    local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                    local bb = hrp and hrp:FindFirstChild("BrookESP")
                    if bb then
                        local lbl = bb:FindFirstChildOfClass("TextLabel")
                        if lbl then
                            lbl.Text = plr.Name .. "  [" .. math.floor((hrp.Position - rp).Magnitude) .. "m]"
                        end
                    end
                end
            end
        end
    end

    -- vehicle
    local model, seat = getVehicle()
    if model then
        local base = model.PrimaryPart or (seat and seat.Parent) or model:FindFirstChildWhichIsA("BasePart")
        if base then
            if S.CarNoclip then
                for _, d in next, model:GetDescendants() do
                    if d:IsA("BasePart") then d.CanCollide = false end
                end
            end

            if S.CarSpeed or S.CarFloat or S.CarFly then
                if not carVel then
                    carVel = Instance.new("BodyVelocity")
                    carVel.Name = "BrookCarVel"
                    carVel.MaxForce = Vector3.new(1e6, 1e6, 1e6)
                    carObjs[#carObjs + 1] = carVel
                end
                carVel.Parent = base

                if S.CarFly then
                    local dir = hum.MoveDirection * S.CarFlySpeed * 15
                    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                        dir = dir + Vector3.new(0, S.CarFlySpeed * 15, 0)
                    end
                    carVel.Velocity = dir
                elseif S.CarFloat then
                    carVel.Velocity = Vector3.new(0, 2, 0)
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
                    carObjs[#carObjs + 1] = carForce
                end
                carForce.Parent = base
                carForce.Force = Vector3.new(0, workspace.Gravity * base:GetMass(), 0)
            elseif carForce then
                carForce:Destroy()
                carForce = nil
            end
        end
    elseif carVel or carForce then
        clearCar()
        carVel, carForce = nil, nil
    end
end))

track(Players.PlayerRemoving:Connect(function(p)
    if p.Character then
        for _, n in next, { "BrookESP", "BrookHL" } do
            local o = p.Character:FindFirstChild(n, true)
            if o then o:Destroy() end
        end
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
        clearCar()
        destroyESP()
        setInvisible(false)
        if Win then pcall(function() Win:Destroy() end) end
        local hum = getHum()
        if hum then hum.WalkSpeed = 16 hum.JumpPower = 50 end
        if S._oldBr then
            Lighting.Brightness = S._oldBr
            Lighting.Ambient = S._oldAm
            Lighting.OutdoorAmbient = S._oldOut
        end
        genv().BrookHub = nil
    end,
    State = S,
    Waypoints = waypoints,
}
