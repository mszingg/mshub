--[[
    ╔══════════════════════════════════════════════╗
    ║   VOLLEY HUB · Volleyball Legends            ║
    ║   ESP + Silent Spike · Arceus X compatible   ║
    ╚══════════════════════════════════════════════╝
    Abas: Início · ESP · Spike · Config
    Teclas: [E] spike manual · [RightCtrl] não usado
]]

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local Workspace        = game:GetService("Workspace")

local LP   = Players.LocalPlayer
local GENV = (getgenv and getgenv()) or _G

-- unload anterior
if GENV.VolleyHub and GENV.VolleyHub.Unload then
    pcall(GENV.VolleyHub.Unload)
end

------------------------------------------------------------------------
-- CONFIG
------------------------------------------------------------------------
local Config = {
    ESP = {
        Enabled  = true,
        Box      = true,
        Name     = true,
        Distance = true,
        Health   = true,
        Tracer   = false,
        TeamCheck= false,
        Color    = Color3.fromRGB(59, 130, 246),
    },
    Spike = {
        Enabled = false,
        Auto    = true,
        Mode    = "Quadra",      -- "Câmera" | "Inimigo" | "Quadra"
        Power   = 220,
        Up      = 45,
        Range   = 16,
        Key     = Enum.KeyCode.E,
    },
}

-- Tema
local T = {
    bg      = Color3.fromRGB(9, 12, 20),
    card    = Color3.fromRGB(15, 20, 32),
    card2   = Color3.fromRGB(21, 27, 43),
    stroke  = Color3.fromRGB(38, 48, 70),
    text    = Color3.fromRGB(238, 242, 251),
    muted   = Color3.fromRGB(136, 148, 176),
    accent  = Color3.fromRGB(59, 130, 246),
    accent2 = Color3.fromRGB(34, 211, 238),
    green   = Color3.fromRGB(52, 211, 153),
    off     = Color3.fromRGB(40, 48, 68),
}
local FONT   = Enum.Font.Gotham
local FONT_B = Enum.Font.GothamBold
local FONT_M = Enum.Font.GothamMedium

local connections = {}
local function bind(signal, fn)
    local c = signal:Connect(fn)
    table.insert(connections, c)
    return c
end

------------------------------------------------------------------------
-- HELPERS UI
------------------------------------------------------------------------
local function new(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do
        o[k] = v
    end
    if parent then o.Parent = parent end
    return o
end

local function corner(obj, r)
    new("UICorner", { CornerRadius = r or UDim.new(0, 10) }, obj)
end

local function resolveGuiParent()
    if gethui then
        local ok, h = pcall(gethui)
        if ok and h then return h end
    end
    local ok, cg = pcall(function() return game:GetService("CoreGui") end)
    if ok and cg then return cg end
    return LP:WaitForChild("PlayerGui")
end

------------------------------------------------------------------------
-- UI: ESTRUTURA
------------------------------------------------------------------------
local screen = new("ScreenGui", {
    Name = "VolleyHub",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 9999,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, resolveGuiParent())

-- Botão flutuante
local float = new("TextButton", {
    Size = UDim2.new(0, 54, 0, 54),
    Position = UDim2.new(1, -72, 1, -92),
    BackgroundColor3 = T.accent,
    BorderSizePixel = 0,
    Text = "",
    AutoButtonColor = false,
    ClipsDescendants = true,
}, screen)
corner(float, UDim.new(1, 0))
new("UIGradient", { Color = ColorSequence.new(T.accent, T.accent2), Rotation = 45 }, float)
new("TextLabel", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 1, 0),
    Font = FONT_B,
    Text = "V",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 24,
}, float)
new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 1, Transparency = 0.7 }, float)

-- Frame principal
local main = new("Frame", {
    Size = UDim2.new(0, 460, 0, 320),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = T.bg,
    BorderSizePixel = 0,
    Visible = false,
    ClipsDescendants = true,
}, screen)
corner(main, UDim.new(0, 16))
new("UIStroke", { Color = T.stroke, Thickness = 1 }, main)

