--[[
    ╔══════════════════════════════════════════════╗
    ║   FUSION HUB · Volleyball Legends            ║
    ║   Interface preto/roxo · avatar 3D girando   ║
    ╚══════════════════════════════════════════════╝
    Interface + ESP (linha cabeça → bola), ball predictor e hitbox.
    Tudo client-side. Abas: Início · Combate · Config · Jogo · Loja
    Botões: ✕ fecha (vira botão flutuante) · □ maximiza
]]

local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local RunService       = game:GetService("RunService")
local Workspace        = game:GetService("Workspace")

local LP   = Players.LocalPlayer
local GENV = (getgenv and getgenv()) or _G

if GENV.FusionHub and GENV.FusionHub.Unload then
    pcall(GENV.FusionHub.Unload)
end
if GENV.BlackHub and GENV.BlackHub.Unload then
    pcall(GENV.BlackHub.Unload)
end

------------------------------------------------------------------------
-- CORES / FONTES  (preto + roxo)
------------------------------------------------------------------------
local C = {
    bg      = Color3.fromRGB(9, 8, 13),
    body    = Color3.fromRGB(6, 5, 9),
    rail    = Color3.fromRGB(12, 10, 18),
    item    = Color3.fromRGB(21, 16, 30),
    stroke  = Color3.fromRGB(38, 28, 55),
    discord = Color3.fromRGB(18, 14, 26),
    text    = Color3.fromRGB(246, 246, 250),
    muted   = Color3.fromRGB(150, 142, 168),
    purple  = Color3.fromRGB(139, 92, 246),
    purple2 = Color3.fromRGB(168, 85, 247),
    green   = Color3.fromRGB(74, 222, 128),
}
local FONT   = Enum.Font.Gotham
local FONT_M = Enum.Font.GothamMedium
local FONT_B = Enum.Font.GothamBold

local conns = {}
local function bind(sig, fn)
    local c = sig:Connect(fn)
    conns[#conns + 1] = c
    return c
end

------------------------------------------------------------------------
-- HELPERS
------------------------------------------------------------------------
local function new(cls, props, parent)
    local o = Instance.new(cls)
    for k, v in pairs(props or {}) do
        o[k] = v
    end
    if parent then o.Parent = parent end
    return o
end

local function corner(o, r)
    new("UICorner", { CornerRadius = r or UDim.new(0, 10) }, o)
end

local function border(o, col, th, trans)
    new("UIStroke", {
        Color = col or C.stroke,
        Thickness = th or 1,
        Transparency = trans or 0,
    }, o)
end

-- relogio de parede com fallback (DateTime pode faltar em executor antigo)
local function nowMs()
    local ok, t = pcall(function()
        return DateTime.now().UnixTimestampMillis
    end)
    if ok and t then return t end
    local ok2, t2 = pcall(function() return tick() end)
    if ok2 and t2 then return t2 * 1000 end
    return math.floor(os.clock() * 1000)
end

-- clique unico: cobre mouse/touch e evita disparo duplo (MouseButton1Click + TouchTap)
local function onClick(obj, fn)
    local last = -1000
    local function fire()
        local now = nowMs()
        if now - last < 250 then return end
        last = now
        fn()
    end
    obj.MouseButton1Click:Connect(fire)
    if obj.TouchTap then
        obj.TouchTap:Connect(fire)
    end
end

local function guiParent()
    if gethui then
        local ok, h = pcall(gethui)
        if ok and h then return h end
    end
    local ok, cg = pcall(function() return game:GetService("CoreGui") end)
    if ok and cg then return cg end
    return LP:WaitForChild("PlayerGui")
end

------------------------------------------------------------------------
-- ROOT
------------------------------------------------------------------------
-- se sobrou algo de uma execucao anterior (genv perdido), limpa antes
local parentGui = guiParent()

for _, name in ipairs({
    "FusionPredictCircle", "FusionPredictAnchor",
    "FusionTagHolder", "FusionBallTag", "FusionBallTagGui",
}) do
    local old = Workspace:FindFirstChild(name)
    if old then pcall(function() old:Destroy() end) end
end

for _, container in ipairs({ parentGui, LP:FindFirstChild("PlayerGui") }) do
    if container then
        local old = container:FindFirstChild("FusionHub")
        if old then pcall(function() old:Destroy() end) end
    end
end

local screen = new("ScreenGui", {
    Name = "FusionHub",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 9999,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})

-- alguns executores bloqueiam CoreGui: cai pro PlayerGui sem morrer
local okParent = pcall(function() screen.Parent = parentGui end)
if not okParent or not screen.Parent then
    pcall(function() screen.Parent = LP:WaitForChild("PlayerGui") end)
end
if not screen.Parent then
    error("[FUSION HUB] nao consegui criar a interface (CoreGui/PlayerGui bloqueados)")
end

local NORMAL_SIZE = UDim2.new(0, 900, 0, 430)
local MAX_SIZE    = UDim2.new(0, 1100, 0, 545)

local main = new("Frame", {
    Size = NORMAL_SIZE,
    Position = UDim2.new(0.5, 0, 0.5, 0),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = C.bg,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Visible = true,
}, screen)
corner(main, UDim.new(0, 16))
border(main, C.stroke)

local uiScale = new("UIScale", { Scale = 1 }, main)
local userScale = 1

local function fitScale()
    local cam = Workspace.CurrentCamera
    if not cam then return end
    local w = main.Size.X.Offset
    local h = main.Size.Y.Offset
    local vp = cam.ViewportSize
    local s = math.min(vp.X / (w + 60), vp.Y / (h + 60), 1)
    uiScale.Scale = math.clamp(s, 0.4, 1) * userScale
end
local camConn = nil
local function hookCamera()
    fitScale()
    if camConn then
        pcall(function() camConn:Disconnect() end)
        camConn = nil
    end
    local cam = Workspace.CurrentCamera
    if cam then
        camConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(fitScale)
    end
end
hookCamera()
bind(Workspace:GetPropertyChangedSignal("CurrentCamera"), hookCamera)

------------------------------------------------------------------------
-- BOTÃO FLUTUANTE (reabrir a interface)
------------------------------------------------------------------------
local float = new("TextButton", {
    Size = UDim2.new(0, 54, 0, 54),
    Position = UDim2.new(1, -78, 1, -100),
    BackgroundColor3 = C.bg,
    BorderSizePixel = 0,
    Text = "",
    AutoButtonColor = false,
    Visible = false,
}, screen)
corner(float, UDim.new(1, 0))
new("UIStroke", { Color = C.purple, Thickness = 1, Transparency = 0.3 }, float)
new("TextLabel", {
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundTransparency = 1,
    Font = FONT_B,
    Text = "BH",
    TextSize = 17,
    TextColor3 = C.text,
}, float)

-- evita que clicar num botão do topo arraste a janela
local uiPressed = false
local function guardButton(btn)
    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            uiPressed = true
            task.delay(0.4, function() uiPressed = false end)
        end
    end)
end

------------------------------------------------------------------------
-- HEADER
------------------------------------------------------------------------
local header = new("Frame", {
    Size = UDim2.new(1, 0, 0, 68),
    BackgroundTransparency = 1,
}, main)

-- linha roxa com brilho no meio
local accent = new("Frame", {
    Size = UDim2.new(1, 0, 0, 1),
    Position = UDim2.new(0, 0, 0, 68),
    BackgroundColor3 = C.purple,
    BorderSizePixel = 0,
}, main)
new("UIGradient", {
    Color = ColorSequence.new(C.purple, C.purple2),
    Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.5, 0.25),
        NumberSequenceKeypoint.new(1, 1),
    }),
}, accent)

