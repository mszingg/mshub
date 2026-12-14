nt.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left
    }, button)

    local switch = New("Frame", {
        Size = UDim2.local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local local_player = Players.LocalPlayer

local colors = {
    bg_dark   = Color3.fromRGB(12, 7, 18),
    bg_panel  = Color3.fromRGB(18, 11, 28),
    bg_item   = Color3.fromRGB(26, 16, 40),
    accent    = Color3.fromRGB(150, 60, 225),
    accent_hi = Color3.fromRGB(180, 90, 250),
    text      = Color3.fromRGB(230, 225, 235),
    text_dim  = Color3.fromRGB(165, 150, 185),
}

local state = {
    auto_serve = false,
    auto_dive = false,
    auto_spike = false,
    esp_ball = false,
    speed_boost = false,
    reach_mult = 1.0,
}

local callbacks = {
    auto_serve = function(v) end,
    auto_dive = function(v) end,
    auto_spike = function(v) end,
    esp_ball = function(v) end,
    speed_boost = function(v) end,
    reach_mult = function(v) end,
}

local lucide_ok, Lucide = pcall(function()
    return require(game:GetObjects("rbxassetid://15279939717")[1])
end)

local function apply_icon(image_label, icon_name, size, color)
    if not lucide_ok then return false end
    local ok, asset = pcall(Lucide.GetAsset, icon_name, size or 24)
    if not ok or not asset then return false end
    image_label.Image = asset.Url
    image_label.ImageRectOffset = asset.ImageRectOffset
    image_label.ImageRectSize = asset.ImageRectSize
    if color then image_label.ImageColor3 = color end
    return true
end

local function make_icon_label(parent, icon_name, size, color)
    local img = Instance.new("ImageLabel")
    img.Size = UDim2.new(0, size, 0, size)
    img.BackgroundTransparency = 1
    img.AnchorPoint = Vector2.new(0.5, 0.5)
    img.Position = UDim2.new(0.5, 0, 0.5, 0)
    img.ImageColor3 = color or colors.text
    img.Parent = parent
    local applied = apply_icon(img, icon_name, size, color)
    if not applied then img:Destroy() end
    return applied
end

local function make_draggable(frame, handle)
    local dragging, drag_input, drag_start, start_pos
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            drag_start = input.Position
            start_pos = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    handle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            drag_input = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == drag_input and dragging then
            local delta = input.Position - drag_start
            frame.Position = UDim2.new(start_pos.X.Scale, start_pos.X.Offset + delta.X, start_pos.Y.Scale, start_pos.Y.Offset + delta.Y)
        end
    end)
end

local screen_gui = Instance.new("ScreenGui")
screen_gui.Name = "FusionHub"
screen_gui.ResetOnSpawn = false
screen_gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local parent_ok = pcall(function() screen_gui.Parent = game:GetService("CoreGui") end)
if not parent_ok then screen_gui.Parent = local_player:WaitForChild("PlayerGui") end

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.new(0, 760, 0, 440)
main.Position = UDim2.new(0.5, -380, 0.5, -220)
main.BackgroundColor3 = colors.bg_dark
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.Parent = screen_gui

local main_corner = Instance.new("UICorner")
main_corner.CornerRadius = UDim.new(0, 10)
main_corner.Parent = main

local main_stroke = Instance.new("UIStroke")
main_stroke.Color = colors.accent
main_stroke.Thickness = 1.2
main_stroke.Transparency = 0.5
main_stroke.Parent = main

local title_bar = Instance.new("Frame")
title_bar.Name = "TitleBar"
title_bar.Size = UDim2.new(1, 0, 0, 56)
title_bar.BackgroundColor3 = colors.bg_panel
title_bar.BorderSizePixel = 0
title_bar.Parent = main

local title_corner = Instance.new("UICorner")
title_corner.CornerRadius = UDim.new(0, 10)
title_corner.Parent = title_bar

local title_fix = Instance.new("Frame")
title_fix.Size = UDim2.new(1, 0, 0, 10)
title_fix.Position = UDim2.new(0, 0, 1, -10)
title_fix.BackgroundColor3 = colors.bg_panel
title_fix.BorderSizePixel = 0
title_fix.Parent = title_bar

local logo = Instance.new("Frame")
logo.Size = UDim2.new(0, 36, 0, 36)
logo.Position = UDim2.new(0, 12, 0.5, -18)
logo.BackgroundColor3 = colors.accent
logo.Parent = title_bar

local logo_corner = Instance.new("UICorner")
logo_corner.CornerRadius = UDim.new(0, 8)
logo_corner.Parent = logo

make_icon_label(logo, "volleyball", 22, colors.text)

local title_label = Instance.new("TextLabel")
title_label.Size = UDim2.new(0, 220, 0, 20)
title_label.Position = UDim2.new(0, 58, 0, 10)
title_label.BackgroundTransparency = 1
title_label.Text = "FUSION HUB"
title_label.TextColor3 = colors.text
title_label.Font = Enum.Font.GothamBold
title_label.TextSize = 17
title_label.TextXAlignment = Enum.TextXAlignment.Left
title_label.Parent = title_bar

local sub_label = Instance.new("TextLabel")
sub_label.Size = UDim2.new(0, 220, 0, 16)
sub_label.Position = UDim2.new(0, 58, 0, 30)
sub_label.BackgroundTransparency = 1
sub_label.Text = "Volleyball Legends"
sub_label.TextColor3 = colors.text_dim
sub_label.Font = Enum.Font.Gotham
sub_label.TextSize = 12
sub_label.TextXAlignment = Enum.TextXAlignment.Left
sub_label.Parent = title_bar

local status_bar = Instance.new("Frame")
status_bar.Size = UDim2.new(0, 300, 0, 28)
status_bar.Position = UDim2.new(0.5, -150, 0, 14)
status_bar.BackgroundColor3 = colors.bg_item
status_bar.BorderSizePixel = 0
status_bar.Parent = title_bar

local status_corner = Instance.new("UICorner")
status_corner.CornerRadius = UDim.new(0, 6)
status_corner.Parent = status_bar

local status_text = Instance.new("TextLabel")
status_text.Size = UDim2.new(1, -16, 1, 0)
status_text.Position = UDim2.new(0, 8, 0, 0)
status_text.BackgroundTransparency = 1
status_text.Text = "status: ocioso"
status_text.TextColor3 = colors.text_dim
status_text.Font = Enum.Font.Code
status_text.TextSize = 12
status_text.TextXAlignment = Enum.TextXAlignment.Left
status_text.Parent = status_bar

local close_btn = Instance.new("TextButton")
close_btn.Size = UDim2.new(0, 28, 0, 28)
close_btn.Position = UDim2.new(1, -40, 0.5, -14)
close_btn.BackgroundColor3 = colors.bg_item
close_btn.Text = "✕"
close_btn.TextColor3 = colors.text
close_btn.Font = Enum.Font.GothamBold
close_btn.TextSize = 14
close_btn.AutoButtonColor = false
close_btn.Parent = title_bar

local close_corner = Instance.new("UICorner")
close_corner.CornerRadius = UDim.new(0, 6)
close_corner.Parent = close_btn

if make_icon_label(close_btn, "x", 14, colors.text) then close_btn.Text = "" end

local min_btn = Instance.new("TextButton")
min_btn.Size = UDim2.new(0, 28, 0, 28)
min_btn.Position = UDim2.new(1, -74, 0.5, -14)
min_btn.BackgroundColor3 = colors.bg_item
min_btn.Text = "—"
min_btn.TextColor3 = colors.text
min_btn.Font = Enum.Font.GothamBold
min_btn.TextSize = 14
min_btn.AutoButtonColor = false
min_btn.Parent = title_bar

local min_corner = Instance.new("UICorner")
min_corner.CornerRadius = UDim.new(0, 6)
min_corner.Parent = min_btn

if make_icon_label(min_btn, "minus", 14, colors.text) then min_btn.Text = "" end

make_draggable(main, title_bar)

local body_open = true
local function set_body_visible(open)
    body_open = open
    main.Size = open and UDim2.new(0, 760, 0, 440) or UDim2.new(0, 760, 0, 56)
end
min_btn.MouseButton1Click:Connect(function() set_body_visible(not body_open) end)
close_btn.MouseButton1Click:Connect(function() screen_gui.Enabled = false end)

local sidebar = Instance.new("Frame")
sidebar.Name = "Sidebar"
sidebar.Size = UDim2.new(0, 56, 1, -56)
sidebar.Position = UDim2.new(0, 0, 0, 56)
sidebar.BackgroundColor3 = colors.bg_panel
sidebar.BorderSizePixel = 0
sidebar.Parent = main

local sidebar_list = Instance.new("UIListLayout")
sidebar_list.Padding = UDim.new(0, 8)
sidebar_list.HorizontalAlignment = Enum.HorizontalAlignment.Center
sidebar_list.Parent = sidebar

local sidebar_pad = Instance.new("UIPadding")
sidebar_pad.PaddingTop = UDim.new(0, 14)
sidebar_pad.Parent = sidebar

local content = Instance.new("Frame")
content.Name = "Content"
content.Size = UDim2.new(0, 420, 1, -56)
content.Position = UDim2.new(0, 56, 0, 56)
content.BackgroundColor3 = colors.bg_dark
content.BorderSizePixel = 0
content.Parent = main

local content_list = Instance.new("UIListLayout")
content_list.Padding = UDim.new(0, 8)
content_list.Parent = content

local content_pad = Instance.new("UIPadding")
content_pad.PaddingTop = UDim.new(0, 14)
content_pad.PaddingLeft = UDim.new(0, 14)
content_pad.PaddingRight = UDim.new(0, 14)
content_pad.Parent = content

local viewport_frame = Instance.new("Frame")
viewport_frame.Size = UDim2.new(0, 284, 1, -56)
viewport_frame.Position = UDim2.new(1, -284, 0, 56)
viewport_frame.BackgroundColor3 = colors.bg_panel
viewport_frame.BorderSizePixel = 0
viewport_frame.Parent = main

local viewport = Instance.new("ViewportFrame")
viewport.Size = UDim2.new(1, -20, 1, -20)
viewport.Position = UDim2.new(0, 10, 0, 10)
viewport.BackgroundColor3 = colors.bg_dark
viewport.BorderSizePixel = 0
viewport.Parent = viewport_frame

local vp_corner = Instance.new("UICorner")
vp_corner.CornerRadius = UDim.new(0, 8)
vp_corner.Parent = viewport

local vp_camera = Instance.new("Camera")
viewport.CurrentCamera = vp_camera
vp_camera.Parent = viewport

local preview_model
local function refresh_preview_model()
    if preview_model then preview_model:Destroy() end
    local char = local_player.Character
    if not char then return end
    preview_model = char:Clone()
    preview_model.Parent = viewport
    for _, inst in ipairs(preview_model:GetDescendants()) do
        if inst:IsA("Script") or inst:IsA("LocalScript") then inst:Destroy() end
    end
    local hum = preview_model:FindFirstChildOfClass("Humanoid")
    if hum then hum:ChangeState(Enum.HumanoidStateType.Physics) end
end
refresh_preview_model()
local_player.CharacterAdded:Connect(function() task.wait(1) refresh_preview_model() end)

local orbit_angle = 0
RunService.RenderStepped:Connect(function(dt)
    if not preview_model or not preview_model.Parent then return end
    local root = preview_model:FindFirstChild("HumanoidRootPart") or preview_model:FindFirstChild("Torso")
    if not root then return end
    orbit_angle += dt * 0.4
    local radius, height = 7, 2
    local target = root.Position + Vector3.new(0, 1, 0)
    local cam_pos = target + Vector3.new(math.cos(orbit_angle) * radius, height, math.sin(orbit_angle) * radius)
    vp_camera.CFrame = CFrame.new(cam_pos, target)
end)

local tabs = {}
local tab_order = { "scripts", "movimento", "config", "ajustes", "loja" }
local tab_icons = { scripts = "📜", movimento = "🖱", config = "⚙", ajustes = "🛠", loja = "🛒" }
local tab_lucide = { scripts = "scroll-text", movimento = "mouse-pointer-2", config = "settings", ajustes = "wrench", loja = "shopping-cart" }
local tab_names = { scripts = "Scripts", movimento = "Movimento", config = "Configurações", ajustes = "Ajustes", loja = "Loja" }

local active_tab = "scripts"
local function set_active_tab(key)
    active_tab = key
    for k, t in pairs(tabs) do
        t.content.Visible = (k == key)
        t.button.BackgroundColor3 = (k == key) and colors.accent or colors.bg_item
        if t.icon then t.icon.ImageColor3 = (k == key) and colors.text or colors.text_dim end
    end
end

for i, key in ipairs(tab_order) do
    local btn = Instance.new("TextButton")
    btn.Name = key .. "_btn"
    btn.Size = UDim2.new(0, 36, 0, 36)
    btn.BackgroundColor3 = colors.bg_item
    btn.Text = tab_icons[key]
    btn.TextColor3 = colors.text
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 16
    btn.AutoButtonColor = false
    btn.LayoutOrder = i
    btn.Parent = sidebar

    local btn_corner = Instance.new("UICorner")
    btn_corner.CornerRadius = UDim.new(0, 8)
    btn_corner.Parent = btn

    local icon_img = Instance.new("ImageLabel")
    icon_img.Size = UDim2.new(0, 18, 0, 18)
    icon_img.AnchorPoint = Vector2.new(0.5, 0.5)
    icon_img.Position = UDim2.new(0.5, 0, 0.5, 0)
    icon_img.BackgroundTransparency = 1
    icon_img.ImageColor3 = colors.text_dim
    icon_img.Parent = btn
    local icon_set = apply_icon(icon_img, tab_lucide[key], 18)
    if icon_set then btn.Text = "" else icon_img:Destroy() icon_img = nil end

    local tab_content = Instance.new("ScrollingFrame")
    tab_content.Name = key .. "_content"
    tab_content.Size = UDim2.new(1, 0, 1, 0)
    tab_content.BackgroundTransparency = 1
    tab_content.BorderSizePixel = 0
    tab_content.ScrollBarThickness = 4
    tab_content.ScrollBarImageColor3 = colors.accent
    tab_content.CanvasSize = UDim2.new(0, 0, 0, 0)
    tab_content.AutomaticCanvasSize = Enum.AutomaticSize.Y
    tab_content.Visible = false
    tab_content.Parent = content

    local inner_list = Instance.new("UIListLayout")
    inner_list.Padding = UDim.new(0, 8)
    inner_list.Parent = tab_content

    local header = Instance.new("TextLabel")
    header.Size = UDim2.new(1, 0, 0, 24)
    header.BackgroundTransparency = 1
    header.Text = tab_names[key]
    header.TextColor3 = colors.accent_hi
    header.Font = Enum.Font.GothamBold
    header.TextSize = 15
    header.TextXAlignment = Enum.TextXAlignment.Left
    header.LayoutOrder = 0
    header.Parent = tab_content

    tabs[key] = { button = btn, content = tab_content, icon = icon_img }
    btn.MouseButton1Click:Connect(function() set_active_tab(key) end)
end

local function make_toggle(parent, label_text, key, order)
    local row = Instance.new("Frame")
    row.Name = key
    row.Size = UDim2.new(1, 0, 0, 32)
    row.BackgroundColor3 = colors.bg_item
    row.BorderSizePixel = 0
    row.LayoutOrder = order
    row.Parent = parent

    local row_corner = Instance.new("UICorner")
    row_corner.CornerRadius = UDim.new(0, 6)
    row_corner.Parent = row

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -52, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = label_text
    label.TextColor3 = colors.text
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    local switch = Instance.new("TextButton")
    switch.Size = UDim2.new(0, 36, 0, 18)
    switch.Position = UDim2.new(1, -46, 0.5, -9)
    switch.BackgroundColor3 = Color3.fromRGB(60, 50, 70)
    switch.Text = ""
    switch.AutoButtonColor = false
    switch.Parent = row

    local switch_corner = Instance.new("UICorner")
    switch_corner.CornerRadius = UDim.new(1, 0)
    switch_corner.Parent = switch

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.Position = UDim2.new(0, 2, 0.5, -7)
    knob.BackgroundColor3 = Color3.fromRGB(230, 225, 235)
    knob.Parent = switch

    local knob_corner = Instance.new("UICorner")
    knob_corner.CornerRadius = UDim.new(1, 0)
    knob_corner.Parent = knob

    switch.MouseButton1Click:Connect(function()
        state[key] = not state[key]
        local on = state[key]
        TweenService:Create(switch, TweenInfo.new(0.15), { BackgroundColor3 = on and colors.accent or Color3.fromRGB(60, 50, 70) }):Play()
        TweenService:Create(knob, TweenInfo.new(0.15), { Position = on and UDim2.new(0, 20, 0.5, -7) or UDim2.new(0, 2, 0.5, -7) }):Play()
        callbacks[key](on)
    end)

    return row
end

local function make_slider(parent, label_text, key, min_v, max_v, order)
    local row = Instance.new("Frame")
    row.Name = key
    row.Size = UDim2.new(1, 0, 0, 44)
    row.BackgroundColor3 = colors.bg_item
    row.BorderSizePixel = 0
    row.LayoutOrder = order
    row.Parent = parent

    local row_corner = Instance.new("UICorner")
    row_corner.CornerRadius = UDim.new(0, 6)
    row_corner.Parent = row

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -20, 0, 18)
    label.Position = UDim2.new(0, 10, 0, 2)
    label.BackgroundTransparency = 1
    label.Text = label_text .. ": " .. string.format("%.2f", state[key])
    label.TextColor3 = colors.text
    label.Font = Enum.Font.Gotham
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -20, 0, 6)
    bar.Position = UDim2.new(0, 10, 0, 26)
    bar.BackgroundColor3 = Color3.fromRGB(45, 35, 55)
    bar.Parent = row

    local bar_corner = Instance.new("UICorner")
    bar_corner.CornerRadius = UDim.new(1, 0)
    bar_corner.Parent = bar

    local fill = Instance.new("Frame")
    local pct0 = (state[key] - min_v) / (max_v - min_v)
    fill.Size = UDim2.new(pct0, 0, 1, 0)
    fill.BackgroundColor3 = colors.accent
    fill.Parent = bar

    local fill_corner = Instance.new("UICorner")
    fill_corner.CornerRadius = UDim.new(1, 0)
    fill_corner.Parent = fill

    local dragging_slider = false
    local function update_from_x(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        fill.Size = UDim2.new(rel, 0, 1, 0)
        local v = min_v + rel * (max_v - min_v)
        state[key] = v
        label.Text = label_text .. ": " .. string.format("%.2f", v)
        callbacks[key](v)
    end

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging_slider = true
            update_from_x(input.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging_slider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            update_from_x(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging_slider = false
        end
    end)

    return row
end

make_toggle(tabs.scripts.content, "Auto Serve", "auto_serve", 1)
make_toggle(tabs.scripts.content, "Auto Dive", "auto_dive", 2)
make_toggle(tabs.scripts.content, "Auto Spike", "auto_spike", 3)
make_toggle(tabs.scripts.content, "ESP Bola", "esp_ball", 4)
make_toggle(tabs.movimento.content, "Speed Boost", "speed_boost", 1)
make_slider(tabs.movimento.content, "Reach Multiplier", "reach_mult", 1.0, 3.0, 2)

set_active_tab("scripts")

UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        screen_gui.Enabled = not screen_gui.Enabled
    end
end)

return state, callbacks(35, 19),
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
