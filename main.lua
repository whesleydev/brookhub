--[[
    BrookHub  —  single file
    target    : Brookhaven RP
    executor  : Arceus X / Delta / Fluxus
    ui        : Rayfield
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
-- UI LIB
-- ============================================================
local okLib, Rayfield = pcall(function()
    return loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
end)

if not okLib or not Rayfield then
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "brook hub",
            Text = "falhou carregar a UI lib (rayfield). verifica internet.",
            Duration = 6,
        })
    end)
    warn("[brook hub] rayfield falhou: " .. tostring(Rayfield))
    return
end

local Window = Rayfield:CreateWindow({
    Name = "brook hub",
    LoadingTitle = "brook hub",
    LoadingSubtitle = "brookhaven rp",
    Theme = "Amethyst",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "BrookHub",
        FileName = "config",
    },
    KeySystem = false,
})

local TabPlayer = Window:CreateTab("player", nil)
local TabFly    = Window:CreateTab("fly", nil)
local TabCar    = Window:CreateTab("car", nil)
local TabEsp    = Window:CreateTab("esp", nil)
local TabTp     = Window:CreateTab("tp", nil)
local TabTroll  = Window:CreateTab("troll", nil)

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

-- ============================================================
-- PAGE: player
-- ============================================================
TabPlayer:CreateSection("movement")
TabPlayer:CreateSlider({
    Name = "walkspeed", Range = { 16, 400 }, Increment = 1,
    Suffix = "", CurrentValue = 16,
    Callback = function(v) S.WalkSpeed = v end,
})
TabPlayer:CreateSlider({
    Name = "jumppower", Range = { 50, 600 }, Increment = 1,
    Suffix = "", CurrentValue = 50,
    Callback = function(v) S.JumpPower = v end,
})
TabPlayer:CreateToggle({
    Name = "infinite jump", CurrentValue = false,
    Callback = function(v) S.InfJump = v end,
})

TabPlayer:CreateSection("noclip")
TabPlayer:CreateToggle({
    Name = "noclip paredes", CurrentValue = false,
    Callback = function(v) S.Noclip = v end,
})
TabPlayer:CreateToggle({
    Name = "afetar players carregados", CurrentValue = false,
    Callback = function(v) S.NoclipCarry = v end,
})
TabPlayer:CreateSlider({
    Name = "noclip alcance", Range = { 2, 20 }, Increment = 1,
    Suffix = " studs", CurrentValue = 6,
    Callback = function(v) S.NoclipRadius = v end,
})

TabPlayer:CreateSection("stealth")
TabPlayer:CreateToggle({
    Name = "ghost (invisivel real)", CurrentValue = false,
    Callback = function(v)
        if v then
            local hum = getHum()
            if hum then S._nd, S._hd = hum.NameDisplayDistance, hum.HealthDisplayDistance end
            ghostCache = {}
            S.Ghost = true
        else
            S.Ghost = false
            clearGhost()
        end
    end,
})
TabPlayer:CreateToggle({
    Name = "invisivel simples (local)", CurrentValue = false,
    Callback = function(v) S.Invisible = v end,
})

TabPlayer:CreateSection("protection")
TabPlayer:CreateToggle({ Name = "anti-fling", CurrentValue = false, Callback = function(v) S.AntiFling = v end })
TabPlayer:CreateToggle({ Name = "anti-void", CurrentValue = false, Callback = function(v) S.AntiVoid = v end })
TabPlayer:CreateToggle({ Name = "auto-afk", CurrentValue = false, Callback = function(v) S.AutoAfk = v end })

-- ============================================================
-- PAGE: fly
-- ============================================================
TabFly:CreateSection("voar")
TabFly:CreateToggle({
    Name = "fly", CurrentValue = false,
    Callback = function(v)
        S.Fly = v
        Pad.Visible = v
        if not v then
            flyInput.up, flyInput.down, flyInput.left, flyInput.right = false, false, false, false
        end
    end,
})
TabFly:CreateSlider({
    Name = "velocidade", Range = { 10, 300 }, Increment = 1,
    Suffix = "", CurrentValue = 60,
    Callback = function(v) S.FlySpeed = v end,
})
TabFly:CreateParagraph({
    Title = "controle",
    Content = "pad aparece na tela:  ^ sobe   v desce   < > strafe\nanalogico = frente/tras",
})