-- logo circular
local logo = new("Frame", {
    Size = UDim2.new(0, 44, 0, 44),
    Position = UDim2.new(0, 18, 0, 12),
    BackgroundColor3 = Color3.fromRGB(16, 13, 22),
    BorderSizePixel = 0,
}, header)
corner(logo, UDim.new(1, 0))
new("UIStroke", { Color = C.purple, Thickness = 1, Transparency = 0.35 }, logo)
new("TextLabel", {
    Size = UDim2.new(1, 0, 0, 14),
    Position = UDim2.new(0, 0, 0, 9),
    BackgroundTransparency = 1,
    Font = FONT_B,
    Text = "FUSION",
    TextSize = 6,
    TextColor3 = C.text,
}, logo)
new("TextLabel", {
    Size = UDim2.new(1, 0, 0, 14),
    Position = UDim2.new(0, 0, 0, 21),
    BackgroundTransparency = 1,
    Font = FONT_B,
    Text = "HUB",
    TextSize = 9,
    TextColor3 = C.text,
}, logo)

-- título branco no preto
new("TextLabel", {
    Position = UDim2.new(0, 74, 0, 11),
    Size = UDim2.new(0, 160, 0, 18),
    BackgroundTransparency = 1,
    Font = FONT_B,
    Text = "FUSION",
    TextSize = 15,
    TextColor3 = C.text,
    TextXAlignment = Enum.TextXAlignment.Left,
}, header)
new("TextLabel", {
    Position = UDim2.new(0, 74, 0, 29),
    Size = UDim2.new(0, 160, 0, 18),
    BackgroundTransparency = 1,
    Font = FONT_B,
    Text = "HUB",
    TextSize = 15,
    TextColor3 = C.text,
    TextXAlignment = Enum.TextXAlignment.Left,
}, header)

-- pill do discord
local pill = new("Frame", {
    Size = UDim2.new(0, 240, 0, 30),
    Position = UDim2.new(0.5, 0, 0, 19),
    AnchorPoint = Vector2.new(0.5, 0),
    BackgroundColor3 = C.discord,
    BorderSizePixel = 0,
}, header)
corner(pill, UDim.new(1, 0))
new("UIStroke", { Color = C.purple, Thickness = 1, Transparency = 0.55 }, pill)
new("TextLabel", {
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundTransparency = 1,
    Font = FONT_M,
    Text = "discord.gg/R4A3E3qes",
    TextSize = 12,
    TextColor3 = C.muted,
}, pill)

------------------------------------------------------------------------
-- BOTÕES DO TOPO  (ícones em asset)
------------------------------------------------------------------------
local ICON_SIZE = 15
local hdrIcons = {}

local function headerIcon(btn, name, fallbackGlyph)
    local img = new("ImageLabel", {
        Size = UDim2.new(0, ICON_SIZE, 0, ICON_SIZE),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Image = "",
        ImageTransparency = 1,
        ImageColor3 = C.muted,
        ScaleType = Enum.ScaleType.Fit,
    }, btn)
    -- só aparece se o asset não carregar
    local fb = new("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Font = FONT_B,
        Text = fallbackGlyph,
        TextSize = 13,
        TextColor3 = C.muted,
        Visible = true,
    }, btn)
    hdrIcons[#hdrIcons + 1] = { img = img, fb = fb, name = name }
    return img, fb
end

-- ✕  fecha
local xBtn = new("TextButton", {
    Size = UDim2.new(0, 30, 0, 30),
    Position = UDim2.new(1, -74, 0, 19),
    BackgroundColor3 = C.item,
    BorderSizePixel = 0,
    Text = "",
    AutoButtonColor = false,
}, header)
corner(xBtn, UDim.new(0, 8))
border(xBtn, C.stroke)
local xImg, xFb = headerIcon(xBtn, "x", "✕")

-- □  maximiza (quadrado vazado)
local sqBtn = new("TextButton", {
    Size = UDim2.new(0, 30, 0, 30),
    Position = UDim2.new(1, -38, 0, 19),
    BackgroundColor3 = C.item,
    BorderSizePixel = 0,
    Text = "",
    AutoButtonColor = false,
}, header)
corner(sqBtn, UDim.new(0, 8))
border(sqBtn, C.stroke)
local sqImg, sqFb = headerIcon(sqBtn, "square", "□")

local function setBtnHover(btn, img, fb, on)
    local col = on and C.purple2 or C.muted
    img.ImageColor3 = col
    fb.TextColor3 = col
    btn.BackgroundColor3 = on and Color3.fromRGB(28, 21, 40) or C.item
end
xBtn.MouseEnter:Connect(function() setBtnHover(xBtn, xImg, xFb, true) end)
xBtn.MouseLeave:Connect(function() setBtnHover(xBtn, xImg, xFb, false) end)
sqBtn.MouseEnter:Connect(function() setBtnHover(sqBtn, sqImg, sqFb, true) end)
sqBtn.MouseLeave:Connect(function() setBtnHover(sqBtn, sqImg, sqFb, false) end)

------------------------------------------------------------------------
-- RAIL (abas)
------------------------------------------------------------------------
local rail = new("Frame", {
    Size = UDim2.new(0, 56, 1, -100),
    Position = UDim2.new(0, 16, 0, 84),
    BackgroundColor3 = C.rail,
    BorderSizePixel = 0,
}, main)
corner(rail, UDim.new(0, 14))
border(rail, C.stroke)

------------------------------------------------------------------------
-- CONTEÚDO + PAINEL DO AVATAR
------------------------------------------------------------------------
local content = new("Frame", {
    Size = UDim2.new(1, -302, 1, -100),
    Position = UDim2.new(0, 86, 0, 84),
    BackgroundColor3 = C.body,
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, main)
corner(content, UDim.new(0, 14))
border(content, C.stroke)

local avatarPanel = new("Frame", {
    Size = UDim2.new(0, 200, 1, -100),
    Position = UDim2.new(1, -216, 0, 84),
    BackgroundColor3 = C.rail,
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, main)
corner(avatarPanel, UDim.new(0, 14))
border(avatarPanel, C.stroke)

-- brilho roxo suave no fundo do avatar
local glow = new("Frame", {
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundColor3 = C.purple,
    BackgroundTransparency = 0,
    BorderSizePixel = 0,
}, avatarPanel)
new("UIGradient", {
    Rotation = 90,
    Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.82),
        NumberSequenceKeypoint.new(0.55, 1),
        NumberSequenceKeypoint.new(1, 0.9),
    }),
    Color = ColorSequence.new(Color3.fromRGB(120, 80, 210), Color3.fromRGB(6, 5, 9)),
}, glow)

------------------------------------------------------------------------
-- AVATAR 3D GIRANDO
------------------------------------------------------------------------
local viewport = new("ViewportFrame", {
    Size = UDim2.new(1, -18, 1, -18),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundTransparency = 1,
    Ambient = Color3.fromRGB(160, 150, 190),
    LightColor = Color3.fromRGB(255, 255, 255),
    LightDirection = Vector3.new(-0.4, -1, -0.7),
}, avatarPanel)

local world = new("WorldModel", {}, viewport)
local vcam = new("Camera", { FieldOfView = 30 }, viewport)
viewport.CurrentCamera = vcam

-- fallback 2D caso o clone do personagem falhe
local thumb = new("ImageLabel", {
    Size = UDim2.new(0.86, 0, 0.86, 0),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundTransparency = 1,
    Image = "",
    ScaleType = Enum.ScaleType.Fit,
    Visible = true,
}, avatarPanel)

local avatarParts = {}   -- { part = BasePart, cf = CFrame }
local spin = 0
local spinSpeed = 1.4
local spinning = true

local function clearAvatar()
    avatarParts = {}
    spin = 0
    for _, child in ipairs(world:GetChildren()) do
        pcall(function() child:Destroy() end)
    end
end