-- Autoescala pra caber no celular (Arceus/mobile)
local uiScale = new("UIScale", { Scale = 1 }, main)
local function fitScale()
    local cam = Workspace.CurrentCamera
    if not cam then return end
    local vp = cam.ViewportSize
    local s = math.min(vp.X / 500, vp.Y / 360, 1)
    uiScale.Scale = math.clamp(s, 0.55, 1)
end
fitScale()
do
    local cam = Workspace.CurrentCamera
    if cam then
        bind(cam:GetPropertyChangedSignal("ViewportSize"), fitScale)
    end
end

-- Header
local header = new("Frame", {
    Size = UDim2.new(1, 0, 0, 46),
    BackgroundTransparency = 1,
}, main)
new("Frame", {
    Size = UDim2.new(1, 0, 0, 1),
    Position = UDim2.new(0, 0, 1, 0),
    BackgroundColor3 = T.stroke,
    BorderSizePixel = 0,
}, header)
new("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 16, 0, 7),
    Size = UDim2.new(1, -80, 0, 20),
    Font = FONT_B,
    Text = "VOLLEY",
    TextColor3 = T.text,
    TextSize = 16,
    TextXAlignment = Enum.TextXAlignment.Left,
}, header)
new("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 16, 0, 25),
    Size = UDim2.new(1, -80, 0, 14),
    Font = FONT_M,
    Text = "Volleyball Legends",
    TextColor3 = T.muted,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
}, header)

local closeBtn = new("TextButton", {
    Size = UDim2.new(0, 28, 0, 28),
    Position = UDim2.new(1, -40, 0, 9),
    BackgroundColor3 = T.card2,
    BorderSizePixel = 0,
    Font = FONT_B,
    Text = "×",
    TextSize = 18,
    TextColor3 = T.muted,
    AutoButtonColor = false,
}, header)
corner(closeBtn, UDim.new(0, 8))

-- Tab bar
local tabbar = new("Frame", {
    Size = UDim2.new(0, 122, 1, -46),
    Position = UDim2.new(0, 0, 0, 46),
    BackgroundTransparency = 1,
}, main)

-- Content
local content = new("Frame", {
    Size = UDim2.new(1, -122, 1, -46),
    Position = UDim2.new(0, 122, 0, 46),
    BackgroundColor3 = T.card,
    BorderSizePixel = 0,
}, main)

