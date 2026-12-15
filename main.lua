--[[
    ╔══════════════════════════════════════════════╗
    ║   BLACK HUB · Volleyball Legends             ║
    ║   Interface preto/roxo · avatar 3D girando   ║
    ╚══════════════════════════════════════════════╝
    Somente interface. Botões: ✕ sai · □ maximiza.
]]

local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService       = game:GetService("RunService")
local Workspace        = game:GetService("Workspace")

local LP   = Players.LocalPlayer
local GENV = (getgenv and getgenv()) or _G

if GENV.BlackHub and GENV.BlackHub.Unload then
    pcall(GENV.BlackHub.Unload)
end

------------------------------------------------------------------------
-- CORES / FONTES  (preto + roxo)
------------------------------------------------------------------------
local C = {
    bg      = Color3.fromRGB(9, 8, 13),
    body    = Color3.fromRGB(6, 5, 9),
    panel   = Color3.fromRGB(13, 10, 19),
    stroke  = Color3.fromRGB(40, 29, 58),
    discord = Color3.fromRGB(18, 14, 26),
    text    = Color3.fromRGB(245, 245, 250),
    muted   = Color3.fromRGB(150, 140, 168),
    purple  = Color3.fromRGB(139, 92, 246),
    purple2 = Color3.fromRGB(168, 85, 247),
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

-- acesa roxa sob o header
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

-- título branco no preto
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
new("UIStroke", { Color = C.purple, Thickness = 1, Transparency = 0.55 }, pill)
new("TextLabel", {
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundTransparency = 1,
    Font = FONT_M,
    Text = "discord.gg/R4A3E3qes",
    TextSize = 12,
    TextColor3 = C.muted,
}, pill)

-- botões: X (sai) e □ (maximiza)
local xBtn = new("TextButton", {
    Size = UDim2.new(0, 26, 0, 26),
    Position = UDim2.new(1, -62, 0, 16),
    BackgroundTransparency = 1,
    Text = "✕",
    Font = FONT_B,
    TextSize = 15,
    TextColor3 = C.muted,
    AutoButtonColor = false,
}, header)
local sqBtn = new("TextButton", {
    Size = UDim2.new(0, 26, 0, 26),
    Position = UDim2.new(1, -32, 0, 16),
    BackgroundTransparency = 1,
    Text = "□",
    Font = FONT,
    TextSize = 14,
    TextColor3 = C.muted,
    AutoButtonColor = false,
}, header)

xBtn.MouseEnter:Connect(function() xBtn.TextColor3 = C.purple end)
xBtn.MouseLeave:Connect(function() xBtn.TextColor3 = C.muted end)
sqBtn.MouseEnter:Connect(function() sqBtn.TextColor3 = C.purple end)
sqBtn.MouseLeave:Connect(function() sqBtn.TextColor3 = C.muted end)

------------------------------------------------------------------------
-- CORPO
------------------------------------------------------------------------
local content = new("Frame", {
    Size = UDim2.new(1, -246, 1, -100),
    Position = UDim2.new(0, 16, 0, 84),
    BackgroundColor3 = C.body,
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, main)
corner(content, UDim.new(0, 14))
new("UIStroke", { Color = C.stroke, Thickness = 1 }, content)

local avatarPanel = new("Frame", {
    Size = UDim2.new(0, 200, 1, -100),
    Position = UDim2.new(1, -216, 0, 84),
    BackgroundColor3 = C.panel,
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, main)
corner(avatarPanel, UDim.new(0, 14))
new("UIStroke", { Color = C.stroke, Thickness = 1 }, avatarPanel)

------------------------------------------------------------------------
-- AVATAR 3D GIRANDO
------------------------------------------------------------------------
local viewport = new("ViewportFrame", {
    Size = UDim2.new(1, -20, 1, -20),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundTransparency = 1,
    Ambient = Color3.fromRGB(150, 135, 180),
    LightColor = Color3.fromRGB(255, 255, 255),
    LightDirection = Vector3.new(-0.4, -1, -0.7),
}, avatarPanel)

local world = new("WorldModel", {}, viewport)
local vcam = new("Camera", { FieldOfView = 28 }, viewport)
viewport.CurrentCamera = vcam

local avatarModel, avatarPivot, spinAngle = nil, CFrame.new(), 0

local function clearAvatar()
    if avatarModel then
        avatarModel:Destroy()
        avatarModel = nil
    end
end

local function buildAvatar()
    clearAvatar()
    local char = LP.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end

    local ok, clone = pcall(function() return char:Clone() end)
    if not ok or not clone then return end

    for _, d in ipairs(clone:GetDescendants()) do
        if d:IsA("Script") or d:IsA("LocalScript") or d:IsA("Sound")
        or d:IsA("ForceField") then
            d:Destroy()
        elseif d:IsA("BasePart") then
            d.Anchored = true
            d.CanCollide = false
            d.CanQuery = false
            d.CanTouch = false
        end
    end

    clone.PrimaryPart = clone:FindFirstChild("HumanoidRootPart")
    clone.Parent = world

    local cf, _ = clone:GetBoundingBox()
    if not cf then clearAvatar() return end

    -- centraliza a caixa do modelo na origem
    clone:PivotTo(clone:GetPivot() - cf.Position)
    local _, size = clone:GetBoundingBox()

    avatarPivot = clone:GetPivot()
    local h = math.max(size.Y, 1)
    local dist = h * 2.35 + 2
    vcam.CFrame = CFrame.new(Vector3.new(0, 0, dist), Vector3.new(0, 0, 0))

    avatarModel = clone
    spinAngle = 0
end

buildAvatar()
bind(LP.CharacterAdded, function()
    task.wait(0.4)
    buildAvatar()
end)

bind(RunService.RenderStepped, function(dt)
    if avatarModel and avatarModel.Parent then
        spinAngle = spinAngle + dt * 1.4
        avatarModel:PivotTo(CFrame.Angles(0, spinAngle, 0) * avatarPivot)
    end
end)

------------------------------------------------------------------------
-- DRAG
------------------------------------------------------------------------
local function overControls(pos)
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
        if overControls(input.Position) then return end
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
UserInputService.InputChanged:Connect(function(input)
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
sqBtn.MouseButton1Click:Connect(function()
    maxed = not maxed
    main.Size = maxed and MAX_SIZE or NORMAL_SIZE
    fitScale()
end)

------------------------------------------------------------------------
-- UNLOAD
------------------------------------------------------------------------
local function Unload()
    for _, c in ipairs(conns) do
        pcall(function() c:Disconnect() end)
    end
    conns = {}
    clearAvatar()
    pcall(function() screen:Destroy() end)
    GENV.BlackHub = nil
end

xBtn.MouseButton1Click:Connect(Unload)
GENV.BlackHub = { Unload = Unload }

print("[BLACK HUB] interface carregada")