local function buildFrom(char)
    if not char then return false end
    if not char:FindFirstChild("HumanoidRootPart") then return false end

    local ok, clone = pcall(function()
        char.Archivable = true
        return char:Clone()
    end)
    if not ok or not clone then return false end

    -- ancora tudo
    for _, d in ipairs(clone:GetDescendants()) do
        if d:IsA("BasePart") then
            d.Anchored = true
            d.CanCollide = false
            d.CanQuery = false
            d.CanTouch = false
        end
    end

    -- tira o que pode mexer no modelo (mantem o Humanoid: roupa/acessorio
    -- so renderiza em modelo com Humanoid dentro do ViewportFrame)
    for _, d in ipairs(clone:GetDescendants()) do
        if d:IsA("Script") or d:IsA("LocalScript")
        or d:IsA("Sound") or d:IsA("ForceField") or d:IsA("BillboardGui")
        or d:IsA("ParticleEmitter") or d:IsA("Trail")
        or d:IsA("JointInstance") then
            pcall(function() d:Destroy() end)
        end
    end

    local hum = clone:FindFirstChildOfClass("Humanoid")
    if hum then
        pcall(function()
            hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
            hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
            hum.BreakJointsOnDeath = false
        end)
    end

    local root = clone:FindFirstChild("HumanoidRootPart") or clone:FindFirstChildWhichIsA("BasePart")
    if not root then
        clone:Destroy()
        return false
    end
    clone.PrimaryPart = root

    -- centraliza na origem
    local cf, size = clone:GetBoundingBox()
    if not cf or not size then
        clone:Destroy()
        return false
    end
    local center = cf.Position
    for _, d in ipairs(clone:GetDescendants()) do
        if d:IsA("BasePart") then
            d.CFrame = d.CFrame - center
        end
    end

    clearAvatar()

    avatarParts = {}
    for _, d in ipairs(clone:GetDescendants()) do
        if d:IsA("BasePart") then
            avatarParts[#avatarParts + 1] = { part = d, cf = d.CFrame }
        end
    end

    clone.Parent = world

    local h = math.max(size.Y, 1)
    local dist = h * 2.15 + 1.6
    vcam.CFrame = CFrame.new(Vector3.new(0, h * 0.03, dist), Vector3.new(0, 0, 0))

    thumb.Visible = false
    spin = 0
    return true
end

local function showFallback()
    if #avatarParts > 0 then return end
    thumb.Visible = true
    task.spawn(function()
        local ok, url = pcall(function()
            return Players:GetUserThumbnailAsync(
                LP.UserId,
                Enum.ThumbnailType.AvatarBust,
                Enum.ThumbnailSize.Size420x420
            )
        end)
        if ok and url then
            thumb.Image = url
        end
    end)
end

local function tryBuild(tries)
    task.spawn(function()
        for _ = 1, tries do
            local char = LP.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                local ok, built = pcall(buildFrom, char)
                if ok and built then return end
            end
            task.wait(0.25)
        end
        showFallback()
    end)
end

tryBuild(40)

bind(LP.CharacterAdded, function()
    clearAvatar()
    task.wait(0.5)
    tryBuild(20)
end)

bind(RunService.RenderStepped, function(dt)
    if not spinning or #avatarParts == 0 then return end
    spin = spin + dt * spinSpeed
    local rot = CFrame.Angles(0, spin, 0)
    for _, entry in ipairs(avatarParts) do
        if entry.part and entry.part.Parent then
            entry.part.CFrame = rot * entry.cf
        end
    end
end)

------------------------------------------------------------------------
-- WIDGETS
------------------------------------------------------------------------
local function makeToggle(parent, y, label, default, onChange, rowH)
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, rowH or 48),
        Position = UDim2.new(0, 0, 0, y),
        BackgroundColor3 = C.item,
        BorderSizePixel = 0,
    }, parent)
    corner(row, UDim.new(0, 10))
    border(row, C.stroke)

    new("TextLabel", {
        Size = UDim2.new(1, -80, 1, 0),
        Position = UDim2.new(0, 14, 0, 0),
        BackgroundTransparency = 1,
        Font = FONT_M,
        Text = label,
        TextSize = 12,
        TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)

    local track = new("Frame", {
        Size = UDim2.new(0, 38, 0, 20),
        Position = UDim2.new(1, -52, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundColor3 = Color3.fromRGB(34, 28, 46),
        BorderSizePixel = 0,
    }, row)
    corner(track, UDim.new(1, 0))

    local knob = new("Frame", {
        Size = UDim2.new(0, 14, 0, 14),
        Position = UDim2.new(0, 3, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundColor3 = C.muted,
        BorderSizePixel = 0,
    }, track)
    corner(knob, UDim.new(1, 0))

    local state = default and true or false
    local function apply()
        track.BackgroundColor3 = state and C.purple or Color3.fromRGB(34, 28, 46)
        knob.BackgroundColor3 = state and Color3.fromRGB(255, 255, 255) or C.muted
        knob.Position = state and UDim2.new(1, -17, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
        if onChange then onChange(state) end
    end
    apply()

    local btn = new("TextButton", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "",
    }, row)
    onClick(btn, function()
        state = not state
        -- feedback no toque (confirma que o clique chegou)
        row.BackgroundColor3 = Color3.fromRGB(48, 34, 72)
        task.delay(0.12, function()
            if row and row.Parent then
                row.BackgroundColor3 = C.item
            end
        end)
        print("[FUSION] " .. label .. " -> " .. (state and "on" or "off"))
        apply()
    end)
    return row
end

local function makeSlider(parent, y, label, minVal, maxVal, default, onChange, step)
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, 58),
        Position = UDim2.new(0, 0, 0, y),
        BackgroundColor3 = C.item,
        BorderSizePixel = 0,
    }, parent)
    corner(row, UDim.new(0, 10))
    border(row, C.stroke)

    new("TextLabel", {
        Size = UDim2.new(1, -100, 0, 24),
        Position = UDim2.new(0, 14, 0, 8),
        BackgroundTransparency = 1,
        Font = FONT_M,
        Text = label,
        TextSize = 12,
        TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)

    local valueLbl = new("TextLabel", {
        Size = UDim2.new(0, 80, 0, 24),
        Position = UDim2.new(1, -94, 0, 8),
        BackgroundTransparency = 1,
        Font = FONT_M,
        Text = "",
        TextSize = 12,
        TextColor3 = C.purple2,
        TextXAlignment = Enum.TextXAlignment.Right,
    }, row)

    -- area de toque maior que a barrinha (melhor no celular)
    local hitArea = new("TextButton", {
        Size = UDim2.new(1, -28, 0, 24),
        Position = UDim2.new(0, 14, 0, 32),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
    }, row)

    local bar = new("Frame", {
        Size = UDim2.new(1, 0, 0, 6),
        Position = UDim2.new(0, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundColor3 = Color3.fromRGB(34, 28, 46),
        BorderSizePixel = 0,
    }, hitArea)
    corner(bar, UDim.new(1, 0))

    local fill = new("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = C.purple,
        BorderSizePixel = 0,
    }, bar)
    corner(fill, UDim.new(1, 0))
    new("UIGradient", {
        Color = ColorSequence.new(C.purple, C.purple2),
    }, fill)

    local knob = new("Frame", {
        Size = UDim2.new(0, 16, 0, 16),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
    }, bar)
    corner(knob, UDim.new(1, 0))

    local value = default
    local function setValue(v, silent)
        value = math.clamp(v, minVal, maxVal)
        if step and step > 0 then
            value = minVal + math.floor((value - minVal) / step + 0.5) * step
            value = math.clamp(value, minVal, maxVal)
        end
        local a = (value - minVal) / (maxVal - minVal)
        fill.Size = UDim2.new(a, 0, 1, 0)
        knob.Position = UDim2.new(a, 0, 0.5, 0)
        if math.abs(value - math.floor(value)) < 0.001 then
            valueLbl.Text = string.format("%d", value)
        else
            valueLbl.Text = string.format("%.2f", value)
        end
        if not silent and onChange then onChange(value) end
    end
    setValue(default, true)

    -- acha o ScrollingFrame do painel pra nao rolar junto com o slider
    local hostScroll = nil
    do
        local p = row.Parent
        while p do
            if p:IsA("ScrollingFrame") then
                hostScroll = p
                break
            end
            p = p.Parent
        end
    end

    local dragging = false
    local function fromInput(pos)
        local ap = hitArea.AbsolutePosition
        local as = hitArea.AbsoluteSize
        if as.X <= 0 then return end
        local a = (pos.X - ap.X) / as.X
        setValue(minVal + a * (maxVal - minVal))
    end

    hitArea.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            if hostScroll then hostScroll.ScrollingEnabled = false end
            fromInput(input.Position)
        end
    end)
    bind(UserInputService.InputChanged, function(input)
        if not dragging then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
            fromInput(input.Position)
        end
    end)
    bind(UserInputService.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
            if hostScroll then hostScroll.ScrollingEnabled = true end
        end
    end)

    return row
