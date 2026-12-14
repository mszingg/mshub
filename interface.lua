-- lua, interface, client, target: Volleyball Legends (Fusion Hub)
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local local_player = Players.LocalPlayer

local C = {
    bg      = Color3.fromRGB(11, 8, 16),
    panel   = Color3.fromRGB(18, 12, 26),
    item    = Color3.fromRGB(26, 18, 38),
    item2   = Color3.fromRGB(34, 24, 50),
    accent  = Color3.fromRGB(150, 60, 225),
    accent2 = Color3.fromRGB(190, 110, 255),
    text    = Color3.fromRGB(232, 226, 238),
    dim     = Color3.fromRGB(160, 148, 180),
    danger  = Color3.fromRGB(235, 75, 95),
    ok      = Color3.fromRGB(95, 220, 145),
}

local state = {
    hitbox_enabled = false,
    hitbox_size = 6,
    auto_serve = false,
    auto_spike = false,
    auto_dive = false,
    hit_range = 12,
    auto_spin = false,
    spin_pool = "Lucky Style",
    spin_target = "Kumo",
    auto_rollback = false,
    rollback_at = 0,
    spin_delay = 0.8,
    max_spins = 0,
    esp_players = false,
    esp_ball = false,
    esp_crates = false,
    esp_distance = true,
    auto_redeem = false,
    anti_afk = false,
    auto_rejoin = false,
}

local callbacks = {}
for k in pairs(state) do callbacks[k] = function() end end
callbacks.rollback_now = function() end
callbacks.rejoin_now = function() end

local lucide_ok, Lucide = pcall(function()
    return loadstring(game:HttpGet("https://github.com/latte-soft/lucide-roblox/releases/download/0.1.3/lucide-roblox.luau"))()
end)

local function apply_icon(img, icon_name, size, color)
    if not lucide_ok or not Lucide then return false end
    local ok, asset = pcall(Lucide.GetAsset, icon_name, size or 20)
    if not ok or not asset then return false end
    img.Image = asset.Url
    img.ImageRectOffset = asset.ImageRectOffset
    img.ImageRectSize = asset.ImageRectSize
    if color then img.ImageColor3 = color end
    return true
end

local function make_icon_label(parent, icon_name, size, color)
    local img = Instance.new("ImageLabel")
    img.Size = UDim2.new(0, size, 0, size)
    img.BackgroundTransparency = 1
    img.AnchorPoint = Vector2.new(0.5, 0.5)
    img.Position = UDim2.new(0.5, 0, 0.5, 0)
    img.ImageColor3 = color or C.text
    img.Parent = parent
    if not apply_icon(img, icon_name, size, color) then
        img:Destroy()
        return false
    end
    return true
end

local function corner(inst, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r)
    c.Parent = inst
    return c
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
screen_gui.IgnoreGuiInset = true
local ok_parent = pcall(function() screen_gui.Parent = game:GetService("CoreGui") end)
if not ok_parent then screen_gui.Parent = local_player:WaitForChild("PlayerGui") end

local main = Instance.new("Frame")
main.Name = "Main"
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.Size = UDim2.new(0.94, 0, 0.82, 0)
main.Position = UDim2.new(0.5, 0, 0.5, 0)
main.BackgroundColor3 = C.bg
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.Parent = screen_gui

local main_constraint = Instance.new("UISizeConstraint")
main_constraint.MinSize = Vector2.new(340, 280)
main_constraint.MaxSize = Vector2.new(960, 560)
main_constraint.Parent = main
corner(main, 10)

local main_stroke = Instance.new("UIStroke")
main_stroke.Color = C.accent
main_stroke.Thickness = 1.2
main_stroke.Transparency = 0.55
main_stroke.Parent = main

local title_bar = Instance.new("Frame")
title_bar.Size = UDim2.new(1, 0, 0, 56)
title_bar.BackgroundColor3 = C.panel
title_bar.BorderSizePixel = 0
title_bar.Parent = main
corner(title_bar, 10)

local title_fix = Instance.new("Frame")
title_fix.Size = UDim2.new(1, 0, 0, 10)
title_fix.Position = UDim2.new(0, 0, 1, -10)
title_fix.BackgroundColor3 = C.panel
title_fix.BorderSizePixel = 0
title_fix.Parent = title_bar

local logo = Instance.new("Frame")
logo.Size = UDim2.new(0, 36, 0, 36)
logo.Position = UDim2.new(0, 12, 0.5, -18)
logo.BackgroundColor3 = C.accent
logo.Parent = title_bar
corner(logo, 8)
if not make_icon_label(logo, "volleyball", 22, C.text) then
    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1, 0, 1, 0)
    t.BackgroundTransparency = 1
    t.Text = "V"
    t.TextColor3 = C.text
    t.Font = Enum.Font.GothamBold
    t.TextSize = 18
    t.Parent = logo
