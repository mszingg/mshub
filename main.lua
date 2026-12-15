--[[
    FUSION HUB · Volleyball Legends
    Interface preta/roxa com avatar 3D girando e busca. Abas: Combate (hitbox da bola), ESP, Spins, Misc, Config.
    Botão quadrado (ícone F) no canto superior direito abre e fecha a janela.
    A versão anterior (ESP, predictor, hitbox) está em legacy.lua.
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
    bg      = Color3.fromRGB(16, 11, 26),
    body    = Color3.fromRGB(12, 8, 20),
    rail    = Color3.fromRGB(19, 13, 31),
    item    = Color3.fromRGB(27, 19, 44),
    stroke  = Color3.fromRGB(46, 33, 72),
    discord = Color3.fromRGB(24, 17, 38),
    text    = Color3.fromRGB(246, 246, 250),
    muted   = Color3.fromRGB(150, 142, 168),
    purple  = Color3.fromRGB(124, 58, 237),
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
    Visible = false,   -- abre so quando clicar no botao F
}, screen)
corner(main, UDim.new(0, 20))
border(main, C.stroke)

local uiScale = new("UIScale", { Scale = 1 }, main)
local userScale = 1

local function fitScale()
    local cam = Workspace.CurrentCamera
    if not cam then return end
    local w = main.Size.X.Offset
    local h = main.Size.Y.Offset
    local vp = cam.ViewportSize
    local s = math.min(vp.X / (w + 280), vp.Y / (h + 60), 1)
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
-- BOTÃO NO CANTO SUPERIOR DIREITO (abre/fecha a interface)
------------------------------------------------------------------------
-- logo "F" embutido (PNG 128x128 em base64): vira arquivo e depois asset
local LOGO_B64 = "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"

local function b64decode(data)
    local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    data = string.gsub(data, "[^" .. chars .. "=]", "")
    local bits = string.gsub(data, ".", function(x)
        if x == "=" then return "" end
        local f = string.find(chars, x, 1, true) - 1
        local r = ""
        for i = 6, 1, -1 do
            r = r .. ((f % 2 ^ i - f % 2 ^ (i - 1) > 0) and "1" or "0")
        end
        return r
    end)
    local out = string.gsub(bits, "%d%d%d?%d?%d?%d?%d?%d?", function(x)
        if #x ~= 8 then return "" end
        local c = 0
        for i = 1, 8 do
            if string.sub(x, i, i) == "1" then c = c + 2 ^ (8 - i) end
        end
        return string.char(c)
    end)
    return out
end

local logoSlots = {}   -- { img = ImageLabel, fb = TextLabel }