-- ============================================================
-- PAGE: car
-- ============================================================
TabCar:CreateSection("speed")
TabCar:CreateToggle({ Name = "super speed", CurrentValue = false, Callback = function(v) S.CarSpeed = v end })
TabCar:CreateSlider({
    Name = "speed value", Range = { 50, 600 }, Increment = 1,
    Suffix = "", CurrentValue = 200,
    Callback = function(v) S.CarSpeedVal = v end,
})

TabCar:CreateSection("physics")
TabCar:CreateToggle({
    Name = "car noclip (atravessa parede)", CurrentValue = false,
    Callback = function(v) S.CarNoclip = v end,
})
TabCar:CreateToggle({ Name = "car float", CurrentValue = false, Callback = function(v) S.CarFloat = v end })
TabCar:CreateToggle({ Name = "car no gravity", CurrentValue = false, Callback = function(v) S.CarNoGrav = v end })
TabCar:CreateToggle({ Name = "car fly", CurrentValue = false, Callback = function(v) S.CarFly = v end })
TabCar:CreateSlider({
    Name = "car fly speed", Range = { 1, 20 }, Increment = 1,
    Suffix = "", CurrentValue = 5,
    Callback = function(v) S.CarFlySpeed = v end,
})
TabCar:CreateButton({
    Name = "reset car physics",
    Callback = function()
        S.CarSpeed, S.CarNoclip, S.CarFloat = false, false, false
        S.CarFly, S.CarNoGrav = false, false
        local model = getVehicle()
        if model then
            clearCarMovers(model)
            for _, p in next, carPartsOf(model) do p.CanCollide = true end
        end
    end,
})

TabCar:CreateSection("pegar carro na mao")
TabCar:CreateSlider({
    Name = "raio de busca", Range = { 5, 60 }, Increment = 1,
    Suffix = " studs", CurrentValue = 12,
    Callback = function(v) S.GrabRadius = v end,
})
TabCar:CreateButton({
    Name = "PEGAR CARRO PERTO",
    Callback = function()
        local model = findCarNear(S.GrabRadius)
        if not model then
            Rayfield:Notify({ Title = "brook hub", Content = "nenhum carro no raio", Duration = 3 })
            return
        end
        if grabCar(model) then
            Rayfield:Notify({ Title = "brook hub", Content = "peguei: " .. model.Name, Duration = 3 })
        end
    end,
})
TabCar:CreateButton({
    Name = "ARREMESSAR CARRO",
    Callback = function()
        if not grab.model then
            Rayfield:Notify({ Title = "brook hub", Content = "nao to segurando carro", Duration = 3 })
            return
        end
        local cam = workspace.CurrentCamera
        local dir = cam.CFrame.LookVector * 450 + Vector3.new(0, 150, 0)
        dropGrab(true, dir)
        Rayfield:Notify({ Title = "brook hub", Content = "arremessei", Duration = 3 })
    end,
})
TabCar:CreateButton({
    Name = "SOLTAR CARRO",
    Callback = function()
        dropGrab(false)
        Rayfield:Notify({ Title = "brook hub", Content = "soltei", Duration = 3 })
    end,
})
TabCar:CreateParagraph({
    Title = "como funciona",
    Content = "o carro pego fica preso na sua frente com BodyPosition em todas as pecas e sem colisao.
noclip do carro liga anti-gravidade automatico, senao ele cai pelo chao.",
})

TabEsp:CreateSection("geral")
TabEsp:CreateToggle({
    Name = "esp ligado", CurrentValue = false,
    Callback = function(v)
        ESP.Enabled = v
        if not v then destroyESP() end
    end,
})
if not hasDrawing then
    TabEsp:CreateParagraph({
        Title = "aviso",
        Content = "executor sem Drawing API — box/esqueleto/tracer nao aparecem. chams e flame funcionam.",
    })
end