local pages = {}
local function makePage(name)
    local sf = new("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = T.stroke,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
    }, content)
    new("UIPadding", {
        PaddingLeft = UDim.new(0, 16),
        PaddingRight = UDim.new(0, 16),
        PaddingTop = UDim.new(0, 14),
        PaddingBottom = UDim.new(0, 16),
    }, sf)
    new("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, sf)
    pages[name] = sf
    return sf
end

local function section(parent, text)
    local l = new("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 22),
        Font = FONT_B,
        Text = text,
        TextColor3 = T.accent2,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, parent)
    new("UITextSizeConstraint", { MaxTextSize = 11 }, l)
    return l
end

------------------------------------------------------------------------
-- WIDGETS
------------------------------------------------------------------------
local function makeToggle(parent, label, default, onChange)
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundTransparency = 1,
    }, parent)

    local text = new("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -58, 1, 0),
        Font = FONT_M,
        Text = label,
        TextColor3 = T.text,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)

    local pill = new("Frame", {
        Size = UDim2.new(0, 38, 0, 20),
        Position = UDim2.new(1, -38, 0.5, -10),
        BackgroundColor3 = default and T.accent or T.off,
        BorderSizePixel = 0,
    }, row)
    corner(pill, UDim.new(1, 0))

    local knob = new("Frame", {
        Size = UDim2.new(0, 16, 0, 16),
        Position = default and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
    }, pill)
    corner(knob, UDim.new(1, 0))

    local state = default
    local function apply(animate)
        local gp = state and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
        local gc = state and T.accent or T.off
        if animate then
            TweenService:Create(knob, TweenInfo.new(0.15), { Position = gp }):Play()
            TweenService:Create(pill, TweenInfo.new(0.15), { BackgroundColor3 = gc }):Play()
        else
            knob.Position = gp
            pill.BackgroundColor3 = gc
        end
    end
    local function set(v, fire)
        state = v
        apply(true)
        if fire and onChange then onChange(state) end
    end

    local function tap(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            set(not state, true)
        end
    end
    pill.InputBegan:Connect(tap)
    text.InputBegan:Connect(tap)

    return { set = set, row = row }
end

local function makeSlider(parent, label, minVal, maxVal, default, step, onChange)
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundTransparency = 1,
    }, parent)

    new("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -54, 0, 16),
        Font = FONT_M,
        Text = label,
        TextColor3 = T.muted,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    local valLbl = new("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -54, 0, 0),
        Size = UDim2.new(0, 54, 0, 16),
        Font = FONT,
        Text = tostring(default),
        TextColor3 = T.accent2,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Right,
    }, row)

    local track = new("Frame", {
        Size = UDim2.new(1, 0, 0, 6),
        Position = UDim2.new(0, 0, 0, 26),
        BackgroundColor3 = T.off,
        BorderSizePixel = 0,
    }, row)
    corner(track, UDim.new(1, 0))
    local fill = new("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = T.accent,
        BorderSizePixel = 0,
    }, track)
    corner(fill, UDim.new(1, 0))
    local knob = new("Frame", {
        Size = UDim2.new(0, 12, 0, 12),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
    }, track)
    corner(knob, UDim.new(1, 0))

    local value = default
    local function set(v, fire)
        v = math.clamp(v, minVal, maxVal)
        if step and step > 0 then
            v = math.floor((v / step) + 0.5) * step
        end
        value = v
        local frac = (value - minVal) / (maxVal - minVal)
        fill.Size = UDim2.new(frac, 0, 1, 0)
        knob.Position = UDim2.new(frac, 0, 0.5, 0)
        valLbl.Text = (step and step < 1)
            and string.format("%.2f", value)
            or tostring(math.floor(value))
        if fire and onChange then onChange(value) end
    end
    set(default, false)

    local dragging = false
    local function updateFromX(px)
        local ax = track.AbsolutePosition.X
        local w = track.AbsoluteSize.X
        if w <= 0 then return end
        local frac = math.clamp((px - ax) / w, 0, 1)
        set(minVal + frac * (maxVal - minVal), true)
    end
    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            updateFromX(input.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
            updateFromX(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    return { set = set }
end

local function makeModeSelector(parent, label, options, default, onChange)
    local wrap = new("Frame", {
        Size = UDim2.new(1, 0, 0, 56),
        BackgroundTransparency = 1,
    }, parent)
    new("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 16),
        Font = FONT_M,
        Text = label,
        TextColor3 = T.muted,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, wrap)
    local bar = new("Frame", {
        Size = UDim2.new(1, 0, 0, 30),
        Position = UDim2.new(0, 0, 0, 21),
        BackgroundColor3 = T.card2,
        BorderSizePixel = 0,
    }, wrap)
    corner(bar, UDim.new(0, 8))

    local current = default
    local buttons = {}
    local n = #options
    local function refresh()
        for name, btn in pairs(buttons) do
            local sel = (name == current)
            btn.BackgroundColor3 = sel and T.accent or T.card2
            btn.TextColor3 = sel and Color3.new(1, 1, 1) or T.muted
        end
    end
    for i, name in ipairs(options) do
        local btn = new("TextButton", {
            Size = UDim2.new(1 / n, -4, 1, -6),
            Position = UDim2.new((i - 1) / n, 2, 0, 3),
            BackgroundColor3 = T.card2,
            BorderSizePixel = 0,
            Font = FONT_M,
            Text = name,
            TextSize = 12,
            TextColor3 = T.muted,
            AutoButtonColor = false,
        }, bar)
        corner(btn, UDim.new(0, 6))
        buttons[name] = btn
        btn.MouseButton1Click:Connect(function()
            current = name
            refresh()
            if onChange then onChange(name) end
        end)
    end
    refresh()

    return { get = function() return current end }
end

------------------------------------------------------------------------
-- PÁGINAS
------------------------------------------------------------------------
-- Início
local homePage = makePage("Início")
local banner = new("Frame", {
    Size = UDim2.new(1, 0, 0, 74),
    BackgroundColor3 = T.card2,
    BorderSizePixel = 0,
}, homePage)
corner(banner, UDim.new(0, 12))
new("UIGradient", {
    Color = ColorSequence.new(T.accent, T.accent2),
    Rotation = 35,
    Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.84),
        NumberSequenceKeypoint.new(1, 1),
    }),
}, banner)
new("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 14, 0, 12),
    Size = UDim2.new(1, -28, 0, 22),
    Font = FONT_B,
    Text = "Volley Hub",
    TextColor3 = T.text,
    TextSize = 18,
    TextXAlignment = Enum.TextXAlignment.Left,
}, banner)
new("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 14, 0, 36),
    Size = UDim2.new(1, -28, 0, 30),
    Font = FONT_M,
    Text = "ESP e Silent Spike prontos.\nAjuste tudo nas abas ao lado.",
    TextColor3 = T.muted,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
}, banner)