end

local title_label = Instance.new("TextLabel")
title_label.Size = UDim2.new(0, 220, 0, 20)
title_label.Position = UDim2.new(0, 58, 0, 10)
title_label.BackgroundTransparency = 1
title_label.Text = "FUSION HUB"
title_label.TextColor3 = C.text
title_label.Font = Enum.Font.GothamBold
title_label.TextSize = 17
title_label.TextXAlignment = Enum.TextXAlignment.Left
title_label.Parent = title_bar

local sub_label = Instance.new("TextLabel")
sub_label.Size = UDim2.new(0, 220, 0, 16)
sub_label.Position = UDim2.new(0, 58, 0, 30)
sub_label.BackgroundTransparency = 1
sub_label.Text = "Volleyball Legends"
sub_label.TextColor3 = C.dim
sub_label.Font = Enum.Font.Gotham
sub_label.TextSize = 12
sub_label.TextXAlignment = Enum.TextXAlignment.Left
sub_label.Parent = title_bar

local status_bar = Instance.new("Frame")
status_bar.Size = UDim2.new(0, 260, 0, 28)
status_bar.Position = UDim2.new(0.5, -130, 0, 14)
status_bar.BackgroundColor3 = C.item
status_bar.BorderSizePixel = 0
status_bar.Parent = title_bar
corner(status_bar, 6)

local status_text = Instance.new("TextLabel")
status_text.Size = UDim2.new(1, -16, 1, 0)
status_text.Position = UDim2.new(0, 8, 0, 0)
status_text.BackgroundTransparency = 1
status_text.Text = "status: ocioso"
status_text.TextColor3 = C.dim
status_text.Font = Enum.Font.Code
status_text.TextSize = 12
status_text.TextXAlignment = Enum.TextXAlignment.Left
status_text.Parent = status_bar

local close_btn = Instance.new("TextButton")
close_btn.Size = UDim2.new(0, 32, 0, 32)
close_btn.Position = UDim2.new(1, -44, 0.5, -16)
close_btn.BackgroundColor3 = C.item
close_btn.Text = "✕"
close_btn.TextColor3 = C.text
close_btn.Font = Enum.Font.GothamBold
close_btn.TextSize = 14
close_btn.AutoButtonColor = false
close_btn.Parent = title_bar
corner(close_btn, 6)
if make_icon_label(close_btn, "x", 16, C.text) then close_btn.Text = "" end

local min_btn = Instance.new("TextButton")
min_btn.Size = UDim2.new(0, 32, 0, 32)
min_btn.Position = UDim2.new(1, -80, 0.5, -16)
min_btn.BackgroundColor3 = C.item
min_btn.Text = "—"
min_btn.TextColor3 = C.text
min_btn.Font = Enum.Font.GothamBold
min_btn.TextSize = 14
min_btn.AutoButtonColor = false
min_btn.Parent = title_bar
corner(min_btn, 6)
if make_icon_label(min_btn, "minus", 16, C.text) then min_btn.Text = "" end

make_draggable(main, title_bar)

local full_size = UDim2.new(0.94, 0, 0.82, 0)
local collapsed_size = UDim2.new(0.94, 0, 0, 56)
local body_open = true
min_btn.MouseButton1Click:Connect(function()
    body_open = not body_open
    main.Size = body_open and full_size or collapsed_size
end)
close_btn.MouseButton1Click:Connect(function() screen_gui.Enabled = false end)

local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 66, 1, -56)
sidebar.Position = UDim2.new(0, 0, 0, 56)
sidebar.BackgroundColor3 = C.panel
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
content.Size = UDim2.new(1, -66, 1, -56)
content.Position = UDim2.new(0, 66, 0, 56)
content.BackgroundColor3 = C.bg
content.BorderSizePixel = 0
content.Parent = main

local tabs = {}
local tab_order = { "combat", "spin", "esp", "misc" }
local tab_icon = { combat = "swords", spin = "dices", esp = "eye", misc = "wrench" }
local tab_emoji = { combat = "⚔", spin = "🎲", esp = "👁", misc = "🔧" }
local tab_name = { combat = "Combat", spin = "Spin", esp = "ESP", misc = "Misc" }

local active_tab = "combat"
local function set_active_tab(key)
    active_tab = key
    for k, t in pairs(tabs) do
        t.content.Visible = (k == key)
        t.button.BackgroundColor3 = (k == key) and C.accent or C.item
        if t.icon then t.icon.ImageColor3 = (k == key) and C.text or C.dim end
    end