end

------------------------------------------------------------------------
-- PÁGINAS
------------------------------------------------------------------------
local pages = {}
local function makePage(name)
    local p = new("Frame", {
        Size = UDim2.new(1, -28, 1, -28),
        Position = UDim2.new(0, 14, 0, 14),
        BackgroundTransparency = 1,
        Visible = false,
    }, content)
    pages[name] = p
    return p
end

local function pageHeader(parent, title, sub)
    new("TextLabel", {
        Size = UDim2.new(1, 0, 0, 22),
        BackgroundTransparency = 1,
        Font = FONT_B,
        Text = title,
        TextSize = 15,
        TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, parent)
    new("TextLabel", {
        Size = UDim2.new(1, 0, 0, 16),
        Position = UDim2.new(0, 0, 0, 22),
        BackgroundTransparency = 1,
        Font = FONT,
        Text = sub or "",
        TextSize = 11,
        TextColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, parent)
end

local function card(parent, y, h, title, desc, tag)
    local c = new("Frame", {
        Size = UDim2.new(1, 0, 0, h),
        Position = UDim2.new(0, 0, 0, y),
        BackgroundColor3 = C.item,
        BorderSizePixel = 0,
    }, parent)
    corner(c, UDim.new(0, 10))
    border(c, C.stroke)
    new("TextLabel", {
        Size = UDim2.new(1, -28, 0, 18),
        Position = UDim2.new(0, 14, 0, 12),
        BackgroundTransparency = 1,
        Font = FONT_B,
        Text = title,
        TextSize = 13,
        TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, c)
    new("TextLabel", {
        Size = UDim2.new(1, -28, 0, 16),
        Position = UDim2.new(0, 14, 0, 32),
        BackgroundTransparency = 1,
        Font = FONT,
        Text = desc or "",
        TextSize = 11,
        TextColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, c)
    if tag then
        local pillTag = new("Frame", {
            Size = UDim2.new(0, 74, 0, 20),
            Position = UDim2.new(1, -88, 0, 12),
            BackgroundColor3 = Color3.fromRGB(45, 32, 69),
            BorderSizePixel = 0,
        }, c)
        corner(pillTag, UDim.new(1, 0))
        new("TextLabel", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Font = FONT_M,
            Text = tag,
            TextSize = 10,
            TextColor3 = C.purple2,
        }, pillTag)
    end
    return c
end

-- INÍCIO --------------------------------------------------------------
local pInicio = makePage("inicio")
pageHeader(pInicio, "Início", "fusion hub · volleyball legends")

local hero = new("Frame", {
    Size = UDim2.new(1, 0, 0, 86),
    Position = UDim2.new(0, 0, 0, 46),
    BackgroundColor3 = Color3.fromRGB(23, 16, 36),
    BorderSizePixel = 0,
}, pInicio)
corner(hero, UDim.new(0, 12))
border(hero, C.purple, 1, 0.55)
new("UIGradient", {
    Rotation = 20,
    Color = ColorSequence.new(Color3.fromRGB(40, 24, 66), Color3.fromRGB(14, 10, 22)),
}, hero)
new("TextLabel", {
    Size = UDim2.new(1, -28, 0, 24),
    Position = UDim2.new(0, 16, 0, 14),
    BackgroundTransparency = 1,
    Font = FONT_B,
    Text = "FUSION HUB",
    TextSize = 19,
    TextColor3 = C.text,
    TextXAlignment = Enum.TextXAlignment.Left,
}, hero)
new("TextLabel", {
    Size = UDim2.new(1, -28, 0, 18),
    Position = UDim2.new(0, 16, 0, 38),
    BackgroundTransparency = 1,
    Font = FONT,
    Text = "interface carregada · v1.1",
    TextSize = 11,
    TextColor3 = C.muted,
    TextXAlignment = Enum.TextXAlignment.Left,
}, hero)
local dot = new("Frame", {
    Size = UDim2.new(0, 8, 0, 8),
    Position = UDim2.new(0, 17, 0, 63),
    BackgroundColor3 = C.green,
    BorderSizePixel = 0,
}, hero)
corner(dot, UDim.new(1, 0))
new("TextLabel", {
    Size = UDim2.new(1, -40, 0, 16),
    Position = UDim2.new(0, 32, 0, 59),
    BackgroundTransparency = 1,
    Font = FONT_M,
    Text = "online",
    TextSize = 10,
    TextColor3 = C.green,
    TextXAlignment = Enum.TextXAlignment.Left,
}, hero)

card(pInicio, 142, 64, "Executor", "Arceus X · mobile", "OK")
card(pInicio, 216, 64, "Tema", "preto & roxo", "UI")

-- COMBATE ------------------------------------------------------------
local pCombate = makePage("combate")
pageHeader(pCombate, "Combate", "esp · predictor · hitbox")

local hubAlive = true

------------------------------------------------------------------------
-- DETECCAO DA BOLA
------------------------------------------------------------------------
local BALL_WORDS = {
    "ball", "volley", "voley", "volei", "bola", "pelota",
    "sphere", "esfera", "vball",
}
local BAD_WORDS = {
    "spawn", "particle", "effect", "trigger", "zone", "marker",
    "goal", "decor", "fusion", "camera", "sound", "beam", "logo",
}

local function hasWord(name, words)
    local n = string.lower(tostring(name or ""))
    for _, word in ipairs(words) do
        if string.find(n, word, 1, true) then return true end
    end
    return false
end

local function inCharacter(part)
    local ok, res = pcall(function()
        local m = part:FindFirstAncestorOfClass("Model")
        while m do
            if Players:GetPlayerFromCharacter(m) then return true end
            -- qualquer rig com Humanoid (jogador, NPC, personagem custom)
            if m:FindFirstChildOfClass("Humanoid") then return true end
            local p = m.Parent
            m = p and p:FindFirstAncestorOfClass("Model") or nil
        end
        return false
    end)
    -- cuidado: "ok and res or true" transformava false em true
    if not ok then return true end
    return res == true
end

local function meshHasBall(part)
    local ok, res = pcall(function()
        if part:IsA("MeshPart") then
            return string.find(string.lower(part.MeshId), "ball", 1, true) ~= nil
        end
        local sm = part:FindFirstChildOfClass("SpecialMesh")
        if sm and sm.MeshId ~= "" then
            return string.find(string.lower(sm.MeshId), "ball", 1, true) ~= nil
        end
        return false
    end)
    return ok and res or false
end

local function parentHasBall(part)
    local ok, res = pcall(function()
        local a = part.Parent
        local depth = 0
        while a and a ~= Workspace and depth < 4 do
            -- nao usa o nome do personagem (jogador pode se chamar "Ball...")
            if Players:GetPlayerFromCharacter(a) or a:FindFirstChildOfClass("Humanoid") then
                return false
            end
            if hasWord(a.Name, BAD_WORDS) then return false end
            if hasWord(a.Name, BALL_WORDS) then return true end
            a = a.Parent
            depth = depth + 1
        end
        return false
    end)
    return ok and res or false
end

-- nome/mesh/pasta indicam bola (sem olhar formato)
local function hasBallName(part)
    return hasWord(part.Name, BALL_WORDS)
        or meshHasBall(part)
        or parentHasBall(part)
end

local function isSphere(part)
    if part.ClassName ~= "Part" then return false end
    local ok, res = pcall(function()
        return part.Shape == Enum.PartType.Ball
    end)
    return ok and res or false
end

local function isSmall(part)
    local s = part.Size
    return s.X <= 12 and s.Y <= 12 and s.Z <= 12
end

local function isBallCandidate(part)
    if not part or not part:IsA("BasePart") then return false end
    if not isSmall(part) then return false end
    if hasWord(part.Name, BAD_WORDS) then return false end

    local named = hasBallName(part)

    if inCharacter(part) then
        -- bola na mao de um jogador: so vale se o nome/mesh diz bola
        return named
    end

    -- no mapa: nome, mesh, pasta pai ou formato esferico
    return named or isSphere(part)
end

local function ballScore(part)
    local score = 0
    local n = string.lower(part.Name)
    if n == "ball" or n == "volleyball" or n == "bola" then score = score + 8 end
    if not part.Anchored then
        score = score + 6
    else
        score = score - 3
    end
    if part.AssemblyLinearVelocity.Magnitude > 0.5 then score = score + 4 end
    if part:IsA("MeshPart") then score = score + 1 end
    if isSphere(part) then score = score + 3 end
    if not part.CanCollide then score = score - 2 end
    return score
end

local function findBall()
    local best, bestScore = nil, -999
    local fast, fastSpeed = nil, 6          -- fallback: parte solta mais rapida
    local parts = Workspace:GetDescendants()

    for _, d in ipairs(parts) do
        if d:IsA("BasePart") then
            if isSmall(d) and not hasWord(d.Name, BAD_WORDS) then
                -- candidata por nome / mesh / formato / pasta pai
                if isBallCandidate(d) then
                    local score = ballScore(d)
                    if score > bestScore then
                        best, bestScore = d, score
                    end
                end

                -- candidata por movimento (bola com nome desconhecido)
                if not d.Anchored and d.CanCollide and d.Transparency < 0.95 then
                    local sp = d.AssemblyLinearVelocity.Magnitude
                    if sp > fastSpeed
                        and (not inCharacter(d) or hasBallName(d)) then
                        fast, fastSpeed = d, sp
                    end
                end
            end
        end
    end

    return best or fast
end

local ballRef = nil
local ballManual = false

-- a bola em cache continua valida mesmo depois da hitbox aumentar ela
local function validBall(p)
    if not (p and p.Parent and p:IsA("BasePart")) then return false end
    if ballManual and p == ballRef then return true end
    if inCharacter(p) and not hasBallName(p) then return false end
    return true
end

local lastScanMs = 0
local scanGap = 900

local function getBall()
    if validBall(ballRef) then return ballRef end

    -- bola em cache sumiu (fim de ponto / respawn): procura imediatamente
    if ballRef ~= nil then
        ballRef = nil
        lastScanMs = 0
        scanGap = 900
    end

    if ballManual then
        ballManual = false
    end

    -- nao varre o mapa todo a cada frame
    local now = nowMs()
    if now - lastScanMs < scanGap then
        return nil
    end
    lastScanMs = now

    local found = findBall()
    if found then
        scanGap = 900
        if found ~= ballRef then
            pcall(function()
                print("[FUSION] bola detectada: " .. found:GetFullName())
            end)
        end
    else
        -- se nao achou, espera mais antes de varrer de novo (evita lag)
        scanGap = math.min(scanGap * 1.5, 4000)
    end
    ballRef = found
    return ballRef
end

local function requestScan()
    lastScanMs = 0
    scanGap = 900
end

-- forca nova varredura quando o personagem respawna (inicio de partida)
bind(LP.CharacterAdded, requestScan)

-- e quando algo com nome de bola aparece no mapa
bind(Workspace.DescendantAdded, function(inst)
    if (inst:IsA("BasePart") or inst:IsA("Model")) and hasWord(inst.Name, BALL_WORDS) then
        requestScan()
    end
end)

------------------------------------------------------------------------
-- HITBOX (tamanho + cor + opacidade)
------------------------------------------------------------------------
local hitbox = {
    on = false,
    size = 12,
    opacity = 0.6,
    color = Color3.fromRGB(168, 85, 247),
    saved = {},
}

local function restoreOne(part, rec)
    if not (part and part.Parent and rec) then return end
    pcall(function()
        part.Size = rec.size
        part.Color = rec.color
        part.Transparency = rec.transparency
    end)
end

local function applyHitbox()
    local ball = getBall()
    if not ball then return end
    if inCharacter(ball) and not hasBallName(ball) then return end

    -- se a bola mudou (respawn / marcacao manual), devolve a antiga ao normal
    for old, rec in pairs(hitbox.saved) do
        if old ~= ball then
            restoreOne(old, rec)
            hitbox.saved[old] = nil
        elseif not (old and old.Parent) then
            hitbox.saved[old] = nil
        end
    end

    local rec = hitbox.saved[ball]
    if not rec then
        rec = {
            size = ball.Size,
            color = ball.Color,
            transparency = ball.Transparency,
        }
        hitbox.saved[ball] = rec
    end

    local base = rec.size
    local v = math.max(hitbox.size, base.X, base.Y, base.Z)
    pcall(function()
        ball.Size = Vector3.new(v, v, v)
        ball.Color = hitbox.color
        ball.Transparency = math.clamp(1 - hitbox.opacity, 0, 1)
    end)
end

local function restoreHitbox()
    for part, rec in pairs(hitbox.saved) do
        restoreOne(part, rec)
    end
    hitbox.saved = {}
end

------------------------------------------------------------------------
-- TAG EM CIMA DA BOLA (confirma que achou)
------------------------------------------------------------------------
local ballTag = { part = nil }

local function ensureBallTag()
    if ballTag.part and ballTag.part.Parent then return ballTag.part end

    local holder = new("Part", {
        Name = "FusionTagHolder",
        Anchored = true,
        CanCollide = false,
        CanQuery = false,
        CanTouch = false,
        CastShadow = false,
        Transparency = 1,
        Size = Vector3.new(0.2, 0.2, 0.2),
        Parent = Workspace,
    })

    local billboard = new("BillboardGui", {
        Name = "FusionTagGui",
        Size = UDim2.new(0, 170, 0, 26),
        AlwaysOnTop = true,
        LightInfluence = 0,
        MaxDistance = 500,
        Adornee = holder,
        Parent = holder,
    })

    new("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Font = FONT_B,
        Text = "BOLA",
        TextSize = 13,
        TextColor3 = Color3.fromRGB(205, 170, 255),
        TextStrokeTransparency = 0.35,
        TextStrokeColor3 = Color3.fromRGB(18, 10, 28),
    }, billboard)

    ballTag.part = holder
    return holder
end

local function hideBallTag()
    if ballTag.part then
        pcall(function() ballTag.part:Destroy() end)
        ballTag.part = nil
    end
end

local function updateBallTag(ball)
    if not ball then
        hideBallTag()
        return
    end
    local holder = ensureBallTag()
    holder.CFrame = CFrame.new(ball.Position + Vector3.new(0, 2.2, 0))
end

------------------------------------------------------------------------
-- ESP: LINHA DA CABEÇA ATÉ A BOLA
------------------------------------------------------------------------
local esp = { on = false, lines = {} }

local drawingOk = pcall(function()
    local l = Drawing.new("Line")
    l:Remove()
end)

local function getLine(plr)
    local l = esp.lines[plr]
    if l then return l end
    if not drawingOk then return nil end
    local okNew, made = pcall(function() return Drawing.new("Line") end)
    if not okNew or not made then
        drawingOk = false
        return nil
    end
    l = made
    l.Thickness = 3
    l.Color = Color3.fromRGB(168, 85, 247)
    l.Transparency = 0.35
    l.Visible = false
    esp.lines[plr] = l
    return l
end

local function clearEsp()
    for _, l in pairs(esp.lines) do
        pcall(function() l:Remove() end)
    end
    esp.lines = {}
end

local function updateEsp()
    local camera = Workspace.CurrentCamera
    if not camera then return end
    local ball = getBall()
    local ballPos = ball and ball.Position or nil

    for _, plr in ipairs(Players:GetPlayers()) do
        local line = getLine(plr)
        if line then
            local head = nil
            if plr ~= LP and plr.Character then
                head = plr.Character:FindFirstChild("Head")
                    or plr.Character:FindFirstChild("HumanoidRootPart")
            end
            if head and not head:IsA("BasePart") then
                head = nil
            end
            if head and ballPos then
                local hsp, hOn = camera:WorldToViewportPoint(head.Position)
                local bsp, bOn = camera:WorldToViewportPoint(ballPos)
                if hsp.Z > 0 and bsp.Z > 0 then
                    line.From = Vector2.new(hsp.X, hsp.Y)
                    line.To = Vector2.new(bsp.X, bsp.Y)
                    line.Visible = (hOn or bOn)
                else
                    line.Visible = false
                end
            else
                line.Visible = false
            end
        end
    end
end

bind(Players.PlayerRemoving, function(plr)
    local l = esp.lines[plr]
    if l then
        pcall(function() l:Remove() end)
        esp.lines[plr] = nil
    end
end)

------------------------------------------------------------------------
-- BALL PREDICTOR
------------------------------------------------------------------------
local predict = { on = false, pad = nil, anchor = nil }
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true

local function hidePredict()
    if predict.pad then
        pcall(function() predict.pad:Destroy() end)
        predict.pad = nil
    end
    if predict.anchor then
        pcall(function() predict.anchor:Destroy() end)
        predict.anchor = nil
    end
end

local function ensureMarker()
    if not (predict.pad and predict.pad.Parent) then
        predict.pad = new("Part", {
            Name = "FusionPredictCircle",
            Anchored = true,
            CanCollide = false,
            CanQuery = false,
            CanTouch = false,
            CastShadow = false,
            Material = Enum.Material.Neon,
            Color = Color3.fromRGB(168, 85, 247),
            Transparency = 0.35,
            Shape = Enum.PartType.Cylinder,
            Size = Vector3.new(0.12, 6, 6),
            TopSurface = Enum.SurfaceType.Smooth,
            BottomSurface = Enum.SurfaceType.Smooth,
            Parent = Workspace,
        })
    end

    -- ancora invisivel (sem rotacao) so pro texto nao sair do lugar
    if not (predict.anchor and predict.anchor.Parent) then
        local anchor = new("Part", {
            Name = "FusionPredictAnchor",
            Anchored = true,
            CanCollide = false,
            CanQuery = false,
            CanTouch = false,
            CastShadow = false,
            Transparency = 1,
            Size = Vector3.new(0.2, 0.2, 0.2),
            Parent = Workspace,
        })

        local billboard = new("BillboardGui", {
            Name = "FusionPredictLabel",
            Size = UDim2.new(0, 240, 0, 36),
            AlwaysOnTop = true,
            MaxDistance = 800,
            LightInfluence = 0,
            Adornee = anchor,
            Parent = anchor,
        })

        new("TextLabel", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Font = FONT_B,
            Text = "BALL PREDICTION",
            TextSize = 16,
            TextColor3 = Color3.fromRGB(205, 170, 255),
            TextStrokeTransparency = 0.3,
            TextStrokeColor3 = Color3.fromRGB(18, 10, 28),
        }, billboard)

        predict.anchor = anchor
    end
end

local function groundRay(x, z, topY)
    local hit = nil
    pcall(function()
        hit = Workspace:Raycast(
            Vector3.new(x, topY, z),
            Vector3.new(0, -(math.abs(topY) + 1000), 0),
            rayParams
        )
    end)
    return hit and hit.Position.Y or nil
end

local function updatePredict()
    local ball = getBall()
    if not ball then
        hidePredict()
        return
    end

    local pos = ball.Position
    local vel = ball.AssemblyLinearVelocity
    local g = Workspace.Gravity

    -- ignora a bola e todos os personagens no raycast
    local filter = { ball }
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr.Character then
            filter[#filter + 1] = plr.Character
        end
    end
    pcall(function()
        rayParams.FilterDescendantsInstances = filter
    end)

    local function solveT(gy)
        local t = 0
        if g > 0.01 then
            local disc = vel.Y * vel.Y + 2 * g * (pos.Y - gy)
            if disc < 0 then disc = 0 end
            t = (vel.Y + math.sqrt(disc)) / g
        elseif math.abs(vel.Y) > 0.01 then
            t = (pos.Y - gy) / math.abs(vel.Y)
        end
        return math.clamp(t, 0, 8)
    end

    local topY = pos.Y + 2
    local groundY = groundRay(pos.X, pos.Z, topY) or (pos.Y - 120)
    local t = solveT(groundY)
    local landX = pos.X + vel.X * t
    local landZ = pos.Z + vel.Z * t

    -- segunda passada: corrige a altura usando o ponto de queda
    local gy2 = groundRay(landX, landZ, topY)
    if gy2 then
        groundY = gy2
        t = solveT(groundY)
        landX = pos.X + vel.X * t
        landZ = pos.Z + vel.Z * t
    end

    local snapY = groundRay(landX, landZ, groundY + 12)
    local finalY = snapY or groundY

    ensureMarker()
    if not predict.pad or not predict.anchor then return end

    local spot = Vector3.new(landX, finalY + 0.1, landZ)
    predict.pad.Color = hitbox.color
    predict.pad.CFrame = CFrame.new(spot) * CFrame.Angles(0, 0, math.pi / 2)
    predict.pad.Transparency = 0.32 + 0.12 * math.abs(math.sin(nowMs() / 300))
    predict.anchor.CFrame = CFrame.new(spot + Vector3.new(0, 3.4, 0))
end

------------------------------------------------------------------------
-- CONTEUDO ROLAVEL
------------------------------------------------------------------------
local pScroll = new("ScrollingFrame", {
    Size = UDim2.new(1, 0, 1, -44),
    Position = UDim2.new(0, 0, 0, 44),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    CanvasSize = UDim2.new(0, 0, 0, 500),
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = C.purple,
    ScrollingDirection = Enum.ScrollingDirection.Y,
}, pCombate)

------------------------------------------------------------------------
-- STATUS
------------------------------------------------------------------------
local statusRow = new("Frame", {
    Size = UDim2.new(1, 0, 0, 44),
    Position = UDim2.new(0, 0, 0, 396),
    BackgroundColor3 = C.item,
    BorderSizePixel = 0,
}, pScroll)
corner(statusRow, UDim.new(0, 10))
border(statusRow, C.stroke)

local statusDot = new("Frame", {
    Size = UDim2.new(0, 8, 0, 8),
    Position = UDim2.new(0, 15, 0.5, 0),
    AnchorPoint = Vector2.new(0, 0.5),
    BackgroundColor3 = C.muted,
    BorderSizePixel = 0,
}, statusRow)
corner(statusDot, UDim.new(1, 0))

local statusLbl = new("TextLabel", {
    Size = UDim2.new(1, -40, 1, 0),
    Position = UDim2.new(0, 30, 0, 0),
    BackgroundTransparency = 1,
    Font = FONT_M,
    Text = "tudo desativado",
    TextSize = 11,
    TextColor3 = C.muted,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
}, statusRow)

local function refreshStatus()
    local bits = {}
    if esp.on then
        local n = 0
        for _, l in pairs(esp.lines) do
            local vis = false
            pcall(function() vis = l.Visible end)
            if vis then n = n + 1 end
        end
        bits[#bits + 1] = "esp: " .. n .. (n == 1 and " linha" or " linhas")
    end
    if predict.on then bits[#bits + 1] = "predictor" end
    if hitbox.on then bits[#bits + 1] = "hitbox " .. math.floor(hitbox.size) end

    if #bits == 0 then
        statusDot.BackgroundColor3 = C.muted
        statusLbl.TextColor3 = C.muted
        statusLbl.Text = "tudo desativado"
        return
    end

    local ball = getBall()
    if ball then
        bits[#bits + 1] = "bola: " .. ball.Name .. (ballManual and " (m)" or "")
        statusDot.BackgroundColor3 = C.green
        statusLbl.TextColor3 = C.green
    else
        bits[#bits + 1] = "bola nao encontrada"
        statusDot.BackgroundColor3 = C.purple2
        statusLbl.TextColor3 = C.purple2
    end
    statusLbl.Text = table.concat(bits, " · ")
end

------------------------------------------------------------------------
-- CONTROLES
------------------------------------------------------------------------
makeToggle(pScroll, 0, "ESP cabeça → bola (linha)", false, function(on)
    esp.on = on
    if on then
        requestScan()
    else
        clearEsp()
    end
    refreshStatus()
end, 44)

makeToggle(pScroll, 52, "Ball predictor", false, function(on)
    predict.on = on
    if on then
        requestScan()
    else
        hidePredict()
    end
    refreshStatus()
end, 44)

makeToggle(pScroll, 104, "Expandir hitbox da bola", false, function(on)
    hitbox.on = on
    if not on then
        restoreHitbox()
    else
        requestScan()
        applyHitbox()
    end
    refreshStatus()
end, 44)

makeSlider(pScroll, 156, "Tamanho da hitbox (studs)", 1, 60, 12, function(v)
    hitbox.size = v
    if hitbox.on then applyHitbox() end
end, 1)

-- cor da hitbox
new("TextLabel", {
    Size = UDim2.new(1, 0, 0, 16),
    Position = UDim2.new(0, 4, 0, 222),
    BackgroundTransparency = 1,
    Font = FONT_M,
    Text = "Cor da hitbox",
    TextSize = 11,
    TextColor3 = C.muted,
    TextXAlignment = Enum.TextXAlignment.Left,
}, pScroll)

local swatchRow = new("Frame", {
    Size = UDim2.new(1, 0, 0, 30),
    Position = UDim2.new(0, 2, 0, 240),
    BackgroundTransparency = 1,
}, pScroll)

local PALETTE = {
    Color3.fromRGB(168, 85, 247),
    Color3.fromRGB(236, 72, 153),
    Color3.fromRGB(34, 211, 238),
    Color3.fromRGB(74, 222, 128),
    Color3.fromRGB(250, 204, 21),
    Color3.fromRGB(248, 113, 113),
}
local swatches = {}

local function setPalette(col)
    hitbox.color = col
    for _, sw in ipairs(swatches) do
        local on = (sw.color == col)
        sw.stroke.Color = on and Color3.fromRGB(255, 255, 255) or C.stroke
        sw.stroke.Thickness = on and 2 or 1
    end
    if hitbox.on then applyHitbox() end
end

for i, col in ipairs(PALETTE) do
    local b = new("TextButton", {
        Size = UDim2.new(0, 28, 0, 28),
        Position = UDim2.new(0, (i - 1) * 36, 0, 0),
        BackgroundColor3 = col,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
    }, swatchRow)
    corner(b, UDim.new(0, 8))
    local st = new("UIStroke", { Color = C.stroke, Thickness = 1 }, b)
    swatches[#swatches + 1] = { btn = b, color = col, stroke = st }
    onClick(b, function() setPalette(col) end)
end
setPalette(hitbox.color)

makeSlider(pScroll, 276, "Opacidade da hitbox", 0, 1, 0.6, function(v)
    hitbox.opacity = v
    if hitbox.on then applyHitbox() end
end, 0.05)

------------------------------------------------------------------------
-- MARCAR BOLA MANUALMENTE (fallback se a deteccao falhar)
------------------------------------------------------------------------
local markMode = false
local markBtn = new("TextButton", {
    Size = UDim2.new(1, 0, 0, 44),
    Position = UDim2.new(0, 0, 0, 344),
    BackgroundColor3 = C.item,
    BorderSizePixel = 0,
    Font = FONT_M,
    Text = "Marcar bola manualmente",
    TextSize = 12,
    TextColor3 = C.text,
    AutoButtonColor = false,
}, pScroll)
corner(markBtn, UDim.new(0, 10))
border(markBtn, C.stroke)

-- botao pequeno que aparece enquanto voce escolhe a bola
local markHint = new("TextButton", {
    Size = UDim2.new(0, 230, 0, 46),
    Position = UDim2.new(0.5, 0, 0, 92),
    AnchorPoint = Vector2.new(0.5, 0),
    BackgroundColor3 = C.bg,
    BorderSizePixel = 0,
    Font = FONT_M,
    TextSize = 12,
    TextColor3 = C.text,
    Text = "toque na bola  ·  cancelar",
    AutoButtonColor = false,
    Visible = false,
}, screen)
corner(markHint, UDim.new(1, 0))
border(markHint, C.purple, 1, 0.2)

local function setMarkMode(on)
    markMode = on
    markBtn.Text = on and "toque na bola..." or "Marcar bola manualmente"
    markBtn.TextColor3 = on and C.purple2 or C.text

    -- esconde a janela pra voce conseguir tocar na bola (celular)
    markHint.Visible = on
    if on then
        main.Visible = false
        float.Visible = false
    else
        main.Visible = true
        float.Visible = false
    end
end

onClick(markBtn, function()
    setMarkMode(not markMode)
end)

onClick(markHint, function()
    setMarkMode(false)
end)

bind(UserInputService.InputBegan, function(input, processed)
    if not markMode then return end
    if processed then return end
    if input.UserInputType ~= Enum.UserInputType.Touch
    and input.UserInputType ~= Enum.UserInputType.MouseButton1 then
        return
    end

    local camera = Workspace.CurrentCamera
    if not camera then return end

    local pos = input.Position

    -- nao marca nada quando o toque cai em cima da janela / do aviso
    local box = (markHint and markHint.Visible) and markHint or main
    if box and box.Visible then
        local ap, as = box.AbsolutePosition, box.AbsoluteSize
        if pos.X >= ap.X and pos.X <= ap.X + as.X
        and pos.Y >= ap.Y and pos.Y <= ap.Y + as.Y then
            return
        end
    end

    local ray = camera:ScreenPointToRay(pos.X, pos.Y)
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    local filter = {}
    if LP.Character then filter[#filter + 1] = LP.Character end
    rp.FilterDescendantsInstances = filter

    local hit = Workspace:Raycast(ray.Origin, ray.Direction * 600, rp)
    if hit and hit.Instance and hit.Instance:IsA("BasePart")
        and (not inCharacter(hit.Instance) or hasBallName(hit.Instance)) then
        ballRef = hit.Instance
        ballManual = true
        setMarkMode(false)
        local shownName = tostring(hit.Instance.Name or "?")
        if #shownName > 16 then shownName = shownName:sub(1, 16) .. "..." end
        markBtn.Text = "marcada: " .. shownName
        task.delay(1.8, function()
            if not markMode and markBtn and markBtn.Parent then
                markBtn.Text = "Marcar bola manualmente"
            end
        end)
        pcall(function()
            print("[FUSION] bola marcada: " .. hit.Instance:GetFullName())
        end)
        if esp.on then updateEsp() end
        if predict.on then updatePredict() end
        if hitbox.on then applyHitbox() end
        refreshStatus()
    end
end)

new("TextLabel", {
    Size = UDim2.new(1, 0, 0, 28),
    Position = UDim2.new(0, 4, 0, 456),
    BackgroundTransparency = 1,
    Font = FONT,
    Text = "se nao achar a bola, usa 'marcar bola' e toca nela",
    TextSize = 10,
    TextColor3 = C.muted,
    TextXAlignment = Enum.TextXAlignment.Left,
}, pScroll)

------------------------------------------------------------------------
-- LOOPS
------------------------------------------------------------------------
local frameCount = 0
bind(RunService.RenderStepped, function()
    frameCount = frameCount + 1

    if esp.on then updateEsp() end
    if predict.on then updatePredict() end

    if hitbox.on and frameCount % 3 == 0 then
        applyHitbox()
    end

    if (hitbox.on or predict.on) and frameCount % 4 == 0 then
        local tagBall = getBall()
        if tagBall then
            updateBallTag(tagBall)
        else
            hideBallTag()
        end
    elseif not (hitbox.on or predict.on) then
        hideBallTag()
    end
end)

task.spawn(function()
    while hubAlive do
        if esp.on or predict.on or hitbox.on then
            refreshStatus()
        end
        task.wait(0.6)
    end
end)

-- CONFIG -------------------------------------------------------------
local pConfig = makePage("config")
pageHeader(pConfig, "Configurações", "ajustes da interface")

makeSlider(pConfig, 46, "Escala da interface", 0.6, 1.4, 1, function(v)
    userScale = v
    fitScale()
end, 0.05)
makeSlider(pConfig, 112, "Velocidade do giro", 0, 4, 1.4, function(v)
    spinSpeed = v
end, 0.1)
makeToggle(pConfig, 178, "Girar avatar", true, function(on)
    spinning = on
end)

-- JOGO ---------------------------------------------------------------
local pJogo = makePage("jogo")
pageHeader(pJogo, "Jogo", "volleyball legends")
card(pJogo, 46, 64, "Modo", "partidas rápidas · treino", "LIVE")
card(pJogo, 120, 64, "Servidor", "conectado ao servidor atual", "PING")
card(pJogo, 194, 64, "Conta", LP.Name or "jogador", "YOU")

-- LOJA ---------------------------------------------------------------
local pLoja = makePage("loja")
pageHeader(pLoja, "Loja", "conteúdo do fusion hub")
card(pLoja, 46, 64, "Robux", "pacotes disponíveis no jogo", "SHOP")
card(pLoja, 120, 64, "Gamepasses", "itens exclusivos", "STORE")
card(pLoja, 194, 64, "Discord", "discord.gg/R4A3E3qes", "JOIN")

------------------------------------------------------------------------
-- ABAS
------------------------------------------------------------------------
local TABS = {
    { key = "inicio",  icon = "file-text",       glyph = "▤" },
    { key = "combate", icon = "swords", glyph = "⚔" },
    { key = "config",  icon = "settings",        glyph = "⚙" },
    { key = "jogo",    icon = "gamepad-2",       glyph = "▭" },
    { key = "loja",    icon = "shopping-cart",   glyph = "▦" },
}

local tabButtons = {}
local function selectTab(key)
    for _, p in pairs(pages) do
        p.Visible = false
    end
    if pages[key] then pages[key].Visible = true end
    for _, tb in ipairs(tabButtons) do
        local on = (tb.key == key)
        tb.btn.BackgroundColor3 = on and C.item or C.rail
        local col = on and C.text or C.muted
        tb.slot.img.ImageColor3 = col
        tb.slot.txt.TextColor3 = col
        tb.bar.Visible = on
    end
end

local iconSlots = {}
local function makeIcon(parent, name, glyph, color)
    local img = new("ImageLabel", {
        Size = UDim2.new(0, 19, 0, 19),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        ImageTransparency = 1,
        ImageColor3 = color,
    }, parent)
    local txt = new("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Font = FONT_B,
        Text = glyph,
        TextSize = 15,
        TextColor3 = color,
    }, parent)
    local slot = { img = img, txt = txt, name = name }
    iconSlots[#iconSlots + 1] = slot
    return slot
end

for i, t in ipairs(TABS) do
    local btn = new("TextButton", {
        Size = UDim2.new(0, 40, 0, 40),
        Position = UDim2.new(0, 8, 0, 12 + (i - 1) * 46),
        BackgroundColor3 = C.rail,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
    }, rail)
    corner(btn, UDim.new(0, 10))

    local bar = new("Frame", {
        Size = UDim2.new(0, 2, 0, 16),
        Position = UDim2.new(0, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundColor3 = C.purple2,
        BorderSizePixel = 0,
        Visible = false,
    }, btn)

    local slot = makeIcon(btn, t.icon, t.glyph, C.muted)
    tabButtons[#tabButtons + 1] = { btn = btn, slot = slot, bar = bar, key = t.key }

    onClick(btn, function() selectTab(t.key) end)
end
selectTab("inicio")

-- tenta carregar os ícones Lucide (mesmo estilo da referência)
task.spawn(function()
    local ok, Lucide = pcall(function()
        return loadstring(game:HttpGet("https://github.com/latte-soft/lucide-roblox/releases/download/0.1.3/lucide-roblox.luau"))()
    end)
    if ok and Lucide then
        for _, slot in ipairs(iconSlots) do
            local ok2, asset = pcall(Lucide.GetAsset, slot.name, 19)
            if ok2 and asset then
                slot.img.Image = asset.Url
                slot.img.ImageRectOffset = asset.ImageRectOffset
                slot.img.ImageRectSize = asset.ImageRectSize
                slot.img.ImageTransparency = 0
                slot.txt.Visible = false
            end
        end
        for _, h in ipairs(hdrIcons) do
            local ok2, asset = pcall(Lucide.GetAsset, h.name, ICON_SIZE * 2)
            if ok2 and asset then
                h.img.Image = asset.Url
                h.img.ImageRectOffset = asset.ImageRectOffset
                h.img.ImageRectSize = asset.ImageRectSize
                h.img.ImageTransparency = 0
                h.fb.Visible = false
                h.loaded = true
            end
        end
    end
    -- sem asset? mostra o glifo como último recurso
    for _, h in ipairs(hdrIcons) do
        if not h.loaded then
            h.img.Visible = false
            h.fb.Visible = true
        end
    end
end)

------------------------------------------------------------------------
-- DRAG
------------------------------------------------------------------------
local function overButton(pos)
    for _, b in ipairs({ xBtn, sqBtn }) do
        local ap, as = b.AbsolutePosition, b.AbsoluteSize
        if pos.X >= ap.X and pos.X <= ap.X + as.X
        and pos.Y >= ap.Y and pos.Y <= ap.Y + as.Y then
            return true
        end
    end
    return false
end

local dragging, startInput, startPos = false, nil, nil
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        if uiPressed or overButton(input.Position) then return end
        dragging = true
        startInput = input.Position
        startPos = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)
bind(UserInputService.InputChanged, function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
    or input.UserInputType == Enum.UserInputType.Touch) then
        local d = input.Position - startInput
        main.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + d.X,
            startPos.Y.Scale, startPos.Y.Offset + d.Y
        )
    end
end)

------------------------------------------------------------------------
-- AÇÕES
------------------------------------------------------------------------
local maxed = false
local function toggleMax()
    maxed = not maxed
    main.Size = maxed and MAX_SIZE or NORMAL_SIZE
    fitScale()
end
onClick(sqBtn, toggleMax)

guardButton(xBtn)
guardButton(sqBtn)

-- ✕ fecha a janela e deixa o botão flutuante
local function closeToFloat()
    setMarkMode(false)
    uiPressed = false
    main.Visible = false
    float.Visible = true
end
onClick(xBtn, closeToFloat)

------------------------------------------------------------------------
-- BOTÃO FLUTUANTE: arrastar e reabrir
------------------------------------------------------------------------
local floatDrag, floatMoved = false, false
local floatStartPos, floatStartInput = nil, nil

float.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        floatDrag = true
        floatMoved = false
        floatStartInput = input.Position
        floatStartPos = float.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                floatDrag = false
            end
        end)
    end
end)

bind(UserInputService.InputChanged, function(input)
    if not floatDrag then return end
    if input.UserInputType == Enum.UserInputType.MouseMovement
    or input.UserInputType == Enum.UserInputType.Touch then
        local d = input.Position - floatStartInput
        if d.Magnitude > 6 then floatMoved = true end
        float.Position = UDim2.new(
            floatStartPos.X.Scale, floatStartPos.X.Offset + d.X,
            floatStartPos.Y.Scale, floatStartPos.Y.Offset + d.Y
        )
    end
end)

local function reopen()
    if floatMoved then return end
    uiPressed = false
    main.Visible = true
    float.Visible = false
end
onClick(float, reopen)

------------------------------------------------------------------------
-- UNLOAD
------------------------------------------------------------------------
local function Unload()
    hubAlive = false
    restoreHitbox()
    clearEsp()
    hidePredict()
    hideBallTag()
    for _, c in ipairs(conns) do
        pcall(function() c:Disconnect() end)
    end
    conns = {}
    if camConn then
        pcall(function() camConn:Disconnect() end)
        camConn = nil
    end
    clearAvatar()
    pcall(function() screen:Destroy() end)
    GENV.FusionHub = nil
end

GENV.FusionHub = { Unload = Unload, Show = function()
    main.Visible = true
    float.Visible = false
end }

print("[FUSION HUB] interface carregada")