section(homePage, "STATUS")
local statusRow = new("Frame", {
    Size = UDim2.new(1, 0, 0, 26),
    BackgroundTransparency = 1,
}, homePage)
new("TextLabel", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 1, 0),
    Font = FONT_M,
    Text = "ESP ativo · Silent Spike desligado",
    TextColor3 = T.green,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left,
}, statusRow)

-- ESP
local espPage = makePage("ESP")
section(espPage, "JOGADORES")
makeToggle(espPage, "Ativar ESP", Config.ESP.Enabled, function(v) Config.ESP.Enabled = v end)
makeToggle(espPage, "Caixa (Box)", Config.ESP.Box, function(v) Config.ESP.Box = v end)
makeToggle(espPage, "Nome", Config.ESP.Name, function(v) Config.ESP.Name = v end)
makeToggle(espPage, "Distância", Config.ESP.Distance, function(v) Config.ESP.Distance = v end)
makeToggle(espPage, "Barra de vida", Config.ESP.Health, function(v) Config.ESP.Health = v end)
makeToggle(espPage, "Linha (Tracer)", Config.ESP.Tracer, function(v) Config.ESP.Tracer = v end)
makeToggle(espPage, "Ocultar do time", Config.ESP.TeamCheck, function(v) Config.ESP.TeamCheck = v end)

-- Spike
local spikePage = makePage("Spike")
section(spikePage, "SILENT SPIKE")
makeToggle(spikePage, "Ativar Silent Spike", Config.Spike.Enabled, function(v)
    Config.Spike.Enabled = v
    local lbl = statusRow and statusRow:FindFirstChildOfClass("TextLabel")
    if lbl then
        lbl.Text = v and "ESP ativo · Silent Spike ligado" or "ESP ativo · Silent Spike desligado"
        lbl.TextColor3 = v and T.green or T.muted
    end
end)
makeToggle(spikePage, "Automático (sem tecla)", Config.Spike.Auto, function(v) Config.Spike.Auto = v end)
makeModeSelector(spikePage, "Alvo do spike", { "Câmera", "Inimigo", "Quadra" }, Config.Spike.Mode, function(v)
    Config.Spike.Mode = v
end)
makeSlider(spikePage, "Força", 60, 400, Config.Spike.Power, 5, function(v) Config.Spike.Power = v end)
makeSlider(spikePage, "Elevação", 0, 120, Config.Spike.Up, 2, function(v) Config.Spike.Up = v end)
makeSlider(spikePage, "Alcance", 6, 30, Config.Spike.Range, 1, function(v) Config.Spike.Range = v end)

section(spikePage, "TECLA")
new("TextLabel", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 0, 20),
    Font = FONT_M,
    Text = "Spike manual: tecla  E",
    TextColor3 = T.muted,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left,
}, spikePage)