TabEsp:CreateSection("elementos")
TabEsp:CreateToggle({ Name = "nick", CurrentValue = true, Callback = function(v) ESP.Nick = v bumpESP() end })
TabEsp:CreateToggle({ Name = "distancia", CurrentValue = true, Callback = function(v) ESP.Dist = v bumpESP() end })
TabEsp:CreateToggle({ Name = "barra de vida", CurrentValue = false, Callback = function(v) ESP.Health = v bumpESP() end })
TabEsp:CreateToggle({ Name = "box 2d", CurrentValue = true, Callback = function(v) ESP.Box2D = v bumpESP() end })
TabEsp:CreateToggle({ Name = "box 3d", CurrentValue = false, Callback = function(v) ESP.Box3D = v bumpESP() end })
TabEsp:CreateToggle({ Name = "bordas L", CurrentValue = false, Callback = function(v) ESP.Corners = v bumpESP() end })
TabEsp:CreateToggle({ Name = "esqueleto", CurrentValue = true, Callback = function(v) ESP.Skeleton = v bumpESP() end })
TabEsp:CreateToggle({ Name = "tracer", CurrentValue = false, Callback = function(v) ESP.Tracer = v bumpESP() end })
TabEsp:CreateToggle({ Name = "chams", CurrentValue = false, Callback = function(v) ESP.Chams = v bumpESP() end })
TabEsp:CreateToggle({ Name = "flame", CurrentValue = false, Callback = function(v) ESP.Flame = v bumpESP() end })

TabEsp:CreateSection("alcance")
TabEsp:CreateSlider({
    Name = "distancia maxima", Range = { 50, 2000 }, Increment = 10,
    Suffix = " studs", CurrentValue = 600,
    Callback = function(v) ESP.MaxDist = v end,
})

TabEsp:CreateSection("cores")
local function picker(name, key)
    TabEsp:CreateColorPicker({
        Name = name,
        Color = C[key],
        Callback = function(color)
            C[key] = color
            bumpESP()
        end,
    })
end
picker("cor da box", "box")
picker("cor do nick", "nick")
picker("cor da distancia", "dist")
picker("cor do esqueleto", "skel")
picker("cor do tracer", "tracer")
picker("cor da vida", "hp")
picker("cor do flame", "flame")

TabEsp:CreateSection("mundo")
TabEsp:CreateToggle({
    Name = "fullbright", CurrentValue = false,
    Callback = function(v)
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
    end,
})

-- ============================================================
-- PAGE: tp
-- ============================================================
local selected = nil
local selectedName = nil

