
--[[
    MS SCRIPTS | VOLLEYBALL LEGENDS
    Version 2.0
    Mobile UI / Dark Purple
]]

if _G.__MS_SCRIPTS_RUNNING then
    warn("[MS] Already running")
    return
end
_G.__MS_SCRIPTS_RUNNING = true

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer

local C = {
    bg = Color3.fromRGB(12, 11, 18),
    panel = Color3.fromRGB(21, 19, 30),
    card = Color3.fromRGB(29, 26, 41),
    purple = Color3.fromRGB(151, 82, 255),
    light = Color3.fromRGB(190, 145, 255),
    white = Color3.fromRGB(245, 241, 255),
    muted = Color3.fromRGB(135, 127, 153),
    green = Color3.fromRGB(100, 220, 150)
}

local State = {
    spins = 0,
    codes = {},
    history = {},
    settings = {},
    farmTime = 0,
    farmRunning = false,
    animations = true
}

-- duplicate-safe cleanup
local old = game:GetService("CoreGui"):FindFirstChild("MS_SCRIPTS")
if old then old:Destroy() end

local Screen = Instance.new("ScreenGui")
Screen.Name = "MS_SCRIPTS"
Screen.ResetOnSpawn = false
Screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local parent
pcall(function()
    if gethui then parent = gethui() end
end)

Screen.Parent = parent or Player:WaitForChild("PlayerGui")

local function Corner(obj, radius)
    local x = Instance.new("UICorner")
    x.CornerRadius = UDim.new(0, radius or 10)
    x.Parent = obj
    return x
end

local function Outline(obj, color, thickness)
    local x = Instance.new("UIStroke")
    x.Color = color or C.purple
    x.Thickness = thickness or 1
    x.Transparency = 0.15
    x.Parent = obj
    return x
end

local function New(class, props, parentObj)
    local obj = Instance.new(class)
    for k,v in pairs(props or {}) do
        obj[k] = v
    end
    obj.Parent = parentObj
    return obj
end

local function Animate(obj, props, duration)
    if not State.animations then
        for k,v in pairs(props) do obj[k] = v end
        return
    end

    TweenService:Create(
        obj,
        TweenInfo.new(duration or 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
        props
    ):Play()
end

-- Main window
local Main = New("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(540, 365),
    Position = UDim2.new(0.5, -270, 0.5, -182),
    BackgroundColor3 = C.bg,
    BorderSizePixel = 0,
    Visible = false,
    ClipsDescendants = true
}, Screen)

Corner(Main, 14)
Outline(Main, C.purple, 1.5)

-- Responsive scale
local Scale = New("UIScale", {Scale = 1}, Main)

local function UpdateScale()
    local camera = workspace.CurrentCamera
    if not camera then return end

    local size = camera.ViewportSize
    Scale.Scale = math.min(size.X / 580, size.Y / 400, 1)
end

UpdateScale()

if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateScale)
end

-- Header
local Header = New("Frame", {
    Size = UDim2.new(1, 0, 0, 59),
    BackgroundColor3 = C.panel,
    BorderSizePixel = 0
}, Main)

Corner(Header, 14)