end

for i, key in ipairs(tab_order) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 46, 0, 46)
    btn.BackgroundColor3 = C.item
    btn.Text = tab_emoji[key]
    btn.TextColor3 = C.text
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 16
    btn.AutoButtonColor = false
    btn.LayoutOrder = i
    btn.Parent = sidebar
    corner(btn, 8)

    local icon_img = Instance.new("ImageLabel")
    icon_img.Size = UDim2.new(0, 22, 0, 22)
    icon_img.AnchorPoint = Vector2.new(0.5, 0.5)
    icon_img.Position = UDim2.new(0.5, 0, 0.5, 0)
    icon_img.BackgroundTransparency = 1
    icon_img.ImageColor3 = C.dim
    icon_img.Parent = btn
    if apply_icon(icon_img, tab_icon[key], 22) then btn.Text = "" else icon_img:Destroy() icon_img = nil end

    local tab_content = Instance.new("ScrollingFrame")
    tab_content.Size = UDim2.new(1, 0, 1, 0)
    tab_content.BackgroundTransparency = 1
    tab_content.BorderSizePixel = 0
    tab_content.ScrollBarThickness = 4
    tab_content.ScrollBarImageColor3 = C.accent
    tab_content.CanvasSize = UDim2.new(0, 0, 0, 0)
    tab_content.AutomaticCanvasSize = Enum.AutomaticSize.Y
    tab_content.Visible = false
    tab_content.Parent = content

    local inner_list = Instance.new("UIListLayout")
    inner_list.Padding = UDim.new(0, 8)
    inner_list.Parent = tab_content

    local inner_pad = Instance.new("UIPadding")
    inner_pad.PaddingTop = UDim.new(0, 14)
    inner_pad.PaddingLeft = UDim.new(0, 14)
    inner_pad.PaddingRight = UDim.new(0, 14)
    inner_pad.PaddingBottom = UDim.new(0, 14)
    inner_pad.Parent = tab_content

    local header = Instance.new("TextLabel")
    header.Size = UDim2.new(1, 0, 0, 22)
    header.BackgroundTransparency = 1
    header.Text = tab_name[key]
    header.TextColor3 = C.accent2
    header.Font = Enum.Font.GothamBold
    header.TextSize = 15
    header.TextXAlignment = Enum.TextXAlignment.Left
    header.LayoutOrder = 0
    header.Parent = tab_content

    tabs[key] = { button = btn, content = tab_content, icon = icon_img }
    btn.MouseButton1Click:Connect(function() set_active_tab(key) end)
end

local function make_section(parent, text, order)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 0, 18)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = C.dim
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.LayoutOrder = order
    lbl.Parent = parent
    return lbl
end