TabTp:CreateSection("players")
local tpDropdown = TabTp:CreateDropdown({
    Name = "escolher player",
    Options = {},
    CurrentOption = {},
    MultipleOptions = false,
    Searchable = true,
    Callback = function(option)
        selectedName = option
        selected = Players:FindFirstChild(option)
    end,
})
TabTp:CreateButton({
    Name = "atualizar lista",
    Callback = function()
        local opts = {}
        for _, p in next, Players:GetPlayers() do
            if p ~= LP then opts[#opts + 1] = p.Name end
        end
        if #opts == 0 then opts = { "(vazio)" } end
        tpDropdown:Refresh(opts)
    end,
})
TabTp:CreateButton({
    Name = "teleportar pro player",
    Callback = function()
        local plr = selected or (selectedName and Players:FindFirstChild(selectedName))
        local tr = rootOf(plr)
        if tr then tpTo(tr.CFrame * CFrame.new(0, 0, 3)) end
    end,
})

TabTp:CreateSection("posicao")
TabTp:CreateButton({
    Name = "teleportar pra mira (camera)",
    Callback = function() tpTo(CFrame.new(aimPosition())) end,
})
TabTp:CreateButton({
    Name = "salvar waypoint aqui",
    Callback = function()
        local root = getRoot()
        if root then
            waypoints[#waypoints + 1] = root.CFrame
            if #waypoints > 6 then table.remove(waypoints, 1) end
        end
    end,
})
TabTp:CreateButton({
    Name = "ir pro ultimo waypoint",
    Callback = function()
        if waypoints[#waypoints] then tpTo(waypoints[#waypoints]) end
    end,
})

-- ============================================================
-- PAGE: troll
-- ============================================================
local statusPara = TabTroll:CreateParagraph({ Title = "status", Content = "pronto" })
local function setStatus(msg)
    pcall(function() statusPara:Set({ Title = "status", Content = tostring(msg) }) end)
end

local trollSelected = nil
local trollDropdown

TabTroll:CreateSection("alvo")
trollDropdown = TabTroll:CreateDropdown({
    Name = "player alvo",
    Options = {},
    CurrentOption = {},
    MultipleOptions = false,
    Searchable = true,
    Callback = function(option)
        trollSelected = Players:FindFirstChild(option)
        setStatus("alvo: " .. tostring(option))
    end,
})
TabTroll:CreateButton({
    Name = "atualizar lista",
    Callback = function()
        local opts = {}
        for _, p in next, Players:GetPlayers() do
            if p ~= LP then opts[#opts + 1] = p.Name end
        end
        if #opts == 0 then opts = { "(vazio)" } end
        trollDropdown:Refresh(opts)
        setStatus(#opts .. " players")
    end,
})

TabTroll:CreateSection("acoes")
TabTroll:CreateButton({
    Name = "tp pra ele",
    Callback = function()
        if not trollSelected then return setStatus("seleciona um player") end
        local tr = rootOf(trollSelected)
        if tr then
            tpTo(tr.CFrame * CFrame.new(0, 0, 3))
            setStatus("tp: " .. trollSelected.Name)
        end
    end,
})
TabTroll:CreateButton({
    Name = "seguir",
    Callback = function()
        if not trollSelected then return setStatus("seleciona um player") end
        S.FollowTarget = trollSelected
        S.OrbitTarget = nil
        setStatus("seguindo " .. trollSelected.Name)
    end,
})
TabTroll:CreateButton({
    Name = "orbitar",
    Callback = function()
        if not trollSelected then return setStatus("seleciona um player") end
        S.OrbitTarget = trollSelected
        S.FollowTarget = nil
        setStatus("orbitando " .. trollSelected.Name)
    end,
})
TabTroll:CreateButton({
    Name = "parar de seguir",
    Callback = function()
        S.FollowTarget = nil
        S.OrbitTarget = nil
        setStatus("parei")
    end,
})
TabTroll:CreateButton({
    Name = "fling (ram)",
    Callback = function()
        if not trollSelected then return setStatus("seleciona um player") end
        local tr = rootOf(trollSelected)
        local myRoot = rootOf(LP)
        local myChar = getChar()
        if not (tr and myRoot) then return setStatus("fling: sem root") end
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
        setStatus("fling: aplicado em " .. trollSelected.Name)
    end,
})
TabTroll:CreateButton({
    Name = "fling aura",
    Callback = function()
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
        setStatus("aura: " .. n .. " players")
    end,
})
TabTroll:CreateButton({
    Name = "copiar aparencia",
    Callback = function()
        if not trollSelected then return setStatus("seleciona um player") end
        local myChar = getChar()
        local tChar = trollSelected.Character
        local myHum = getHum()
        local tHum = tChar and tChar:FindFirstChildOfClass("Humanoid")
        if not (myChar and tChar and myHum and tHum) then return setStatus("aparencia: faltou char") end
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
                local sBC = tChar:FindFirstChildOfClass("BodyColors")
                local dBC = myChar:FindFirstChildOfClass("BodyColors")
                if sBC and dBC then
                    for _, p in next, {
                        "HeadColor", "TorsoColor", "LeftArmColor",
                        "RightArmColor", "LeftLegColor", "RightLegColor",
                    } do dBC[p] = sBC[p] end
                end
            end)
        end
        setStatus(ok and "aparencia: description" or "aparencia: roupa/cor")
    end,
})
TabTroll:CreateButton({
    Name = "spectate",
    Callback = function()
        if not trollSelected then return setStatus("seleciona um player") end
        local tHum = trollSelected.Character and trollSelected.Character:FindFirstChildOfClass("Humanoid")
        if tHum then
            workspace.CurrentCamera.CameraSubject = tHum
            workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
            setStatus("camera em " .. trollSelected.Name)
        end
    end,
})
TabTroll:CreateButton({
    Name = "camera voltar",
    Callback = function()
        local myHum = getHum()
        if myHum then workspace.CurrentCamera.CameraSubject = myHum end
        setStatus("camera de volta")
    end,
})

TabTroll:CreateSection("carregar player")
TabTroll:CreateButton({
    Name = "CARREGAR",
    Callback = function()
        if not trollSelected then return setStatus("seleciona um player") end
        carryTarget = trollSelected
        setStatus("carry: " .. attemptCarry(trollSelected))
    end,
})
TabTroll:CreateButton({
    Name = "SOLTAR",
    Callback = function()
        releaseCarry()
        setStatus("carry: soltei")
    end,
})

TabTroll:CreateSection("captura de remote")
TabTroll:CreateParagraph({
    Title = "como usar",
    Content = "1. liga o sniffer\n2. pega alguem no colo na mao, normal\n3. toca CAPTURAR\n4. CARREGAR passa a usar esse remote",
})
TabTroll:CreateButton({
    Name = "CAPTURAR",
    Callback = function()
        local lc = genv().BrookLastRemote
        if not lc or not lc.remote then return setStatus("captura: log vazio") end
        genv().BrookCapture = { remote = lc.remote, args = lc.args }
        setStatus("capturado: " .. lc.remote.Name)
    end,
})
TabTroll:CreateButton({
    Name = "replay no alvo",
    Callback = function()
        if not trollSelected then return setStatus("seleciona um player") end
        setStatus(replayCapture(trollSelected) and "replay enviado" or "captura: nada salvo")
    end,
})
TabTroll:CreateButton({
    Name = "limpar captura",
    Callback = function()
        genv().BrookCapture = nil
        setStatus("captura limpa")
    end,
})

TabTroll:CreateSection("sniffer")
local logPara = TabTroll:CreateParagraph({ Title = "log", Content = "(vazio)" })
local remoteLog = {}
local snifferOn = false
local logAcc = 0

TabTroll:CreateToggle({
    Name = "sniffer ligado", CurrentValue = false,
    Callback = function(v)
        snifferOn = v
        setStatus("sniffer " .. (v and "on" or "off"))
    end,
})
TabTroll:CreateButton({
    Name = "limpar log",
    Callback = function()
        remoteLog = {}
        pcall(function() logPara:Set({ Title = "log", Content = "(vazio)" }) end)
    end,
})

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
                for i = 1, math.min(#args, 2) do shown[i] = tostring(args[i]) end
                table.insert(remoteLog, 1, self.Name .. " " .. table.concat(shown, ", "))
                if #remoteLog > 20 then table.remove(remoteLog) end
            end
            return old(self, ...)
        end)
        snifferReady = true
    end)
end

if not snifferReady then
    TabTroll:CreateParagraph({
        Title = "sniffer",
        Content = "executor sem hookmetamethod — sniffer indisponivel.",
    })
end

TabTroll:CreateSection("ajuste")
TabTroll:CreateSlider({
    Name = "aura alcance", Range = { 5, 100 }, Increment = 1,
    Suffix = " studs", CurrentValue = 25,
    Callback = function(v) S.AuraRadius = v end,
})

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

        if S.CarNoclip then
            for _, p in next, parts do p.CanCollide = false end
            antiGrav(parts)
        end

        if S.CarSpeed and seat and seat:IsA("VehicleSeat") then
            pcall(function() seat.MaxSpeed = S.CarSpeedVal end)
            pcall(function() seat.Torque = 1e6 end)
        end

        if S.CarSpeed then
            local base = model.PrimaryPart or parts[1]
            local v = base and base.AssemblyLinearVelocity or Vector3.zero
            if v.Magnitude > 1 then
                local target = v.Unit * S.CarSpeedVal
                for _, p in next, parts do
                    p.AssemblyLinearVelocity = target
                end
            end
        end

        if S.CarFly then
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
        pcall(clearGhost)
        pcall(releaseCarry)
        pcall(function() PadGui:Destroy() end)
        pcall(function() Rayfield:Destroy() end)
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
