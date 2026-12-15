--[[
    FUSION HUB · Volleyball Legends
    Interface preta/roxa com avatar 3D girando e busca. Abas vazias por enquanto.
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
    Visible = true,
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
corner(float, UDim.new(0, 12))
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
    new("TextLabel", {
        Size = UDim2.new(0, 28, 1, 0),
        Position = UDim2.new(0, 4, 0, 0),
        BackgroundTransparency = 1,
        Font = FONT_B,
        Text = "?",
        TextSize = 13,
        TextColor3 = C.muted,
    }, sbox)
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

local function rowBase(parent, order, h, label, desc, tag, rightPad)
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, h),
        Position = UDim2.new(0, 0, 0, order or 0),
        LayoutOrder = order or 0,
        BackgroundColor3 = C.item,
        BorderSizePixel = 0,
    }, parent)
    corner(row, UDim.new(0, 12))
    border(row, C.stroke)

    local box = new("Frame", {
        Size = UDim2.new(0, 36, 0, 36),
        Position = UDim2.new(0, 12, 0, 10),
        BackgroundColor3 = Color3.fromRGB(40, 28, 64),
        BorderSizePixel = 0,
    }, row)
    corner(box, UDim.new(0, 10))
    new("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Font = FONT_B,
        Text = tag or "",
        TextSize = 10,
        TextColor3 = C.purple2,
    }, box)

    new("TextLabel", {
        Size = UDim2.new(1, -(rightPad or 150), 0, 18),
        Position = UDim2.new(0, 58, 0, 10),
        BackgroundTransparency = 1,
        Font = FONT_B,
        Text = label,
        TextSize = 12,
        TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, row)
    new("TextLabel", {
        Size = UDim2.new(1, -(rightPad or 150), 0, 16),
        Position = UDim2.new(0, 58, 0, 29),
        BackgroundTransparency = 1,
        Font = FONT,
        Text = desc or "",
        TextSize = 10,
        TextColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, row)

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
    local row = rowBase(parent, y, 80, label, desc, tag, 150)

    local valueLbl = new("TextLabel", {
        Size = UDim2.new(0, 110, 0, 18),
        Position = UDim2.new(1, -124, 0, 10),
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

-- ABAS VAZIAS -------------------------------------------------------
local hubAlive = true

local function emptyPage(key, title, sub)
    local p = makePage(key)
    pageHeader(p, title, sub)
    local box = new("Frame", {
        Size = UDim2.new(1, 0, 0, 110),
        Position = UDim2.new(0, 0, 0, 56),
        BackgroundColor3 = C.item,
        BorderSizePixel = 0,
    }, p)
    corner(box, UDim.new(0, 12))
    border(box, C.stroke)
    new("TextLabel", {
        Size = UDim2.new(1, 0, 0, 22),
        Position = UDim2.new(0, 0, 0, 34),
        BackgroundTransparency = 1,
        Font = FONT_B,
        Text = "Em breve",
        TextSize = 15,
        TextColor3 = C.text,
    }, box)
    new("TextLabel", {
        Size = UDim2.new(1, 0, 0, 16),
        Position = UDim2.new(0, 0, 0, 58),
        BackgroundTransparency = 1,
        Font = FONT,
        Text = "Nada aqui por enquanto.",
        TextSize = 11,
        TextColor3 = C.muted,
    }, box)
    return p
end

emptyPage("combate", "Combate", "em breve")
emptyPage("config", "Configurações", "em breve")
emptyPage("jogo", "Jogo", "em breve")
emptyPage("loja", "Loja", "em breve")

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
selectTab("inicio")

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
    main.Visible = not main.Visible
end
onClick(float, reopen)

------------------------------------------------------------------------
-- UNLOAD
------------------------------------------------------------------------
local function Unload()
    hubAlive = false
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