local function make_toggle(parent, label_text, key, order)
    local row = Instance.new("Frame")
    row.Name = key
    row.Size = UDim2.new(1, 0, 0, 32)
    row.BackgroundColor3 = C.item
    row.BorderSizePixel = 0
    row.LayoutOrder = order
    row.Parent = parent
    corner(row, 6)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -56, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = label_text
    label.TextColor3 = C.text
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
    corner(switch, 999)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.Position = UDim2.new(0, 2, 0.5, -7)
    knob.BackgroundColor3 = C.text
    knob.Parent = switch
    corner(knob, 999)

    local function sync()
        local on = state[key]
        switch.BackgroundColor3 = on and C.accent or Color3.fromRGB(60, 50, 70)
        knob.Position = on and UDim2.new(0, 20, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
    end
    sync()

    switch.MouseButton1Click:Connect(function()
        state[key] = not state[key]
        local on = state[key]
        TweenService:Create(switch, TweenInfo.new(0.15), { BackgroundColor3 = on and C.accent or Color3.fromRGB(60, 50, 70) }):Play()
        TweenService:Create(knob, TweenInfo.new(0.15), { Position = on and UDim2.new(0, 20, 0.5, -7) or UDim2.new(0, 2, 0.5, -7) }):Play()
        callbacks[key](on)
    end)

    row.set_external = function(on)
        state[key] = on
        sync()
    end
    return row
end

local function make_slider(parent, label_text, key, min_v, max_v, order, integer)
    local row = Instance.new("Frame")
    row.Name = key
    row.Size = UDim2.new(1, 0, 0, 44)
    row.BackgroundColor3 = C.item
    row.BorderSizePixel = 0
    row.LayoutOrder = order
    row.Parent = parent
    corner(row, 6)

    local function fmt(v)
        if integer then return tostring(math.floor(v + 0.5)) end
        return string.format("%.2f", v)
    end

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -20, 0, 18)
    label.Position = UDim2.new(0, 10, 0, 2)
    label.BackgroundTransparency = 1
    label.Text = label_text .. ": " .. fmt(state[key])
    label.TextColor3 = C.text
    label.Font = Enum.Font.Gotham
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -20, 0, 6)
    bar.Position = UDim2.new(0, 10, 0, 28)
    bar.BackgroundColor3 = Color3.fromRGB(45, 35, 55)
    bar.Parent = row
    corner(bar, 999)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((state[key] - min_v) / (max_v - min_v), 0, 1, 0)
    fill.BackgroundColor3 = C.accent
    fill.Parent = bar
    corner(fill, 999)

    local dragging = false
    local function update(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        fill.Size = UDim2.new(rel, 0, 1, 0)
        local v = min_v + rel * (max_v - min_v)
        if integer then v = math.floor(v + 0.5) end
        state[key] = v
        label.Text = label_text .. ": " .. fmt(v)
        callbacks[key](v)
    end

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            update(input.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            update(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    return row
end

local open_popup = nil
local function close_popup()
    if open_popup then open_popup:Destroy() open_popup = nil end
end

local function make_dropdown(parent, label_text, key, options, order)
    local row = Instance.new("Frame")
    row.Name = key
    row.Size = UDim2.new(1, 0, 0, 34)
    row.BackgroundColor3 = C.item
    row.BorderSizePixel = 0
    row.LayoutOrder = order
    row.Parent = parent
    corner(row, 6)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0, 120, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = label_text
    label.TextColor3 = C.dim
    label.Font = Enum.Font.Gotham
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    local value = Instance.new("TextButton")
    value.Size = UDim2.new(1, -140, 1, -6)
    value.Position = UDim2.new(0, 130, 0, 3)
    value.BackgroundColor3 = C.item2
    value.Text = tostring(state[key])
    value.TextColor3 = C.text
    value.Font = Enum.Font.GothamBold
    value.TextSize = 12
    value.AutoButtonColor = false
    value.Parent = row
    corner(value, 5)

    local arrow = Instance.new("TextLabel")
    arrow.Size = UDim2.new(0, 20, 1, 0)
    arrow.Position = UDim2.new(1, -22, 0, 0)
    arrow.BackgroundTransparency = 1
    arrow.Text = "▾"
    arrow.TextColor3 = C.dim
    arrow.TextSize = 12
    arrow.Parent = row

    local current_options = options

    local function build_popup()
        close_popup()
        local popup = Instance.new("Frame")
        popup.Size = UDim2.new(0, 220, 0, math.min(#current_options * 26 + 10, 210))
        local pos = value.AbsolutePosition
        popup.Position = UDim2.new(0, pos.X, 0, pos.Y + 36)
        popup.BackgroundColor3 = C.panel
        popup.BorderSizePixel = 0
        popup.ZIndex = 50
        popup.Parent = screen_gui
        corner(popup, 8)

        local stroke = Instance.new("UIStroke")
        stroke.Color = C.accent
        stroke.Thickness = 1
        stroke.Transparency = 0.4
        stroke.Parent = popup

        local bg_close = Instance.new("TextButton")
        bg_close.Size = UDim2.new(0, 0, 0, 0)
        bg_close.BackgroundTransparency = 1
        bg_close.Text = ""
        bg_close.ZIndex = 49
        bg_close.Parent = screen_gui
        bg_close.MouseButton1Click:Connect(close_popup)

        local scroll = Instance.new("ScrollingFrame")
        scroll.Size = UDim2.new(1, -8, 1, -8)
        scroll.Position = UDim2.new(0, 4, 0, 4)
        scroll.BackgroundTransparency = 1
        scroll.ScrollBarThickness = 3
        scroll.ScrollBarImageColor3 = C.accent
        scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
        scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
        scroll.ZIndex = 51
        scroll.Parent = popup

        local list = Instance.new("UIListLayout")
        list.Padding = UDim.new(0, 2)
        list.Parent = scroll

        for i, opt in ipairs(current_options) do
            local item = Instance.new("TextButton")
            item.Size = UDim2.new(1, -6, 0, 24)
            item.BackgroundColor3 = (opt == state[key]) and C.accent or C.item2
            item.Text = opt
            item.TextColor3 = C.text
            item.Font = Enum.Font.Gotham
            item.TextSize = 12
            item.AutoButtonColor = false
            item.LayoutOrder = i
            item.ZIndex = 52
            item.Parent = scroll
            corner(item, 4)
            item.MouseButton1Click:Connect(function()
                state[key] = opt
                value.Text = opt
                close_popup()
                    
