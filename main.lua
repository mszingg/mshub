--[[
    ╔══════════════════════════════════════════════╗
    ║   BLACK HUB · Volleyball Legends             ║
    ║   Somente interface (sem funções)            ║
    ╚══════════════════════════════════════════════╝
    Baseado no layout da screenshot.
    Sem ESP, sem silent spike — apenas a UI.
]]

local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Workspace        = game:GetService("Workspace")

local LP   = Players.LocalPlayer
local GENV = (getgenv and getgenv()) or _G

if GENV.BlackHub and GENV.BlackHub.Unload then
    pcall(GENV.BlackHub.Unload)
end

------------------------------------------------------------------------
-- CORES / FONTES
------------------------------------------------------------------------
local C = {
    bg      = Color3.fromRGB(10, 10, 10),
    body    = Color3.fromRGB(7, 7, 7),
    rail    = Color3.fromRGB(13, 13, 13),
    item    = Color3.fromRGB(25, 25, 25),
    stroke  = Color3.fromRGB(31, 31, 31),
    discord = Color3.fromRGB(18, 18, 18),
    text    = Color3.fromRGB(242, 242, 242),
    muted   = Color3.fromRGB(138, 138, 138),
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

local function border(o, col, th)
    new("UIStroke", { Color = col or C.stroke, Thickness = th or 1 }, o)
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
local screen = new("ScreenGui", {
    Name = "BlackHub",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 9999,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, guiParent())

-- Botão flutuante (reabrir)
local float = new("TextButton", {
    Size = UDim2.new(0, 52, 0, 52),
    Position = UDim2.new(1, -68, 1, -88),
    BackgroundColor3 = C.bg,
    BorderSizePixel = 0,
    Text = "",
    AutoButtonColor = false,
    Visible = false,
    ClipsDescendants = true,
}, screen)
corner(float, UDim.new(1, 0))
border(float, C.stroke)
new("TextLabel", {
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundTransparency = 1,
    Font = FONT_B,
    Text = "BH",
    TextSize = 17,
    TextColor3 = C.text,
}, float)

-- Janela principal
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

-- escala pra caber no celular
local uiScale = new("UIScale", { Scale = 1 }, main)
local function fitScale()
    local cam = Workspace.CurrentCamera
    if not cam then return end
    local w = main.Size.X.Offset
    local h = main.Size.Y.Offset
    local vp = cam.ViewportSize
    local s = math.min(vp.X / (w + 60), vp.Y / (h + 60), 1)
    uiScale.Scale = math.clamp(s, 0.4, 1)
end
fitScale()
do
    local cam = Workspace.CurrentCamera
    if cam then
        bind(cam:GetPropertyChangedSignal("ViewportSize"), fitScale)
    end
end

------------------------------------------------------------------------
-- HEADER
------------------------------------------------------------------------
local header = new("Frame", {
    Size = UDim2.new(1, 0, 0, 68),
    BackgroundTransparency = 1,
}, main)

-- logo circular
local logo = new("Frame", {
    Size = UDim2.new(0, 44, 0, 44),
    Position = UDim2.new(0, 18, 0, 12),
    BackgroundColor3 = Color3.fromRGB(16, 16, 16),
    BorderSizePixel = 0,
}, header)
corner(logo, UDim.new(1, 0))
border(logo, C.stroke)
new("TextLabel", {
    Size = UDim2.new(1, 0, 0, 14),
    Position = UDim2.new(0, 0, 0, 9),
    BackgroundTransparency = 1,
    Font = FONT_B,
    Text = "BLACK",
    TextSize = 7,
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

-- título
new("TextLabel", {
    Position = UDim2.new(0, 74, 0, 11),
    Size = UDim2.new(0, 160, 0, 18),
    BackgroundTransparency = 1,
    Font = FONT_B,
    Text = "BLACK",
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

-- discord pill
local pill = new("Frame", {
    Size = UDim2.new(0, 240, 0, 30),
    Position = UDim2.new(0.5, 0, 0, 19),
    AnchorPoint = Vector2.new(0.5, 0),
    BackgroundColor3 = C.discord,
    BorderSizePixel = 0,
}, header)
corner(pill, UDim.new(1, 0))
border(pill, C.stroke)
new("TextLabel", {
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundTransparency = 1,
    Font = FONT_M,
    Text = "discord.gg/R4A3E3qes",
    TextSize = 12,
    TextColor3 = C.muted,
}, pill)

-- controles da janela
local minBtn = new("TextButton", {
    Size = UDim2.new(0, 26, 0, 26),
    Position = UDim2.new(1, -66, 0, 16),
    BackgroundTransparency = 1,
    Text = "–",
    Font = FONT_B,
    TextSize = 18,
    TextColor3 = C.muted,
    AutoButtonColor = false,
}, header)
local maxBtn = new("TextButton", {
    Size = UDim2.new(0, 26, 0, 26),
    Position = UDim2.new(1, -36, 0, 16),
    BackgroundTransparency = 1,
    Text = "□",
    Font = FONT,
    TextSize = 14,
    TextColor3 = C.muted,
    AutoButtonColor = false,
}, header)

------------------------------------------------------------------------
-- CORPO
------------------------------------------------------------------------
-- rail de ícones
local rail = new("Frame", {
    Size = UDim2.new(0, 56, 1, -100),
    Position = UDim2.new(0, 16, 0, 84),
    BackgroundColor3 = C.rail,
    BorderSizePixel = 0,
}, main)
corner(rail, UDim.new(0, 14))
border(rail, C.stroke)

-- conteúdo central
local content = new("Frame", {
    Size = UDim2.new(1, -316, 1, -100),
    Position = UDim2.new(0, 86, 0, 84),
    BackgroundColor3 = C.body,
    BorderSizePixel = 0,
}, main)
corner(content, UDim.new(0, 14))
border(content, C.stroke)

-- painel do avatar
local avatarPanel = new("Frame", {
    Size = UDim2.new(0, 200, 1, -100),
    Position = UDim2.new(1, -216, 0, 84),
    BackgroundColor3 = C.body,
    BorderSizePixel = 0,
}, main)
corner(avatarPanel, UDim.new(0, 14))
border(avatarPanel, C.stroke)

local avatarImg = new("ImageLabel", {
    Size = UDim2.new(0.92, 0, 0.94, 0),
    Position = UDim2.new(0.5, 0, 1, -10),
    AnchorPoint = Vector2.new(0.5, 1),
    BackgroundTransparency = 1,
    Image = "",
    ScaleType = Enum.ScaleType.Fit,
    Visible = false,
}, avatarPanel)
local avatarHint = new("TextLabel", {
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundTransparency = 1,
    Font = FONT_M,
    Text = "avatar",
    TextSize = 12,
    TextColor3 = C.muted,
}, avatarPanel)

task.spawn(function()
    local url
    local ok, u = pcall(function()
        return Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.Avatar, Enum.ThumbnailSize.Size420x420)
    end)
    if ok and u then url = u end
    if not url then
        local ok2, u2 = pcall(function()
            return Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.AvatarBust, Enum.ThumbnailSize.Size420x420)
        end)
        if ok2 and u2 then url = u2 end
    end
    if url then
        avatarImg.Image = url
        avatarImg.Visible = true
        avatarHint.Visible = false
    end
end)

------------------------------------------------------------------------
-- ÍCONES (Lucide com fallback de glifo)
------------------------------------------------------------------------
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

task.spawn(function()
    local ok, Lucide = pcall(function()
        return loadstring(game:HttpGet("https://github.com/latte-soft/lucide-roblox/releases/download/0.1.3/lucide-roblox.luau"))()
    end)
    if not ok or not Lucide then return end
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
end)

------------------------------------------------------------------------
-- RAIL: ABAS (só visual)
------------------------------------------------------------------------
local TABS = {
    { icon = "file-text",       glyph = "▤" },
    { icon = "mouse-pointer-2", glyph = "➤" },
    { icon = "settings",        glyph = "⚙" },
    { icon = "gamepad-2",       glyph = "▭" },
    { icon = "shopping-cart",   glyph = "▦" },
}

local tabButtons = {}
local function setActive(idx)
    for i, tb in ipairs(tabButtons) do
        local on = (i == idx)
        tb.btn.BackgroundColor3 = on and C.item or C.rail
        local col = on and C.text or C.muted
        tb.slot.img.ImageColor3 = col
        tb.slot.txt.TextColor3 = col
    end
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
    local slot = makeIcon(btn, t.icon, t.glyph, C.muted)
    tabButtons[i] = { btn = btn, slot = slot }
    btn.MouseButton1Click:Connect(function()
        setActive(i)
    end)
end
setActive(1)

-- fechar (X) no pé do rail
local closeBtn = new("TextButton", {
    Size = UDim2.new(0, 40, 0, 40),
    Position = UDim2.new(0, 8, 1, -52),
    BackgroundColor3 = C.rail,
    BorderSizePixel = 0,
    Text = "",
    AutoButtonColor = false,
}, rail)
corner(closeBtn, UDim.new(0, 10))
makeIcon(closeBtn, "x", "✕", C.muted)

------------------------------------------------------------------------
-- DRAG
------------------------------------------------------------------------
local function overControls(pos)
    for _, b in ipairs({ minBtn, maxBtn }) do
        local ap = b.AbsolutePosition
        local as = b.AbsoluteSize
        if pos.X >= ap.X and pos.X <= ap.X + as.X
        and pos.Y >= ap.Y and pos.Y <= ap.Y + as.Y then
            return true
        end
    end
    return false
end

local function makeDraggable(frame, handle, ignoreControls)
    local dragging, startInput, startPos = false, nil, nil
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            if ignoreControls and overControls(input.Position) then return end
            dragging = true
            startInput = input.Position
            startPos = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
            local d = input.Position - startInput
            frame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + d.X,
                startPos.Y.Scale, startPos.Y.Offset + d.Y
            )
        end
    end)
end

makeDraggable(main, header, true)

-- float drag
local floatDragging, floatMoved = false, false
local floatStartPos, floatStartInput = nil, nil
float.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        floatDragging = true
        floatMoved = false
        floatStartInput = input.Position
        floatStartPos = float.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                floatDragging = false
            end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if floatDragging and (input.UserInputType == Enum.UserInputType.MouseMovement
    or input.UserInputType == Enum.UserInputType.Touch) then
        local d = input.Position - floatStartInput
        if d.Magnitude > 6 then floatMoved = true end
        float.Position = UDim2.new(
            floatStartPos.X.Scale, floatStartPos.X.Offset + d.X,
            floatStartPos.Y.Scale, floatStartPos.Y.Offset + d.Y
        )
    end
end)

------------------------------------------------------------------------
-- AÇÕES (só UI)
------------------------------------------------------------------------
local maxed = false
maxBtn.MouseButton1Click:Connect(function()
    maxed = not maxed
    main.Size = maxed and MAX_SIZE or NORMAL_SIZE
    fitScale()
end)

minBtn.MouseButton1Click:Connect(function()
    main.Visible = false
    float.Visible = true
end)

float.MouseButton1Click:Connect(function()
    if floatMoved then return end
    main.Visible = true
    float.Visible = false
end)

------------------------------------------------------------------------
-- UNLOAD
------------------------------------------------------------------------
local function Unload()
    for _, c in ipairs(conns) do
        pcall(function() c:Disconnect() end)
    end
    conns = {}
    pcall(function() screen:Destroy() end)
    GENV.BlackHub = nil
end

closeBtn.MouseButton1Click:Connect(Unload)
GENV.BlackHub = { Unload = Unload }

print("[BLACK HUB] interface carregada")