-- Config
local cfgPage = makePage("Config")
section(cfgPage, "INTERFACE")
new("TextLabel", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 0, 34),
    Font = FONT_M,
    Text = "Toque no botão flutuante  V  para abrir/fechar.\nArraste a janela pela barra superior.",
    TextColor3 = T.muted,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
}, cfgPage)

section(cfgPage, "SISTEMA")
local unloadBtn = new("TextButton", {
    Size = UDim2.new(1, 0, 0, 34),
    BackgroundColor3 = Color3.fromRGB(60, 26, 40),
    BorderSizePixel = 0,
    Font = FONT_B,
    Text = "Descarregar Hub",
    TextColor3 = Color3.fromRGB(244, 114, 182),
    TextSize = 13,
    AutoButtonColor = false,
}, cfgPage)
corner(unloadBtn, UDim.new(0, 9))

new("TextLabel", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 0, 40),
    Font = FONT_M,
    Text = "A bola é detectada automaticamente\npelo nome (ball / volley).",
    TextColor3 = T.muted,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
}, cfgPage)

------------------------------------------------------------------------
-- TAB BAR
------------------------------------------------------------------------
local tabOrder = { "Início", "ESP", "Spike", "Config" }
local tabButtons = {}
local function selectTab(name)
    for t, btn in pairs(tabButtons) do
        local sel = (t == name)
        btn.BackgroundColor3 = sel and T.accent or T.card2
        btn.TextColor3 = sel and Color3.new(1, 1, 1) or T.muted
    end
    for t, page in pairs(pages) do
        page.Visible = (t == name)
    end
end

for i, name in ipairs(tabOrder) do
    local btn = new("TextButton", {
        Size = UDim2.new(0, 106, 0, 34),
        Position = UDim2.new(0, 8, 0, 12 + (i - 1) * 42),
        BackgroundColor3 = T.card2,
        BorderSizePixel = 0,
        Font = FONT_B,
        Text = name,
        TextSize = 13,
        TextColor3 = T.muted,
        AutoButtonColor = false,
    }, tabbar)
    corner(btn, UDim.new(0, 9))
    tabButtons[name] = btn
    btn.MouseButton1Click:Connect(function()
        selectTab(name)
    end)
end

selectTab("Início")

------------------------------------------------------------------------
-- DRAG
------------------------------------------------------------------------
local function makeDraggable(frame, handle)
    local dragging, startPos, startInput = false, nil, nil
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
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

makeDraggable(main, header)

-- float drag + toggle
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
float.MouseButton1Click:Connect(function()
    if not floatMoved then
        main.Visible = not main.Visible
    end
end)
closeBtn.MouseButton1Click:Connect(function()
    main.Visible = false
end)

------------------------------------------------------------------------
-- ESP ENGINE
------------------------------------------------------------------------
local DRAWING = pcall(function()
    local d = Drawing.new("Square")
    d:Remove()
end)

local espStore = {}

local function createEsp(plr)
    if espStore[plr] then return espStore[plr] end
    local o = {}
    if DRAWING then
        o.box = Drawing.new("Square")
        o.box.Thickness = 1
        o.box.Filled = false

        o.name = Drawing.new("Text")
        o.name.Size = 13
        o.name.Center = true
        o.name.Outline = true
        o.name.OutlineColor = Color3.new(0, 0, 0)
        pcall(function() o.name.Font = 2 end)

        o.dist = Drawing.new("Text")
        o.dist.Size = 12
        o.dist.Center = true
        o.dist.Outline = true
        o.dist.OutlineColor = Color3.new(0, 0, 0)
        pcall(function() o.dist.Font = 2 end)

        o.health = Drawing.new("Square")
        o.health.Filled = true

        o.tracer = Drawing.new("Line")
        o.tracer.Thickness = 1
    else
        local hl = Instance.new("Highlight")
        hl.Name = "VolleyESP"
        hl.FillTransparency = 0.65
        hl.OutlineTransparency = 0
        hl.FillColor = Config.ESP.Color
        o.highlight = hl
    end
    espStore[plr] = o
    return o
end

local function hideEsp(o)
    if not o then return end
    if DRAWING then
        o.box.Visible = false
        o.name.Visible = false
        o.dist.Visible = false
        o.health.Visible = false
        o.tracer.Visible = false
    elseif o.highlight then
        o.highlight.Enabled = false
    end