-- quadrado no canto superior direito: abre/fecha a janela
local float = new("TextButton", {
    Size = UDim2.new(0, 52, 0, 52),
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -16, 0, 12),
    BackgroundColor3 = Color3.fromRGB(0, 0, 0),
    BorderSizePixel = 0,
    Text = "",
    AutoButtonColor = false,
    Visible = true,
}, screen)
corner(float, UDim.new(0, 3))
new("UIStroke", { Color = C.purple, Thickness = 1.5, Transparency = 0.2 }, float)
do
    local img = new("ImageLabel", {
        Size = UDim2.new(1, -6, 1, -6),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        ImageTransparency = 1,
        ScaleType = Enum.ScaleType.Fit,
    }, float)
    local fb = new("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Font = FONT_B,
        Text = "F",
        TextSize = 26,
        TextColor3 = C.text,
    }, float)
    logoSlots[#logoSlots + 1] = { img = img, fb = fb }
end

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
-- HEADER  (titulo + pills + busca)
------------------------------------------------------------------------
local HEADER_H = 84
local header = new("Frame", {
    Size = UDim2.new(1, 0, 0, HEADER_H),
    BackgroundTransparency = 1,
}, main)

local UIX = {}   -- referencias da interface (evita estourar o limite de locals)

do
    -- linha roxa com brilho no meio
    local accent = new("Frame", {
        Size = UDim2.new(1, 0, 0, 1),
        Position = UDim2.new(0, 0, 0, HEADER_H),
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

    -- logo quadrado arredondado
    local logo = new("Frame", {
        Size = UDim2.new(0, 48, 0, 48),
        Position = UDim2.new(0, 18, 0, 18),
        BackgroundColor3 = Color3.fromRGB(30, 20, 52),
        BorderSizePixel = 0,
    }, header)
    corner(logo, UDim.new(0, 14))
    new("UIStroke", { Color = C.purple, Thickness = 1, Transparency = 0.35 }, logo)
    new("UIGradient", {
        Rotation = 45,
        Color = ColorSequence.new(Color3.fromRGB(78, 42, 142), Color3.fromRGB(20, 13, 36)),
    }, logo)
    local logoImg = new("ImageLabel", {
        Size = UDim2.new(1, -8, 1, -8),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        ImageTransparency = 1,
        ScaleType = Enum.ScaleType.Fit,
    }, logo)
    local logoFb = new("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Font = FONT_B,
        Text = "F",
        TextSize = 22,
        TextColor3 = C.text,
    }, logo)
    logoSlots[#logoSlots + 1] = { img = logoImg, fb = logoFb }

    -- titulo + subtitulo
    new("TextLabel", {
        Position = UDim2.new(0, 80, 0, 12),
        Size = UDim2.new(0, 220, 0, 20),
        BackgroundTransparency = 1,
        Font = FONT_B,
        Text = "Fusion Hub",
        TextSize = 16,
        TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, header)
    new("TextLabel", {
        Position = UDim2.new(0, 80, 0, 31),
        Size = UDim2.new(0, 240, 0, 14),
        BackgroundTransparency = 1,
        Font = FONT,
        Text = "Volleyball Legends",
        TextSize = 11,
        TextColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, header)

    -- pills (relogio + discord)
    local function pillBox(x, w, text)
        local p = new("Frame", {
            Size = UDim2.new(0, w, 0, 24),
            Position = UDim2.new(0, x, 0, 52),
            BackgroundColor3 = C.discord,
            BorderSizePixel = 0,
        }, header)
        corner(p, UDim.new(1, 0))
        new("UIStroke", { Color = C.purple, Thickness = 1, Transparency = 0.45 }, p)
        return new("TextLabel", {
            Size = UDim2.new(1, -12, 1, 0),
            Position = UDim2.new(0, 6, 0, 0),
            BackgroundTransparency = 1,
            Font = FONT_M,
            Text = text,
            TextSize = 11,
            TextColor3 = C.text,
        }, p)
    end
    local okTime, hhmm = pcall(function() return os.date("%H:%M") end)
    UIX.clock = pillBox(80, 64, okTime and hhmm or "--:--")
    pillBox(152, 176, "discord.gg/R4A3E3qes")

    -- busca
    local sbox = new("Frame", {
        Size = UDim2.new(0, 220, 0, 34),
        Position = UDim2.new(1, -320, 0, 25),
        BackgroundColor3 = C.item,
        BorderSizePixel = 0,
    }, header)
    corner(sbox, UDim.new(0, 10))
    border(sbox, C.stroke)
    local ring = new("Frame", {
        Size = UDim2.new(0, 11, 0, 11),
        Position = UDim2.new(0, 12, 0, 10),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, sbox)
    corner(ring, UDim.new(1, 0))
    new("UIStroke", { Color = C.muted, Thickness = 1.6 }, ring)
    local handle = new("Frame", {
        Size = UDim2.new(0, 6, 0, 2),
        Position = UDim2.new(0, 20, 0, 20),
        Rotation = 45,
        BackgroundColor3 = C.muted,
        BorderSizePixel = 0,
    }, sbox)
    corner(handle, UDim.new(1, 0))
    UIX.search = new("TextBox", {
        Size = UDim2.new(1, -40, 1, 0),
        Position = UDim2.new(0, 32, 0, 0),
        BackgroundTransparency = 1,
        Font = FONT,
        PlaceholderText = "Buscar em todas as abas...",
        PlaceholderColor3 = C.muted,
        Text = "",
        TextSize = 12,
        TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
    }, sbox)
    guardButton(UIX.search)
end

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
    Position = UDim2.new(1, -74, 0, 27),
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
    Position = UDim2.new(1, -38, 0, 27),
    BackgroundColor3 = C.item,
    BorderSizePixel = 0,
    Text = "",
    AutoButtonColor = false,
}, header)
corner(sqBtn, UDim.new(0, 8))
border(sqBtn, C.stroke)
local sqImg, sqFb = headerIcon(sqBtn, "maximize-2", "□")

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
    Size = UDim2.new(0, 56, 1, -116),
    Position = UDim2.new(0, 16, 0, 100),
    BackgroundColor3 = C.rail,
    BorderSizePixel = 0,
}, main)
corner(rail, UDim.new(0, 14))
border(rail, C.stroke)

------------------------------------------------------------------------
-- CONTEÚDO + PAINEL DO AVATAR
------------------------------------------------------------------------
local content = new("Frame", {
    Size = UDim2.new(1, -302, 1, -116),
    Position = UDim2.new(0, 86, 0, 100),
    BackgroundColor3 = C.body,
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, main)
corner(content, UDim.new(0, 14))
border(content, C.stroke)

local avatarPanel = new("Frame", {
    Size = UDim2.new(0, 200, 1, -116),
    Position = UDim2.new(1, -216, 0, 100),
    BackgroundColor3 = C.rail,
    BackgroundTransparency = 0.45,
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
-- WIDGETS  (linha: icone + titulo + descricao + controle)
------------------------------------------------------------------------
local searchRows = {}
local function registerRow(row, text)
    searchRows[#searchRows + 1] = { row = row, label = string.lower(text or "") }
end

-- lista rolavel com layout automatico (o "y" dos widgets vira LayoutOrder)
local function makeList(parent, top)
    local s = new("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, -top),
        Position = UDim2.new(0, 0, 0, top),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = C.purple,
        ScrollingDirection = Enum.ScrollingDirection.Y,
    }, parent)
    new("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, s)
    new("UIPadding", {
        PaddingRight = UDim.new(0, 6),
        PaddingBottom = UDim.new(0, 12),
    }, s)
    return s
end

local lucideSlots = {}   -- icones Lucide pedidos (carregados no fim)

local function addLucide(parent, name, size, color)
    local img = new("ImageLabel", {
        Size = UDim2.new(0, size, 0, size),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        ImageTransparency = 1,
        ImageColor3 = color,
    }, parent)
    local fb = new("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Font = FONT_B,
        Text = string.upper(string.sub(name, 1, 1)),
        TextSize = 13,
        TextColor3 = color,
    }, parent)
    lucideSlots[#lucideSlots + 1] = { img = img, fb = fb, name = name, size = size }
    return img, fb
end

local function rowBase(parent, order, h, label, desc, icon, rightPad, titleH)
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, h),
        Position = UDim2.new(0, 0, 0, order or 0),
        LayoutOrder = order or 0,
        BackgroundColor3 = C.item,
        BorderSizePixel = 0,
    }, parent)
    corner(row, UDim.new(0, 12))
    border(row, C.stroke)

    local hasIcon = icon ~= nil and icon ~= ""
    local hasDesc = desc ~= nil and desc ~= ""
    if hasIcon then
        local box = new("Frame", {
            Size = UDim2.new(0, 36, 0, 36),
            Position = UDim2.new(0, 12, 0, 10),
            BackgroundColor3 = Color3.fromRGB(40, 28, 64),
            BorderSizePixel = 0,
        }, row)
        corner(box, UDim.new(0, 10))
        addLucide(box, icon, 20, C.purple2)
    end

    local ty, th
    if hasDesc then
        ty, th = 10, 18
    elseif titleH then
        ty, th = 0, titleH
    elseif hasIcon then
        ty, th = 10, 36
    else
        ty, th = 0, h
    end
    new("TextLabel", {
        Size = UDim2.new(1, -(rightPad or 150), 0, th),
        Position = UDim2.new(0, hasIcon and 58 or 16, 0, ty),
        BackgroundTransparency = 1,
        Font = FONT_B,
        Text = label,
        TextSize = 12,
        TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, row)
    if hasDesc then
        new("TextLabel", {
            Size = UDim2.new(1, -(rightPad or 150), 0, 16),
            Position = UDim2.new(0, hasIcon and 58 or 16, 0, 29),
            BackgroundTransparency = 1,
            Font = FONT,
            Text = desc,
            TextSize = 10,
            TextColor3 = C.muted,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, row)
    end

    registerRow(row, label .. " " .. (desc or ""))
    return row
end

local function sectionLabel(parent, order, text)
    return new("TextLabel", {
        Size = UDim2.new(1, 0, 0, 18),
        LayoutOrder = order,
        BackgroundTransparency = 1,
        Font = FONT_B,
        Text = string.upper(text),
        TextSize = 10,
        TextColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, parent)
end

local function makeToggle(parent, y, label, default, onChange, rowH, desc, tag)
    local row = rowBase(parent, y, rowH or 56, label, desc, tag, 150)

    local track = new("Frame", {
        Size = UDim2.new(0, 42, 0, 22),
        Position = UDim2.new(1, -58, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundColor3 = Color3.fromRGB(40, 31, 58),
        BorderSizePixel = 0,
    }, row)
    corner(track, UDim.new(1, 0))

    local knob = new("Frame", {
        Size = UDim2.new(0, 16, 0, 16),
        Position = UDim2.new(0, 3, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundColor3 = C.muted,
        BorderSizePixel = 0,
    }, track)
    corner(knob, UDim.new(1, 0))

    local state = default and true or false
    local function apply()
        track.BackgroundColor3 = state and C.purple or Color3.fromRGB(40, 31, 58)
        knob.BackgroundColor3 = state and Color3.fromRGB(255, 255, 255) or C.muted
        knob.Position = state and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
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

local function makeSlider(parent, y, label, minVal, maxVal, default, onChange, step, desc, tag, unit)
    local row = rowBase(parent, y, 80, label, desc, tag, 150, 52)

    local valueLbl = new("TextLabel", {
        Size = UDim2.new(0, 110, 0, 18),
        Position = UDim2.new(1, -124, 0, 17),
        BackgroundTransparency = 1,
        Font = FONT_B,
        Text = "",
        TextSize = 12,
        TextColor3 = C.purple2,
        TextXAlignment = Enum.TextXAlignment.Right,
    }, row)

    -- area de toque maior que a barrinha (melhor no celular)
    local hitArea = new("TextButton", {
        Size = UDim2.new(1, -28, 0, 24),
        Position = UDim2.new(0, 14, 0, 50),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
    }, row)

    local bar = new("Frame", {
        Size = UDim2.new(1, 0, 0, 6),
        Position = UDim2.new(0, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundColor3 = Color3.fromRGB(40, 31, 58),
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
        local txt
        if math.abs(value - math.floor(value)) < 0.001 then
            txt = string.format("%d", value)
        else
            txt = string.format("%.2f", value)
        end
        valueLbl.Text = unit and (txt .. " " .. unit) or txt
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

-- PAGINAS (vazias por enquanto) --------------------------------------
local hubAlive = true

local pCombate = makePage("combate")
for _, key in ipairs({ "esp", "spins", "misc", "config" }) do
    makePage(key)
end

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
    "lobby", "interactables", "crowd", "leaderboard",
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
    -- bola do jogo: Workspace.CLIENT_BALL_<id> (Model com Cube.001)
    local okc, isClient = pcall(function()
        return part:FindFirstAncestorWhichIsA("Model") ~= nil
            and string.find(string.lower(part:FindFirstAncestorWhichIsA("Model").Name), "client_ball", 1, true) ~= nil
    end)
    if okc and isClient then score = score + 20 end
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

local SKIP_ROOTS = {}
local function refreshSkipRoots()
    SKIP_ROOTS = {}
    for _, n in ipairs({ "Volleyball Lobby", "Map", "Effects", "LightingZones", "Permissions", "Terrain" }) do
        local r = Workspace:FindFirstChild(n)
        if r then SKIP_ROOTS[#SKIP_ROOTS + 1] = r end
    end
end
local function inSkipRoot(d)
    for _, r in ipairs(SKIP_ROOTS) do
        if d:IsDescendantOf(r) then return true end
    end
    return false
end

local function findBall()
    refreshSkipRoots()
    local best, bestScore = nil, -999
    local fast, fastSpeed = nil, 6          -- fallback: parte solta mais rapida
    local parts = Workspace:GetDescendants()

    for _, d in ipairs(parts) do
        if d:IsA("BasePart") and not inSkipRoot(d) then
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

-- indicador visual: esfera transparente no tamanho da hitbox + miolo no tamanho real da bola
local function makeVisPart(name, shape)
    local p = Instance.new("Part")
    p.Name = name
    p.Shape = shape
    p.Anchored = true
    p.CanCollide = false
    p.CanTouch = false
    p.CanQuery = false
    p.CastShadow = false
    p.Material = Enum.Material.SmoothPlastic
    p.Parent = Workspace
    return p
end

local function updateVis(ball, base, v)
    pcall(function()
        local vis = hitbox.vis
        if not vis then
            vis = {
                bubble = makeVisPart("FusionHitboxVis", Enum.PartType.Ball),
                core = makeVisPart("FusionHitboxCore", Enum.PartType.Ball),
            }
            hitbox.vis = vis
        end
        local pos = ball.Position
        vis.bubble.Size = Vector3.new(v, v, v)
        vis.bubble.Color = hitbox.color
        vis.bubble.Transparency = math.clamp(1 - hitbox.opacity, 0, 1)
        vis.bubble.CFrame = CFrame.new(pos)
        local c = math.max(base.X, base.Y, base.Z)
        vis.core.Size = Vector3.new(c, c, c)
        vis.core.Color = Color3.fromRGB(255, 255, 255)
        vis.core.Transparency = 0.15
        vis.core.CFrame = CFrame.new(pos)
    end)
end

local function destroyVis()
    local vis = hitbox.vis
    hitbox.vis = nil
    if vis then
        pcall(function() vis.bubble:Destroy() end)
        pcall(function() vis.core:Destroy() end)
    end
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
        ball.Transparency = 1          -- a peça real fica invisivel; quem aparece e o indicador
    end)
    updateVis(ball, base, v)
end

local function restoreHitbox()
    destroyVis()
    for part, rec in pairs(hitbox.saved) do
        restoreOne(part, rec)
    end
    hitbox.saved = {}
end

------------------------------------------------------------------------
-- COMBATE: UI DA HITBOX DA BOLA
------------------------------------------------------------------------
local hbList = makeList(pCombate, 0)
local gearBtn, settingsPanel
local PANEL_BTN = Color3.fromRGB(40, 28, 64)

local hbRow = makeToggle(hbList, 0, "Hitbox da bola", false, function(on)
    hitbox.on = on
    if on then
        requestScan()
        applyHitbox()
    else
        restoreHitbox()
    end
    if gearBtn then
        gearBtn.Visible = on
        if not on then gearBtn.BackgroundColor3 = PANEL_BTN end
    end
    if settingsPanel and not on then settingsPanel.Visible = false end
end, 56, "", nil)

-- engrenagem (so aparece com a hitbox ligada)
gearBtn = new("TextButton", {
    Size = UDim2.new(0, 32, 0, 32),
    Position = UDim2.new(1, -106, 0.5, -16),
    BackgroundColor3 = PANEL_BTN,
    BorderSizePixel = 0,
    Text = "",
    AutoButtonColor = false,
    Visible = false,
}, hbRow)
corner(gearBtn, UDim.new(0, 9))
border(gearBtn, C.stroke)
addLucide(gearBtn, "settings", 18, C.purple2)

-- tamanho: slider (mesmo estilo da opacidade)
makeSlider(hbList, 10, "Tamanho", 4, 40, hitbox.size, function(v)
    hitbox.size = v
    if hitbox.on then applyHitbox() end
end, 1, "", nil, "studs")

-- painel da engrenagem: opacidade + cor
settingsPanel = new("Frame", {
    Size = UDim2.new(1, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    LayoutOrder = 20,
    BackgroundTransparency = 1,
    Visible = false,
}, hbList)
new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, settingsPanel)

makeSlider(settingsPanel, 1, "Opacidade", 0, 100, math.floor(hitbox.opacity * 100 + 0.5), function(v)
    hitbox.opacity = v / 100
    if hitbox.on then applyHitbox() end
end, 5, "", nil, "%")

local colorRow = rowBase(settingsPanel, 2, 56, "Cor", "", nil, 240)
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
        Size = UDim2.new(0, 26, 0, 26),
        Position = UDim2.new(1, -((#PALETTE - i + 1) * 34) - 6, 0.5, -13),
        BackgroundColor3 = col,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
    }, colorRow)
    corner(b, UDim.new(0, 8))
    local st = new("UIStroke", { Color = C.stroke, Thickness = 1 }, b)
    swatches[#swatches + 1] = { btn = b, color = col, stroke = st }
    onClick(b, function() setPalette(col) end)
end
setPalette(hitbox.color)

onClick(gearBtn, function()
    settingsPanel.Visible = not settingsPanel.Visible
    gearBtn.BackgroundColor3 = settingsPanel.Visible and C.purple or PANEL_BTN
end)

-- mantem o tamanho/cor aplicados (a bola pode trocar a cada ponto)
bind(RunService.RenderStepped, function()
    if hitbox.on then applyHitbox() end
end)

-- status da bola (ajuda a ver se achou e se o jogo desfez o tamanho)
local statusLbl = new("TextLabel", {
    Size = UDim2.new(1, 0, 0, 22),
    LayoutOrder = 100,
    BackgroundTransparency = 1,
    Font = FONT_M,
    Text = "",
    TextSize = 11,
    TextColor3 = C.muted,
    TextXAlignment = Enum.TextXAlignment.Left,
    Visible = false,
}, hbList)
task.spawn(function()
    while hubAlive do
        if hitbox.on then
            statusLbl.Visible = true
            local b = ballRef
            if b and b.Parent then
                local ok, txt = pcall(function()
                    return string.format("bola: %s  ·  %.0f studs", b.Name, b.Size.X)
                end)
                statusLbl.Text = ok and txt or "bola: ?"
                statusLbl.TextColor3 = C.green
            else
                statusLbl.Text = "bola não encontrada"
                statusLbl.TextColor3 = C.purple2
            end
        else
            statusLbl.Visible = false
        end
        task.wait(0.4)
    end
end)


------------------------------------------------------------------------
-- ABAS
------------------------------------------------------------------------
local TABS = {
    { key = "combate", icon = "swords",      glyph = "C" },
    { key = "esp",     icon = "eye",         glyph = "E" },
    { key = "spins",   icon = "rotate-cw",   glyph = "S" },
    { key = "misc",    icon = "layout-grid", glyph = "M" },
    { key = "config",  icon = "settings",    glyph = "B" },
}

local tabButtons = {}
local function selectTab(key)
    for _, p in pairs(pages) do
        p.Visible = false
    end
    if pages[key] then pages[key].Visible = true end
    for _, tb in ipairs(tabButtons) do
        local on = (tb.key == key)
        tb.btn.BackgroundColor3 = on and Color3.fromRGB(38, 26, 64) or C.rail
        if tb.stroke then tb.stroke.Transparency = on and 0.1 or 1 end
        local col = on and C.text or C.muted
        tb.slot.img.ImageColor3 = col
        tb.slot.txt.TextColor3 = col
        tb.bar.Visible = on
    end
end

local iconSlots = {}
local function makeIcon(parent, name, glyph, color)
    local img = new("ImageLabel", {
        Size = UDim2.new(0, 22, 0, 22),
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
        Size = UDim2.new(0, 42, 0, 42),
        Position = UDim2.new(0, 7, 0, 10 + (i - 1) * 50),
        BackgroundColor3 = C.rail,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
    }, rail)
    corner(btn, UDim.new(0, 12))
    local tabStroke = new("UIStroke", {
        Color = C.purple, Thickness = 1.5, Transparency = 1,
    }, btn)

    local bar = new("Frame", {
        Size = UDim2.new(0, 2, 0, 16),
        Position = UDim2.new(0, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundColor3 = C.purple2,
        BorderSizePixel = 0,
        Visible = false,
    }, btn)

    local slot = makeIcon(btn, t.icon, t.glyph, C.muted)
    tabButtons[#tabButtons + 1] = { btn = btn, slot = slot, bar = bar, key = t.key, stroke = tabStroke }

    onClick(btn, function() selectTab(t.key) end)
end
selectTab("combate")

-- busca: filtra as linhas e pula pra aba que tiver resultado
local function pageOf(obj)
    local p = obj.Parent
    while p do
        for k, v in pairs(pages) do
            if v == p then return k end
        end
        p = p.Parent
    end
    return nil
end

local function applySearch()
    local q = string.lower(UIX.search.Text or "")
    local firstKey, currentHit = nil, false
    for _, r in ipairs(searchRows) do
        if r.row and r.row.Parent then
            local hit = (q == "") or (string.find(r.label, q, 1, true) ~= nil)
            r.row.Visible = hit
            if hit and q ~= "" then
                local k = pageOf(r.row)
                if k then
                    if not firstKey then firstKey = k end
                    if pages[k].Visible then currentHit = true end
                end
            end
        end
    end
    if q ~= "" and firstKey and not currentHit then
        selectTab(firstKey)
    end
end
bind(UIX.search:GetPropertyChangedSignal("Text"), applySearch)

-- relogio do cabecalho
task.spawn(function()
    while hubAlive do
        local ok, t = pcall(function() return os.date("%H:%M") end)
        if ok and UIX.clock and UIX.clock.Parent then UIX.clock.Text = t end
        task.wait(15)
    end
end)

-- tenta carregar os ícones Lucide (mesmo estilo da referência)
task.spawn(function()
    local ok, Lucide = pcall(function()
        return loadstring(game:HttpGet("https://github.com/latte-soft/lucide-roblox/releases/download/0.1.3/lucide-roblox.luau"))()
    end)
    if ok and Lucide then
        for _, slot in ipairs(iconSlots) do
            local ok2, asset = pcall(Lucide.GetAsset, slot.name, 22)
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
        for _, s in ipairs(lucideSlots) do
            local ok2, asset = pcall(Lucide.GetAsset, s.name, s.size)
            if ok2 and asset then
                s.img.Image = asset.Url
                s.img.ImageRectOffset = asset.ImageRectOffset
                s.img.ImageRectSize = asset.ImageRectSize
                s.img.ImageTransparency = 0
                s.fb.Visible = false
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

-- mantem a janela/botao dentro da tela (evita "sumir" arrastada pra fora)
local function clampPos(frame, pos, margin)
    local sz = screen.AbsoluteSize
    local fs = frame.AbsoluteSize
    if sz.X <= 0 or sz.Y <= 0 then return pos end
    local ap = frame.AnchorPoint
    local x = sz.X * pos.X.Scale + pos.X.Offset - ap.X * fs.X
    local y = sz.Y * pos.Y.Scale + pos.Y.Offset - ap.Y * fs.Y
    local cx = math.clamp(x, math.min(0, margin - fs.X), math.max(0, sz.X - margin))
    local cy = math.clamp(y, 0, math.max(0, sz.Y - margin))
    return UDim2.new(pos.X.Scale, pos.X.Offset + (cx - x), pos.Y.Scale, pos.Y.Offset + (cy - y))
end

local dragging, dragInput, startInput, startPos = false, nil, nil, nil
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        if uiPressed or overButton(input.Position) then return end
        dragging = true
        dragInput = input
        startInput = input.Position
        startPos = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End and dragInput == input then
                dragging = false
            end
        end)
    end
end)
bind(UserInputService.InputEnded, function(input)
    if input == dragInput then dragging = false end
end)
bind(UserInputService.InputChanged, function(input)
    if not dragging or not dragInput then return end
    if dragInput.UserInputType == Enum.UserInputType.Touch then
        if input ~= dragInput then return end          -- so o dedo que comecou o arraste
    else
        if input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
        if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
            dragging = false
            return
        end
    end
    local d = input.Position - startInput
    main.Position = clampPos(main, UDim2.new(
        startPos.X.Scale, startPos.X.Offset + d.X,
        startPos.Y.Scale, startPos.Y.Offset + d.Y
    ), 90)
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
    uiPressed = false
    main.Visible = false
    float.Visible = true
end
onClick(xBtn, closeToFloat)

------------------------------------------------------------------------
-- BOTÃO FLUTUANTE: arrastar e reabrir
------------------------------------------------------------------------
local floatDrag, floatMoved, floatInput = false, false, nil
local floatStartPos, floatStartInput = nil, nil

float.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        floatDrag = true
        floatMoved = false
        floatInput = input
        floatStartInput = input.Position
        floatStartPos = float.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End and floatInput == input then
                floatDrag = false
            end
        end)
    end
end)
bind(UserInputService.InputEnded, function(input)
    if input == floatInput then floatDrag = false end
end)

bind(UserInputService.InputChanged, function(input)
    if not floatDrag or not floatInput then return end
    if floatInput.UserInputType == Enum.UserInputType.Touch then
        if input ~= floatInput then return end
    else
        if input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
        if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
            floatDrag = false
            return
        end
    end
    local d = input.Position - floatStartInput
    if d.Magnitude > 6 then floatMoved = true end
    float.Position = clampPos(float, UDim2.new(
        floatStartPos.X.Scale, floatStartPos.X.Offset + d.X,
        floatStartPos.Y.Scale, floatStartPos.Y.Offset + d.Y
    ), 30)
end)

local function reopen()
    if floatMoved then return end
    uiPressed = false
    main.Visible = not main.Visible
    if main.Visible then
        pcall(function() main.Position = clampPos(main, main.Position, 90) end)
    end
end
onClick(float, reopen)

------------------------------------------------------------------------
-- ESP: HEADLINE + BALL PREDICTOR  (tudo em do...end: limite de locals)
------------------------------------------------------------------------
do
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local CollectionService = game:GetService("CollectionService")

    -- CONFIG (valores do jogo, lidos de Configuration.Game.Physics no dump de 15/12;
    -- se o require funcionar, usa os valores ao vivo)
    local PHYS = { gravity = 17, radius = 1.2835, bounce = 0.9, friction = 0.7 }
    pcall(function()
        local p = require(ReplicatedStorage.Configuration.Game).Physics
        PHYS.gravity = tonumber(p.Gravity) or PHYS.gravity
        PHYS.radius = tonumber(p.Radius) or PHYS.radius
        PHYS.bounce = tonumber(p.Bounciness) or PHYS.bounce
        PHYS.friction = tonumber(p.Friction) or PHYS.friction
    end)
    local SIM = { step = 0.08, maxT = 3.6, hz = 12, maxBounces = 3, minSpeed = 3 }

    local esp = { head = false, pred = false, thick = 10, range = 15 }
    local headParts = {}   -- holders (Part) de cada jogador
    local headFx = {}      -- Beam 3D + ponto no impacto: some atras de paredes
    local pad, padFx = nil, nil
    local pred = { pts = {}, land = nil, lastSim = 0, lastPos = nil, lastT = 0, vel = Vector3.new(0, 0, 0), lastBall = nil, state = "" }

    local function excludeList()
        local f = {}
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr.Character then f[#f + 1] = plr.Character end
        end
        local fx = Workspace:FindFirstChild("Effects")
        if fx then f[#f + 1] = fx end
        local b = ballRef
        if b and b.Parent then
            f[#f + 1] = (b.Parent ~= Workspace) and b.Parent or b
        end
        return f
    end

    ------------------------------------------------------------------
    -- HEADLINE: linha da cabeca ate onde ela aponta (para na 1a parede)
    ------------------------------------------------------------------
    local headParams = RaycastParams.new()
    headParams.FilterType = Enum.RaycastFilterType.Exclude
    headParams.IgnoreWater = true

    local function hideHead()
        for _, fx in pairs(headFx) do
            pcall(function()
                fx.beam.Enabled = false
                fx.dot.Transparency = 1
            end)
        end
    end

    local function makeHeadFx(plr)
        local holder = new("Part", {
            Name = "FusionHeadline",
            Anchored = true,
            CanCollide = false,
            CanQuery = false,
            CanTouch = false,
            CastShadow = false,
            Transparency = 1,
            Size = Vector3.new(0.2, 0.2, 0.2),
            Parent = Workspace,
        })
        local a0 = new("Attachment", {}, holder)
        local a1 = new("Attachment", {}, holder)
        local beam = new("Beam", {
            Attachment0 = a0,
            Attachment1 = a1,
            FaceCamera = true,
            Segments = 1,
            LightEmission = 1,
            LightInfluence = 0,
            Brightness = 2,
            ZOffset = 0,
            Enabled = false,
            Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), C.purple2),
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.05),
                NumberSequenceKeypoint.new(0.6, 0.25),
                NumberSequenceKeypoint.new(1, 0.7),
            }),
        }, holder)
        local dot = new("Part", {
            Name = "FusionHeadlineDot",
            Shape = Enum.PartType.Ball,
            Anchored = true,
            CanCollide = false,
            CanQuery = false,
            CanTouch = false,
            CastShadow = false,
            Material = Enum.Material.Neon,
            Color = C.purple2,
            Transparency = 1,
            Size = Vector3.new(0.5, 0.5, 0.5),
            Parent = holder,
        })
        headParts[plr] = holder
        headFx[plr] = { a0 = a0, a1 = a1, beam = beam, dot = dot }
        return headFx[plr]
    end

    local function updateHead()
        pcall(function() headParams.FilterDescendantsInstances = excludeList() end)
        local w = esp.thick * 0.04            -- largura em studs
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LP then
                local ch = plr.Character
                local head = ch and ch:FindFirstChild("Head")
                local fx = headFx[plr]
                local shown = false
                if head and head:IsA("BasePart") then
                    local d = head.CFrame.LookVector
                    local o = head.Position + d * 0.8
                    local hit = Workspace:Raycast(o, d * esp.range, headParams)
                    local e = hit and hit.Position or (o + d * esp.range)
                    if (e - o).Magnitude > 0.3 then
                        if not (fx and fx.beam.Parent) then fx = makeHeadFx(plr) end
                        fx.a0.WorldPosition = o
                        fx.a1.WorldPosition = e
                        fx.beam.Width0 = w
                        fx.beam.Width1 = w * 0.55
                        fx.beam.Enabled = true
                        if hit then
                            fx.dot.Size = Vector3.new(w * 2, w * 2, w * 2)
                            fx.dot.Position = e
                            fx.dot.Transparency = 0.15
                        else
                            fx.dot.Transparency = 1
                        end
                        shown = true
                    end
                end
                if fx and not shown then
                    fx.beam.Enabled = false
                    fx.dot.Transparency = 1
                end
            end
        end
    end

    ------------------------------------------------------------------
    -- BALL PREDICTOR: mesma fisica do jogo (gravidade, quique, atrito)
    ------------------------------------------------------------------
    local function simulate(pos, vel)
        local f = excludeList()
        for _, inst in ipairs(CollectionService:GetTagged("BallNoCollide")) do
            f[#f + 1] = inst
        end
        local sp = RaycastParams.new()
        sp.FilterType = Enum.RaycastFilterType.Exclude
        sp.IgnoreWater = true
        pcall(function() sp.FilterDescendantsInstances = f end)

        local pts, land, bounces, t = { pos }, nil, 0, 0
        while t < SIM.maxT and bounces <= SIM.maxBounces do
            vel = vel - Vector3.new(0, PHYS.gravity * SIM.step, 0)
            local stepv = vel * SIM.step
            local okc, hit = pcall(function()
                return Workspace:Spherecast(pos, PHYS.radius, stepv, sp)
            end)
            if not okc then hit = Workspace:Raycast(pos, stepv, sp) end
            if hit then
                local center = pos + stepv.Unit * hit.Distance
                local n = hit.Normal
                pts[#pts + 1] = center
                if n.Y > 0.7 then
                    land = hit.Position
                    break
                end
                bounces = bounces + 1
                vel = (vel - n * (2 * vel:Dot(n))) * (PHYS.bounce * PHYS.friction)
                pos = center + n * 0.05
            else
                pos = pos + stepv
                pts[#pts + 1] = pos
            end
            t = t + SIM.step
        end
        return pts, land
    end
    UIX.espSim = simulate   -- usado nos testes

    local function hidePred()
        if pad then
            pcall(function() pad:Destroy() end)
            pad = nil
        end
    end

    local function buildPad()
        -- disco 3D no chao (Part cilindro, nao depende de SurfaceGui) + texto "prediction"
        pad = new("Part", {
            Name = "FusionPredictPad",
            Shape = Enum.PartType.Cylinder,
            Anchored = true,
            CanCollide = false,
            CanQuery = false,
            CanTouch = false,
            CastShadow = false,
            Material = Enum.Material.Neon,
            Color = hitbox.color,
            Transparency = 0.45,
            Size = Vector3.new(0.12, 6, 6),   -- eixo X = espessura; Y/Z = diametro
            Parent = Workspace,
        })
        local bb = new("BillboardGui", {
            Size = UDim2.new(0, 120, 0, 24),
            StudsOffset = Vector3.new(0, 1.8, 0),
            AlwaysOnTop = true,
            LightInfluence = 0,
            MaxDistance = 400,
            Adornee = pad,
        }, pad)
        new("TextLabel", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Text = "prediction",
            TextColor3 = Color3.new(1, 1, 1),
            TextSize = 15,
            Font = Enum.Font.GothamBold,
            TextStrokeColor3 = Color3.new(0, 0, 0),
            TextStrokeTransparency = 0.35,
        }, bb)
        padFx = { disc = pad }
    end

    local function updatePred()
        local ball = getBall()
        if not ball or not ball.Parent then
            pred.state = "sem bola"
            hidePred()
            return
        end
        if inCharacter(ball) then
            pred.state = "bola na mao"
            hidePred()
            return
        end
        local now = os.clock()
        local pos = ball.Position
        if pred.lastBall ~= ball or not pred.lastPos or now - pred.lastT > 0.25 then
            pred.vel = ball.AssemblyLinearVelocity
            pred.lastBall = ball
        else
            local dt = now - pred.lastT
            if dt > 0 then
                pred.vel = pred.vel:Lerp((pos - pred.lastPos) / dt, 0.35)
            end
        end
        pred.lastPos, pred.lastT = pos, now

        if pred.vel.Magnitude < SIM.minSpeed then
            pred.state = string.format("bola parada (v=%.1f)", pred.vel.Magnitude)
            hidePred()
            return
        end

        if now - pred.lastSim > 1 / SIM.hz then
            pred.lastSim = now
            pred.pts, pred.land = simulate(pos, pred.vel)
        end

        if pred.land then
            if not (pad and pad.Parent and padFx) then
                hidePred()
                local okb, errb = pcall(buildPad)
                if not okb then
                    hidePred()
                    pred.state = "erro no circulo: " .. tostring(errb)
                    return
                end
            end
            pad.Color = hitbox.color
            pad.CFrame = CFrame.new(pred.land + Vector3.new(0, 0.1, 0)) * CFrame.Angles(0, 0, math.pi / 2)
            pred.state = string.format("ok  v=%.0f", pred.vel.Magnitude)
        else
            pred.state = "sem ponto de queda"
            hidePred()
        end
    end

    ------------------------------------------------------------------
    -- loop + UI + limpeza
    ------------------------------------------------------------------
    local headWasOn = false
    bind(RunService.RenderStepped, function()
        if not hubAlive then return end
        if esp.head then
            headWasOn = true
            local ok = pcall(updateHead)
            if not ok then hideHead() end
        elseif headWasOn then
            headWasOn = false
            hideHead()
        end
        if esp.pred then
            local ok, err = pcall(updatePred)
            if not ok then
                pred.state = "erro: " .. tostring(err)
                hidePred()
            end
        end
    end)

    bind(Players.PlayerRemoving, function(plr)
        local p = headParts[plr]
        if p then
            pcall(function() p:Destroy() end)
            headParts[plr] = nil
            headFx[plr] = nil
        end
    end)

    local espList = makeList(pages.esp, 0)
    makeToggle(espList, 0, "Headline", false, function(on)
        esp.head = on
        if not on then hideHead() end
    end)
    makeToggle(espList, 1, "Ball predictor", false, function(on)
        esp.pred = on
        if not on then hidePred() end
    end)
    local predLbl = new("TextLabel", {
        Size = UDim2.new(1, 0, 0, 34),
        LayoutOrder = 2,
        BackgroundTransparency = 1,
        Font = FONT_M,
        Text = "",
        TextSize = 11,
        TextWrapped = true,
        TextColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        Visible = false,
    }, espList)
    task.spawn(function()
        while hubAlive do
            predLbl.Visible = esp.pred
            if esp.pred then
                predLbl.Text = "predictor: " .. tostring(pred.state)
                predLbl.TextColor3 = (string.sub(pred.state, 1, 2) == "ok") and C.green or C.purple2
            end
            task.wait(0.4)
        end
    end)

    UIX.espCleanup = function()
        for _, p in pairs(headParts) do pcall(function() p:Destroy() end) end
        headParts = {}
        headFx = {}
        if pad then
            pcall(function() pad:Destroy() end)
            pad = nil
        end
    end
end

------------------------------------------------------------------------
-- MISC: MODO LEVE (forte): apaga texturas, deixa o chao liso, limpa o ceu
------------------------------------------------------------------------
do
    local Lighting = game:GetService("Lighting")
    local lite = { on = false, undo = {}, rec = {}, madeSky = nil, conn = nil, conn2 = nil, token = 0 }
    local FACES = { "SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp" }

    -- muda a propriedade e guarda como desfazer
    local function setp(inst, prop, val)
        local ok, old = pcall(function() return inst[prop] end)
        if not ok then return end
        if pcall(function() inst[prop] = val end) then
            lite.undo[#lite.undo + 1] = function()
                pcall(function() inst[prop] = old end)
            end
        end
    end

    local function liteInst(o)
        if o:IsA("Sky") then
            for _, f in ipairs(FACES) do setp(o, f, "") end
            setp(o, "StarCount", 0)
            setp(o, "CelestialBodiesShown", false)
        elseif o:IsA("Atmosphere") then
            setp(o, "Density", 0)
            setp(o, "Haze", 0)
            setp(o, "Glare", 0)
        elseif o:IsA("PostEffect") or o:IsA("Clouds") then
            setp(o, "Enabled", false)
        end
    end

    -- guarda o valor original no 1o toque
    local function save(o, prop)
        local r = lite.rec[o]
        if not r then
            r = {}
            lite.rec[o] = r
        end
        if r[prop] == nil then
            local ok, v = pcall(function() return o[prop] end)
            if ok then r[prop] = v end
        end
    end

    local function isMine(o)
        if string.sub(o.Name, 1, 6) == "Fusion" then return true end
        local p = o.Parent
        return p ~= nil and string.sub(p.Name, 1, 6) == "Fusion"
    end

    -- apaga a textura/efeito de um objeto do mapa (jogadores e bola ficam intactos)
    local function wipe(o)
        if isMine(o) or o:IsA("Terrain") then return end
        if o:IsA("BasePart") then
            local m = o:FindFirstAncestorOfClass("Model")
            if m and (m:FindFirstChildOfClass("Humanoid")
                or string.find(string.lower(m.Name), "ball", 1, true)) then return end
            if string.find(string.lower(o.Name), "ball", 1, true) then return end
            save(o, "Material"); save(o, "Reflectance"); save(o, "CastShadow")
            o.Material = Enum.Material.SmoothPlastic
            o.Reflectance = 0
            o.CastShadow = false
            if o:IsA("MeshPart") then
                save(o, "TextureID")
                o.TextureID = ""
            end
        elseif o:IsA("Decal") or o:IsA("Texture") then
            save(o, "Transparency")
            o.Transparency = 1
        elseif o:IsA("SurfaceAppearance") then
            save(o, "Parent")
            o.Parent = nil
        elseif o:IsA("ParticleEmitter") or o:IsA("Trail") or o:IsA("Beam") or o:IsA("Smoke")
            or o:IsA("Fire") or o:IsA("Sparkles") or o:IsA("Light") then
            save(o, "Enabled")
            o.Enabled = false
        end
    end

    local function sweep()
        lite.token = lite.token + 1
        local tk = lite.token
        task.spawn(function()
            local n = 0
            for _, o in ipairs(Workspace:GetDescendants()) do
                if not (lite.on and lite.token == tk) then return end
                pcall(wipe, o)
                n = n + 1
                if n % 300 == 0 then task.wait() end
            end
        end)
    end

    local function liteOn()
        lite.undo = {}
        lite.rec = {}
        -- iluminacao e ceu
        setp(Lighting, "GlobalShadows", false)
        setp(Lighting, "EnvironmentDiffuseScale", 0)
        setp(Lighting, "EnvironmentSpecularScale", 0)
        for _, o in ipairs(Lighting:GetChildren()) do liteInst(o) end
        if not Lighting:FindFirstChildOfClass("Sky") then
            local ok, sk = pcall(function()
                local x = Instance.new("Sky")
                for _, f in ipairs(FACES) do x[f] = "" end
                x.StarCount = 0
                x.CelestialBodiesShown = false
                x.Parent = Lighting
                return x
            end)
            if ok then lite.madeSky = sk end
        end
        -- terreno: sem decoracao nem agua
        local terrain = Workspace:FindFirstChildOfClass("Terrain")
        if terrain then
            setp(terrain, "Decoration", false)
            setp(terrain, "WaterWaveSize", 0)
            setp(terrain, "WaterWaveSpeed", 0)
            setp(terrain, "WaterReflectance", 0)
            for _, o in ipairs(terrain:GetChildren()) do liteInst(o) end
        end
        -- qualidade grafica no minimo (+ motor de luz mais leve, se o executor deixar)
        pcall(function()
            local r = settings().Rendering
            local old = r.QualityLevel
            r.QualityLevel = Enum.QualityLevel.Level01
            lite.undo[#lite.undo + 1] = function()
                pcall(function() r.QualityLevel = old end)
            end
        end)
        pcall(function()
            local r = settings().Rendering
            local old = r.MeshPartDetailLevel
            r.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level04
            lite.undo[#lite.undo + 1] = function()
                pcall(function() r.MeshPartDetailLevel = old end)
            end
        end)
        pcall(function()
            if sethiddenproperty and gethiddenproperty then
                local old = gethiddenproperty(Lighting, "Technology")
                sethiddenproperty(Lighting, "Technology", Enum.Technology.Compatibility)
                lite.undo[#lite.undo + 1] = function()
                    pcall(function() sethiddenproperty(Lighting, "Technology", old) end)
                end
            end
        end)
        lite.conn = Lighting.DescendantAdded:Connect(function(o)
            task.defer(function()
                if lite.on then pcall(liteInst, o) end
            end)
        end)
        -- mapa: tudo que aparecer novo tambem e limpo
        sweep()
        lite.conn2 = Workspace.DescendantAdded:Connect(function(o)
            if lite.on then pcall(wipe, o) end
        end)
    end

    local function liteOff()
        lite.token = lite.token + 1
        if lite.conn then lite.conn:Disconnect() lite.conn = nil end
        if lite.conn2 then lite.conn2:Disconnect() lite.conn2 = nil end
        for i = #lite.undo, 1, -1 do pcall(lite.undo[i]) end
        lite.undo = {}
        for o, r in pairs(lite.rec) do
            pcall(function()
                for k, v in pairs(r) do o[k] = v end
            end)
        end
        lite.rec = {}
        if lite.madeSky then
            pcall(function() lite.madeSky:Destroy() end)
            lite.madeSky = nil
        end
    end

    local miscList = makeList(pages.misc, 0)
    makeToggle(miscList, 0, "Modo leve", false, function(on)
        if on == lite.on then return end
        lite.on = on
        if on then liteOn() else liteOff() end
    end)

    UIX.miscCleanup = function()
        if lite.on then
            lite.on = false
            liteOff()
        end
    end
end

------------------------------------------------------------------------
-- UNLOAD
------------------------------------------------------------------------
local function Unload()
    hubAlive = false
    restoreHitbox()
    if UIX.espCleanup then pcall(UIX.espCleanup) end
    if UIX.miscCleanup then pcall(UIX.miscCleanup) end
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
    float.Visible = true
end }

-- carrega o logo: escreve o PNG, vira asset; sem suporte, fica a letra "F"
task.spawn(function()
    local ok = pcall(function()
        assert(writefile and getcustomasset, "sem writefile/getcustomasset")
        local name = "fusion_logo.png"
        writefile(name, b64decode(LOGO_B64))
        local asset = getcustomasset(name)
        assert(asset and asset ~= "", "asset vazio")
        for _, s in ipairs(logoSlots) do
            s.img.Image = asset
            s.img.ImageTransparency = 0
            s.fb.Visible = false
        end
    end)
    if not ok then
        print("[FUSION] logo em imagem indisponivel neste executor, usando letra F")
    end
end)

print("[FUSION HUB] interface carregada")
