-- Fusion Hub · modulo interface
return function(F)
local C, FONT, FONT_B, FONT_M, LP, Players, RunService, UIX, Workspace, bind, border, corner, guiParent, new = F.C, F.FONT, F.FONT_B, F.FONT_M, F.LP, F.Players, F.RunService, F.UIX, F.Workspace, F.bind, F.border, F.corner, F.guiParent, F.new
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
UIX.screen = screen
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
corner(main, UDim.new(0, 16))
border(main, C.stroke)
new("UIGradient", {
    Rotation = 120,
    Color = ColorSequence.new(Color3.fromRGB(35, 22, 57), C.bg),
}, main)

local uiScale = new("UIScale", { Scale = 1 }, main)
local userScale = 1

local function fitScale()
    local cam = Workspace.CurrentCamera
    if not cam then return end
    local w = main.Size.X.Offset
    local h = main.Size.Y.Offset
    local vp = cam.ViewportSize
    local s = math.min((vp.X - 24) / w, (vp.Y - 24) / h, 1)
    uiScale.Scale = math.max(0.1, s) * userScale
end
UIX.camConn = nil
local function hookCamera()
    fitScale()
    if UIX.camConn then
        pcall(function() UIX.camConn:Disconnect() end)
        UIX.camConn = nil
    end
    local cam = Workspace.CurrentCamera
    if cam then
        UIX.camConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(fitScale)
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
UIX.pressed = false
local function guardButton(btn)
    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            UIX.pressed = true
            task.delay(0.4, function() UIX.pressed = false end)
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

    -- relogio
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

    -- busca
    local sbox = new("Frame", {
        Size = UDim2.new(0, 220, 0, 34),
        Position = UDim2.new(1, -320, 0, 25),
        BackgroundColor3 = C.item,
        BorderSizePixel = 0,
    }, header)
    corner(sbox, UDim.new(0, 10))
    border(sbox, C.stroke)
    local searchBorder = sbox:FindFirstChildOfClass("UIStroke")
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
    UIX.search.Focused:Connect(function()
        if searchBorder then searchBorder.Color = C.purple2 end
    end)
    UIX.search.FocusLost:Connect(function()
        if searchBorder then searchBorder.Color = C.stroke end
    end)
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
    BackgroundTransparency = 0.2,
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

local avatarRequested = false
local function requestAvatar()
    if not avatarRequested and main.Visible then
        avatarRequested = true
        tryBuild(20)
    end
end
bind(main:GetPropertyChangedSignal("Visible"), requestAvatar)
requestAvatar()

bind(LP.CharacterAdded, function()
    clearAvatar()
    avatarRequested = false
    if main.Visible then
        task.wait(0.5)
        requestAvatar()
    end
end)

bind(RunService.RenderStepped, function(dt)
    if not main.Visible or not spinning or #avatarParts == 0 then return end
    spin = spin + dt * spinSpeed
    local rot = CFrame.Angles(0, spin, 0)
    for _, entry in ipairs(avatarParts) do
        if entry.part and entry.part.Parent then
            entry.part.CFrame = rot * entry.cf
        end
    end
end)

------------------------------------------------------------------------
F.ICON_SIZE, F.LOGO_B64, F.MAX_SIZE, F.NORMAL_SIZE, F.b64decode, F.clearAvatar, F.content, F.fitScale, F.float, F.guardButton, F.hdrIcons, F.header, F.logoSlots, F.main, F.rail, F.screen, F.sqBtn, F.xBtn = ICON_SIZE, LOGO_B64, MAX_SIZE, NORMAL_SIZE, b64decode, clearAvatar, content, fitScale, float, guardButton, hdrIcons, header, logoSlots, main, rail, screen, sqBtn, xBtn
end