end

local function renderESP()
    local cam = Workspace.CurrentCamera
    if not cam then return end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP then
            local o = createEsp(plr)
            local char = plr.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local head = char and char:FindFirstChild("Head")

            local visible = Config.ESP.Enabled and char and hum and hrp and head and hum.Health > 0
            if visible and Config.ESP.TeamCheck and plr.Team and LP.Team and plr.Team == LP.Team then
                visible = false
            end

            if not visible then
                hideEsp(o)
            else
                local headSP = cam:WorldToViewportPoint(head.Position + Vector3.new(0, 0.7, 0))
                local feetSP = cam:WorldToViewportPoint(hrp.Position - Vector3.new(0, 2.9, 0))
                local onScreen = headSP.Z > 0 and feetSP.Z > 0
                local dist = (cam.CFrame.Position - hrp.Position).Magnitude

                if onScreen then
                    local h = math.abs(feetSP.Y - headSP.Y)
                    local w = h * 0.55
                    local x = headSP.X - w / 2
                    local y = headSP.Y
                    local col = Config.ESP.Color

                    if DRAWING then
                        o.box.Color = col
                        o.box.Position = Vector2.new(x, y)
                        o.box.Size = Vector2.new(w, h)
                        o.box.Visible = Config.ESP.Box

                        o.name.Text = plr.Name
                        o.name.Color = col
                        o.name.Position = Vector2.new(headSP.X, y - 17)
                        o.name.Visible = Config.ESP.Name

                        o.dist.Text = string.format("%d m", math.floor(dist))
                        o.dist.Color = col
                        o.dist.Position = Vector2.new(headSP.X, y + h + 2)
                        o.dist.Visible = Config.ESP.Distance

                        if Config.ESP.Health then
                            local frac = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                            local bh = h * frac
                            o.health.Position = Vector2.new(x - 5, y + (h - bh))
                            o.health.Size = Vector2.new(3, bh)
                            o.health.Color = Color3.fromRGB(52, 211, 153):Lerp(Color3.fromRGB(248, 113, 113), 1 - frac)
                            o.health.Visible = true
                        else
                            o.health.Visible = false
                        end

                        if Config.ESP.Tracer then
                            o.tracer.From = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y)
                            o.tracer.To = Vector2.new(headSP.X, y + h)
                            o.tracer.Color = col
                            o.tracer.Visible = true
                        else
                            o.tracer.Visible = false
                        end
                    elseif o.highlight then
                        o.highlight.Enabled = true
                        o.highlight.FillColor = col
                        o.highlight.Adornee = char
                        if o.highlight.Parent ~= char then
                            o.highlight.Parent = char
                        end
                    end
                else
                    hideEsp(o)
                end
            end
        end
    end
end

bind(Players.PlayerRemoving, function(plr)
    local o = espStore[plr]
    if not o then return end
    if DRAWING then
        for _, k in ipairs({ "box", "name", "dist", "health", "tracer" }) do
            if o[k] then pcall(function() o[k]:Remove() end) end
        end
    elseif o.highlight then
        pcall(function() o.highlight:Destroy() end)
    end
    espStore[plr] = nil
end)

------------------------------------------------------------------------
-- SILENT SPIKE ENGINE
------------------------------------------------------------------------
local ballCache, lastScan = nil, 0
local BALL_NAMES = { "Volleyball", "VolleyBall", "Volleyball1", "Ball", "ball", "Volley" }

local function getBall()
    local now = tick()
    if ballCache and ballCache.Parent then
        return ballCache
    end
    -- throttle: evita varrer o workspace todo frame
    if (now - lastScan) < 0.4 then
        return nil
    end
    lastScan = now
    for _, name in ipairs(BALL_NAMES) do
        local b = Workspace:FindFirstChild(name, true)
        if b and b:IsA("BasePart") then
            ballCache = b
            return b
        end
    end
    for _, d in ipairs(Workspace:GetDescendants()) do
        if d:IsA("BasePart") then
            local n = string.lower(d.Name)
            if string.find(n, "ball") or string.find(n, "volley") then
                ballCache = d
                return d
            end
        end
    end
    ballCache = nil
    return nil