New("TextLabel", {
    Position = UDim2.fromOffset(18, 7),
    Size = UDim2.fromOffset(190, 29),
    BackgroundTransparency = 1,
    Text = "MS SCRIPTS",
    TextColor3 = C.white,
    Font = Enum.Font.GothamBold,
    TextSize = 21,
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

New("TextLabel", {
    Position = UDim2.fromOffset(20, 35),
    Size = UDim2.fromOffset(150, 15),
    BackgroundTransparency = 1,
    Text = "VOLLEYBALL LEGENDS  /  V2.0",
    TextColor3 = C.light,
    Font = Enum.Font.GothamBold,
    TextSize = 8,
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

local Close = New("TextButton", {
    Size = UDim2.fromOffset(37, 34),
    Position = UDim2.new(1, -47, 0, 12),
    BackgroundColor3 = C.purple,
    Text = "×",
    TextColor3 = C.white,
    TextSize = 25,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false
}, Header)

Corner(Close, 9)

-- Dragging
local dragging, dragStart, startPos

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = Main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- Floating MS launcher
local Launcher = New("TextButton", {
    Name = "MSLauncher",
    Size = UDim2.fromOffset(57, 57),
    Position = UDim2.new(0, 20, 0.55, 0),
    BackgroundColor3 = C.purple,
    Text = "",
    AutoButtonColor = false,
    ZIndex = 20
}, Screen)

Corner(Launcher, 13)
Outline(Launcher, C.light, 2)

local LauncherText = New("TextLabel", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Text = "MS",
    TextColor3 = C.white,
    Font = Enum.Font.GothamBlack,
    TextSize = 20,
    ZIndex = 21
}, Launcher)

local rotating = true
task.spawn(function()
    while rotating and Screen.Parent do
        local tween = TweenService:Create(
            Launcher,
            TweenInfo.new(5, Enum.EasingStyle.Linear),
            {Rotation = Launcher.Rotation + 360}
        )
        tween:Play()
        tween.Completed:Wait()
    end
end)

local function ToggleMenu()
    Main.Visible = not Main.Visible
    if Main.Visible then
        Main.Size = UDim2.fromOffset(520, 350)
        Animate(Main, {Size = UDim2.fromOffset(540, 365)}, 0.2)
    end
end

Launcher.MouseButton1Click:Connect(ToggleMenu)
Close.MouseButton1Click:Connect(function()
    Main.Visible = false
end)

-- Sidebar
local Sidebar = New("Frame", {
    Position = UDim2.fromOffset(0, 59),
    Size = UDim2.new(0, 145, 1, -59),
    BackgroundColor3 = C.panel,
    BorderSizePixel = 0
}, Main)

local Pages = New("Frame", {
    Position = UDim2.fromOffset(155, 69),
    Size = UDim2.new(1, -165, 1, -80),
    BackgroundTransparency = 1
}, Main)

local PageData = {}
local CurrentPage

local Tabs = {
    {"◇", "ESP"},
    {"⌖", "AIM"},
    {"✧", "MISC"},
    {"ϟ", "FARM"},
    {"⟳", "SPINS"},
    {"⚙", "CONFIG"}
}

local function CreatePage(name)
    local page = New("ScrollingFrame", {
        Name = name,
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = C.purple,
        CanvasSize = UDim2.fromOffset(0, 0),
        Visible = false
    }, Pages)

    local layout = New("UIListLayout", {
        Padding = UDim.new(0, 9),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, page)

    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        page.CanvasSize = UDim2.fromOffset(
            0, layout.AbsoluteContentSize.Y + 12
        )
    end)

    PageData[name] = page
    return page
end

local function OpenTab(name)
    for tab, page in pairs(PageData) do
        page.Visible = tab == name
    end

    for tab, data in pairs(TabButtons) do
        Animate(data, {
            BackgroundColor3 = tab == name and C.purple or C.card
        }, 0.15)
    end

    CurrentPage = name
end

TabButtons = {}

for i, tab in ipairs(Tabs) do
    local name = tab[2]
    local page = CreatePage(name)

    local button = New("TextButton", {
        Position = UDim2.fromOffset(7, 8 + (i-1)*48),
        Size = UDim2.new(1, -14, 0, 41),
        BackgroundColor3 = C.card,
        Text = tab[1] .. "     " .. name,
        TextColor3 = C.white,
        TextSize = 13,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false
    }, Sidebar)

    Corner(button, 9)
    TabButtons[name] = button

    button.MouseButton1Click:Connect(function()
        OpenTab(name)
    end)
end

-- UI components
local function Section(page, title)
    return New("TextLabel", {
        Size = UDim2.new(1, -8, 0, 33),
        BackgroundColor3 = C.panel,
        Text = "  " .. title,
        TextColor3 = C.light,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left
    }, page)
end

local function Info(page, text)
    local label = New("TextLabel", {
        Size = UDim2.new(1, -8, 0, 43),
        BackgroundColor3 = C.card,
        Text = "  " .. text,
        TextColor3 = C.muted,
        TextSize = 11,
        Font = Enum.Font.Gotham,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left
    }, page)

    Corner(label, 8)
    return label
end

local function Action(page, text, callback)
    local button = New("TextButton", {
        Size = UDim2.new(1, -8, 0, 42),
        BackgroundColor3 = C.card,
        Text = text,
        TextColor3 = C.white,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false
    }, page)

    Corner(button, 9)
    button.MouseButton1Click:Connect(callback)
    return button
end

local function Toggle(page, id, text, callback)
    State.settings[id] = State.settings[id] or false

    local button = New("TextButton", {
        Size = UDim2.new(1, -8, 0, 43),
        BackgroundColor3 = C.card,
        Text = "",
        AutoButtonColor = false
    }, page)

    Corner(button, 9)

    New("TextLabel", {
        Position = UDim2.fromOffset(12, 0),
        Size = UDim2.new(0.75, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = C.white,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left
    }, button)

    local switch = New("Frame", {
        Size = UDim2.fromOffset(35, 19),
        Position = UDim2.new(1, -47, 0.5, -9),
        BackgroundColor3 = C.muted
    }, button)

    Corner(switch, 20)

    local dot = New("Frame", {
        Size = UDim2.fromOffset(13, 13),
        Position = UDim2.fromOffset(3, 3),
        BackgroundColor3 = C.white
    }, switch)

    Corner(dot, 20)

    local function Refresh()
        local enabled = State.settings[id]
        Animate(switch, {
            BackgroundColor3 = enabled and C.purple or C.muted
        })
        Animate(dot, {
            Position = enabled
                and UDim2.fromOffset(19, 3)
                or UDim2.fromOffset(3, 3)
        })
    end

    button.MouseButton1Click:Connect(function()
        State.settings[id] = not State.settings[id]
        Refresh()
        if callback then callback(State.settings[id]) end
    end)

    Refresh()
    return button
end

local function TextInput(page, placeholder)
    local box = New("TextBox", {
        Size = UDim2.new(1, -8, 0, 42),
        BackgroundColor3 = C.card,
        PlaceholderText = placeholder,
        PlaceholderColor3 = C.muted,
        Text = "",
        TextColor3 = C.white,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        ClearTextOnFocus = false
    }, page)

    Corner(box, 9)
    return box
end

-- ESP
local ESP = PageData.ESP
Section(ESP, "VISUAL SETTINGS")
Info(ESP, "Painel reservado para indicadores visuais locais.")
Toggle(ESP, "player_info", "Player information")
Toggle(ESP, "ball_info", "Ball indicator")

-- AIM
local AIM = PageData.AIM
Section(AIM, "AIM SETTINGS")
Info(AIM, "Configurações de interface e indicadores.")
Toggle(AIM, "aim_indicator", "Aim indicator")
Toggle(AIM, "ball_tracking", "Ball tracking display")

-- MISC
local MISC = PageData.MISC
Section(MISC, "CODE MANAGER")
Info(MISC, "Adicione códigos públicos manualmente para organizar sua lista.")

local CodeInput = TextInput(MISC, "Digite um código...")
local CodeStatus = Info(MISC, "Nenhum código adicionado.")

Action(MISC, "＋  ADICIONAR CÓDIGO", function()
    local code = CodeInput.Text:gsub("%s+", "")
    if code == "" then
        CodeStatus.Text = "  Digite um código primeiro."
        return
    end

    table.insert(State.codes, code)
    CodeStatus.Text = "  Código adicionado: " .. code
    CodeInput.Text = ""
end)

Action(MISC, "COPIAR ÚLTIMO CÓDIGO", function()
    local code = State.codes[#State.codes]
    if not code then
        CodeStatus.Text = "  Sua lista está vazia."
        return
    end

    local ok = pcall(function()
        setclipboard(code)
    end)

    CodeStatus.Text = ok and "  Código copiado!" or
        "  Clipboard indisponível neste executor."
end)

Section(MISC, "ROLLBACK")
Action(MISC, "SALVAR CONFIGURAÇÃO", function()
    local snapshot = {}
    for k,v in pairs(State.settings) do
        snapshot[k] = v
    end
    table.insert(State.history, snapshot)
    CodeStatus.Text = "  Configuração salva na sessão."
end)

Action(MISC, "RESTAURAR CONFIGURAÇÃO", function()
    local snapshot = State.history[#State.history]
    if not snapshot then
        CodeStatus.Text = "  Nenhum backup encontrado."
        return
    end

    for k,v in pairs(snapshot) do
        State.settings[k] = v
    end

    CodeStatus.Text = "  Configuração restaurada."
    OpenTab("CONFIG")
end)

Section(MISC, "RUNTIME")
Toggle(MISC, "error_monitor", "Error monitoring")
Toggle(MISC, "animations", "UI animations", function(value)
    State.animations = value
end)

-- FARM
local FARM = PageData.FARM
Section(FARM, "SESSION TRACKER")

local FarmStatus = Info(FARM, "  Status: parado | Tempo: 0s")

local FarmStart = Action(FARM, "INICIAR CONTADOR", function()
    State.farmRunning = true
end)

Action(FARM, "PARAR CONTADOR", function()
    State.farmRunning = false
end)

Action(FARM, "ZERAR CONTADOR", function()
    State.farmRunning = false
    State.farmTime = 0
    FarmStatus.Text = "  Status: parado | Tempo: 0s"
end)

task.spawn(function()
    while Screen.Parent do
        task.wait(1)
        if State.farmRunning then
            State.farmTime += 1
            FarmStatus.Text = "  Status: ativo | Tempo: " ..
                tostring(State.farmTime) .. "s"
        end
    end
end)

Info(FARM, "O contador registra o tempo da sessão. Não automatiza partidas.")

-- SPINS
local SPINS = PageData.SPINS
Section(SPINS, "SPIN TRACKER")

local SpinStatus = Info(SPINS, "  Giros registrados: 0")

Action(SPINS, "+ REGISTRAR GIRO", function()
    State.spins += 1
    SpinStatus.Text = "  Giros registrados: " .. State.spins
end)

Action(SPINS, "DESFAZER ÚLTIMO REGISTRO", function()
    State.spins = math.max(0, State.spins - 1)
    SpinStatus.Text = "  Giros registrados: " .. State.spins
end)

Action(SPINS, "ZERAR HISTÓRICO", function()
    State.spins = 0
    SpinStatus.Text = "  Giros registrados: 0"
end)

Info(SPINS, "Registro manual. Não executa giros ou altera dados do jogo.")

-- CONFIG
local CONFIG = PageData.CONFIG
Section(CONFIG, "INTERFACE")

Toggle(CONFIG, "purple_theme", "Purple theme")
Toggle(CONFIG, "animations", "Animations", function(value)
    State.animations = value
end)

Action(CONFIG, "REINICIAR INTERFACE", function()
    Main.Visible = false
    OpenTab("ESP")
    Main.Visible = true
end)

Action(CONFIG, "FECHAR MS SCRIPTS", function()
    rotating = false
    _G.__MS_SCRIPTS_RUNNING = false
    Screen:Destroy()
end)

-- Error monitoring
local errors = 0

if State.settings.error_monitor then
    warn("[MS] Error monitor enabled.")
end

-- Initial page
OpenTab("ESP")

print("[MS SCRIPTS] V2.0 loaded.")