end

local function nearestOpponentPos()
    local myChar = LP.Character
    local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myHrp then return nil end
    local best, bestDist = nil, math.huge
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP then
            local sameTeam = plr.Team and LP.Team and plr.Team == LP.Team
            if not sameTeam then
                local c = plr.Character
                local hrp = c and c:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local d = (hrp.Position - myHrp.Position).Magnitude
                    if d < bestDist then
                        bestDist = d
                        best = hrp.Position
                    end
                end
            end
        end
    end
    return best
end

local lastSpike = 0
local function silentSpike()
    if not Config.Spike.Enabled then return end
    local now = tick()
    if (now - lastSpike) < 0.15 then return end

    local cam = Workspace.CurrentCamera
    local ball = getBall()
    local char = LP.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not (ball and hrp and cam) then return end
    if (ball.Position - hrp.Position).Magnitude > Config.Spike.Range then return end

    lastSpike = now

    local target = nil
    if Config.Spike.Mode == "Câmera" then
        target = ball.Position + cam.CFrame.LookVector * 60
    elseif Config.Spike.Mode == "Inimigo" then
        target = nearestOpponentPos()
    end
    if not target then
        target = nearestOpponentPos() or (ball.Position + cam.CFrame.LookVector * 60)
    end

    local flat = Vector3.new(target.X - ball.Position.X, 0, target.Z - ball.Position.Z)
    if flat.Magnitude < 0.1 then
        flat = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
    end
    flat = flat.Unit

    -- gira o personagem para o alvo (o spike do jogo segue a direção)
    pcall(function()
        hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + flat)
    end)

    -- "silent hit": reescreve a velocidade da bola
    pcall(function()
        ball.AssemblyLinearVelocity = flat * Config.Spike.Power + Vector3.new(0, Config.Spike.Up, 0)
    end)
end

bind(RunService.RenderStepped, function()
    pcall(renderESP)
end)

bind(RunService.Heartbeat, function()
    if not Config.Spike.Enabled then return end
    local ball = getBall()
    local char = LP.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not (ball and hrp) then return end

    if (ball.Position - hrp.Position).Magnitude <= Config.Spike.Range then
        -- status
        if statusRow and statusRow:FindFirstChildOfClass("TextLabel") then
            statusRow:FindFirstChildOfClass("TextLabel").Text = "ESP ativo · bola no alcance"
            statusRow:FindFirstChildOfClass("TextLabel").TextColor3 = T.accent2
        end
        if Config.Spike.Auto then
            silentSpike()
        end
    else
        if statusRow and statusRow:FindFirstChildOfClass("TextLabel") then
            local lbl = statusRow:FindFirstChildOfClass("TextLabel")
            lbl.Text = "ESP ativo · Silent Spike ligado"
            lbl.TextColor3 = T.green
        end
    end
end)

bind(UserInputService.InputBegan, function(input, gp)
    if gp then return end
    if input.KeyCode == Config.Spike.Key then
        silentSpike()
    end
end)

------------------------------------------------------------------------
-- UNLOAD
------------------------------------------------------------------------
local function Unload()
    for _, c in ipairs(connections) do
        pcall(function() c:Disconnect() end)
    end
    connections = {}
    for _, o in pairs(espStore) do
        if DRAWING then
            for _, k in ipairs({ "box", "name", "dist", "health", "tracer" }) do
                if o[k] then pcall(function() o[k]:Remove() end) end
            end
        elseif o.highlight then
            pcall(function() o.highlight:Destroy() end)
        end
    end
    espStore = {}
    pcall(function() screen:Destroy() end)
    GENV.VolleyHub = nil
end

unloadBtn.MouseButton1Click:Connect(Unload)
GENV.VolleyHub = { Unload = Unload }

-- abre o menu no load
main.Visible = true

print("[VOLLEY HUB] carregado · ESP + Silent Spike")
