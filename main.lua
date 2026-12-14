--[[
    Fusion Hub — single-file build
    Volleyball Legends
    Load: loadstring(game:HttpGet("https://raw.githubusercontent.com/mszingg/mshub/main/main.lua", true))()
]]

-- ============================================================
-- INTERFACE
-- ============================================================
local state, callbacks, tabs, set_status, force_toggle_off = (function()
    local Players = game:GetService("Players")
    local UserInputService = game:GetService("UserInputService")
    local local_player = Players.LocalPlayer

    local C = {
        bg = Color3.fromRGB(11, 8, 16),
        panel = Color3.fromRGB(18, 12, 26),
        item = Color3.fromRGB(26, 18, 38),
        item2 = Color3.fromRGB(34, 24, 50),
        accent = Color3.fromRGB(150, 60, 225),
        accent2 = Color3.fromRGB(190, 110, 255),
        text = Color3.fromRGB(232, 226, 238),
        dim = Color3.fromRGB(160, 148, 180),
        danger = Color3.fromRGB(235, 75, 95),
    }

    local state = {
        hitbox_enabled = false, hitbox_size = 6,
        auto_serve = false, auto_spike = false, auto_dive = false, hit_range = 12,
        auto_spin = false, spin_pool = "Lucky Style", spin_target = "Kumo",
        auto_rollback = false, rollback_at = 0, spin_delay = 0.8, max_spins = 0,
        esp_players = false, esp_ball = false, esp_crates = false, esp_distance = true,
        auto_redeem = false, anti_afk = false, auto_rejoin = false,
    }

    local callbacks = {}
    for k in pairs(state) do callbacks[k] = function() end end
    callbacks.rollback_now = function() end
    callbacks.rejoin_now = function() end

    local lucide_ok, Lucide = pcall(function()
        local src = game:HttpGet("https://github.com/latte-soft/lucide-roblox/releases/download/0.1.3/lucide-roblox.luau", true)
        return loadstring(src)()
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
                    if input.UserInputState == Enum.UserInputState.End then
                        dragging = false
                    end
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
    if not ok_parent then
        screen_gui.Parent = local_player:WaitForChild("PlayerGui")
    end

    local main = Instance.new("Frame")
    main.Name = "Main"
    main.AnchorPoint = Vector2.new(0.5, 0.5)
    main.Size = UDim2.new(0.94, 0, 0.82, 0)
    main.Position = UDim2.new(0.5, 0, 0.5, 0)
    main.BackgroundColor3 = C.bg
    main.BorderSizePixel = 0
    main.ClipsDescendants = true
    main.Parent = screen_gui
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

    local title_label = Instance.new("TextLabel")
    title_label.Size = UDim2.new(0, 220, 0, 22)
    title_label.Position = UDim2.new(0, 14, 0, 10)
    title_label.BackgroundTransparency = 1
    title_label.Text = "FUSION HUB"
    title_label.TextColor3 = C.text
    title_label.Font = Enum.Font.GothamBold
    title_label.TextSize = 16
    title_label.TextXAlignment = Enum.TextXAlignment.Left
    title_label.Parent = title_bar

    local status_text = Instance.new("TextLabel")
    status_text.Size = UDim2.new(1, -100, 0, 16)
    status_text.Position = UDim2.new(0, 14, 0, 32)
    status_text.BackgroundTransparency = 1
    status_text.Text = "status: ocioso"
    status_text.TextColor3 = C.dim
    status_text.Font = Enum.Font.Code
    status_text.TextSize = 12
    status_text.TextXAlignment = Enum.TextXAlignment.Left
    status_text.Parent = title_bar

    local close_btn = Instance.new("TextButton")
    close_btn.Size = UDim2.new(0, 32, 0, 32)
    close_btn.Position = UDim2.new(1, -44, 0.5, -16)
    close_btn.BackgroundColor3 = C.item
    close_btn.Text = "X"
    close_btn.TextColor3 = C.text
    close_btn.Font = Enum.Font.GothamBold
    close_btn.TextSize = 14
    close_btn.AutoButtonColor = false
    close_btn.Parent = title_bar
    corner(close_btn, 6)
    close_btn.MouseButton1Click:Connect(function() screen_gui.Enabled = false end)

    local min_btn = Instance.new("TextButton")
    min_btn.Size = UDim2.new(0, 32, 0, 32)
    min_btn.Position = UDim2.new(1, -80, 0.5, -16)
    min_btn.BackgroundColor3 = C.item
    min_btn.Text = "-"
    min_btn.TextColor3 = C.text
    min_btn.Font = Enum.Font.GothamBold
    min_btn.TextSize = 14
    min_btn.AutoButtonColor = false
    min_btn.Parent = title_bar
    corner(min_btn, 6)

    make_draggable(main, title_bar)

    local full_size = UDim2.new(0.94, 0, 0.82, 0)
    local collapsed_size = UDim2.new(0.94, 0, 0, 56)
    local body_open = true
    min_btn.MouseButton1Click:Connect(function()
        body_open = not body_open
        main.Size = body_open and full_size or collapsed_size
    end)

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
    local tab_emoji = { combat = "C", spin = "S", esp = "E", misc = "M" }
    local tab_name = { combat = "Combat", spin = "Spin", esp = "ESP", misc = "Misc" }

    local function set_active_tab(key)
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
        if apply_icon(icon_img, tab_icon[key], 22) then
            btn.Text = ""
        else
            icon_img:Destroy()
            icon_img = nil
        end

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
            sync()
            callbacks[key](state[key])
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
        label.Size = UDim2.new(0, 110, 1, 0)
        label.Position = UDim2.new(0, 10, 0, 0)
        label.BackgroundTransparency = 1
        label.Text = label_text
        label.TextColor3 = C.dim
        label.Font = Enum.Font.Gotham
        label.TextSize = 12
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Parent = row

        local value = Instance.new("TextButton")
        value.Size = UDim2.new(1, -120, 1, -6)
        value.Position = UDim2.new(0, 120, 0, 3)
        value.BackgroundColor3 = C.item2
        value.Text = tostring(state[key])
        value.TextColor3 = C.text
        value.Font = Enum.Font.GothamBold
        value.TextSize = 12
        value.AutoButtonColor = false
        value.Parent = row
        corner(value, 5)

        local list_frame = nil
        local current_options = options

        local function close_list()
            if list_frame then
                list_frame:Destroy()
                list_frame = nil
            end
        end

        local function open_list()
            if list_frame then return end
            local h = math.min(#current_options * 24 + 8, 180)
            list_frame = Instance.new("ScrollingFrame")
            list_frame.Size = UDim2.new(1, 0, 0, h)
            list_frame.Position = UDim2.new(0, 0, 0, 34)
            list_frame.BackgroundColor3 = C.item2
            list_frame.BorderSizePixel = 0
            list_frame.ScrollBarThickness = 3
            list_frame.ScrollBarImageColor3 = C.accent
            list_frame.CanvasSize = UDim2.new(0, 0, 0, #current_options * 24)
            list_frame.Parent = row
            corner(list_frame, 6)

            for i, opt in ipairs(current_options) do
                local item = Instance.new("TextButton")
                item.Size = UDim2.new(1, -6, 0, 22)
                item.Position = UDim2.new(0, 3, 0, 4 + (i - 1) * 24)
                item.BackgroundColor3 = (opt == state[key]) and C.accent or C.panel
                item.Text = opt
                item.TextColor3 = C.text
                item.Font = Enum.Font.Gotham
                item.TextSize = 12
                item.AutoButtonColor = false
                item.Parent = list_frame
                corner(item, 4)
                item.MouseButton1Click:Connect(function()
                    state[key] = opt
                    value.Text = opt
                    callbacks[key](opt)
                    close_list()
                end)
            end
        end

        value.MouseButton1Click:Connect(function()
            if list_frame then
                close_list()
            else
                open_list()
            end
        end)

        row.set_options = function(opts, default)
            current_options = opts
            if default then
                state[key] = default
                value.Text = default
            end
        end

        return row
    end

    local function make_button(parent, text, order, fn, color)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 0, 34)
        btn.BackgroundColor3 = color or C.item2
        btn.Text = text
        btn.TextColor3 = C.text
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 13
        btn.AutoButtonColor = false
        btn.LayoutOrder = order
        btn.Parent = parent
        corner(btn, 6)

        btn.MouseButton1Click:Connect(function()
            local ok, err = pcall(fn)
            if not ok then
                warn("[Fusion] botão " .. text .. ": " .. tostring(err))
            end
        end)
        return btn
    end

    make_section(tabs.combat.content, "HITBOX", 1)
    make_toggle(tabs.combat.content, "Hitbox Expandida", "hitbox_enabled", 2)
    make_slider(tabs.combat.content, "Tamanho Hitbox", "hitbox_size", 5, 20, 3, true)
    make_section(tabs.combat.content, "AÇÕES AUTOMÁTICAS", 4)
    make_toggle(tabs.combat.content, "Auto Serve", "auto_serve", 5)
        make_toggle(tabs.combat.content, "Auto Spike", "auto_spike", 6)
    make_toggle(tabs.combat.content, "Auto Dive", "auto_dive", 7)
    make_slider(tabs.combat.content, "Alcance de Detecção", "hit_range", 4, 30, 8, true)

    make_section(tabs.spin.content, "ROLETA", 1)
    make_dropdown(tabs.spin.content, "Pool", "spin_pool", { "Lucky Style", "Lucky Ability", "Normal Style", "Normal Ability" }, 2)
    make_dropdown(tabs.spin.content, "Personagem Alvo", "spin_target", { "Kumo" }, 3)

    local STYLES = {
        "Kishoti","Sagumi","Yachikusai","Hinto","Hakochi","Tonkura",
        "Ninyoku","Tsuchiro","Oyatsu","Imaezi",
        "Yokai","Kyoshin","Sazuroku","Kozei","Yomosuke","Uchikai","Azmei",
        "Kyamo","Okazu","Bakuri","Hirakumi",
        "Kumo","Shiro","Kisuki","Timeskip Kyamo","Kazana","Feiko","Jinko","Taichou","The Twins",
        "Timeskip Okazu","Yogan","Kijo","Timeskip Hinto","Ibara","Roketto","Mikage","Riku","Sanju","Hidari",
        "Akari","Hakka","Ronin","Mamori","Encho",
    }
    local ABILITIES = {
        "Rolling Thunder","Super Sprint","Team Spirit",
        "Boom Jump","Moonball",
        "Steel Block","Zero Gravity Set",
        "Curve Spike","Divine Strength","Redirection Jump",
        "Extra Touch","Magnetic Pull","Shield Breaker","Lead Feet",
    }

    local target_row = tabs.spin.content:FindFirstChild("spin_target")
    local function refresh_targets()
        local pool = state.spin_pool
        local list = (pool:find("Ability") and ABILITIES) or STYLES
        if target_row and target_row.set_options then
            local keep = state.spin_target
            local valid = false
            for _, v in ipairs(list) do
                if v == keep then valid = true break end
            end
            target_row.set_options(list, valid and keep or list[1])
        end
    end
    callbacks.spin_pool = refresh_targets
    refresh_targets()

    make_section(tabs.spin.content, "AUTOMAÇÃO", 4)
    make_toggle(tabs.spin.content, "Auto Spin", "auto_spin", 5)
    make_slider(tabs.spin.content, "Delay entre Spins", "spin_delay", 0.2, 3.0, 6)
    make_slider(tabs.spin.content, "Limite de Spins", "max_spins", 0, 1000, 7, true)

    make_section(tabs.spin.content, "ROLLBACK", 8)
    make_toggle(tabs.spin.content, "Auto Rollback", "auto_rollback", 9)
    make_slider(tabs.spin.content, "Rollback quando restar", "rollback_at", 0, 5, 10, true)
    make_button(tabs.spin.content, "Rollback Agora", 11, function() callbacks.rollback_now() end, C.danger)

    make_section(tabs.esp.content, "VISUAL", 1)
    make_toggle(tabs.esp.content, "ESP Jogadores", "esp_players", 2)
    make_toggle(tabs.esp.content, "ESP Bola", "esp_ball", 3)
    make_toggle(tabs.esp.content, "ESP Caixas", "esp_crates", 4)
    make_toggle(tabs.esp.content, "Mostrar Distância", "esp_distance", 5)

    make_section(tabs.misc.content, "CÓDIGOS", 1)
    make_toggle(tabs.misc.content, "Resgatar Todos os Códigos", "auto_redeem", 2)
    make_section(tabs.misc.content, "SESSÃO", 3)
    make_toggle(tabs.misc.content, "Anti-AFK", "anti_afk", 4)
    make_toggle(tabs.misc.content, "Rejoin Automático", "auto_rejoin", 5)
    make_button(tabs.misc.content, "Rejoin Agora", 6, function() callbacks.rejoin_now() end)

    set_active_tab("combat")

    local function set_status(text)
        status_text.Text = "status: " .. tostring(text)
    end

    local function force_toggle_off(key)
        state[key] = false
        for _, tab_key in ipairs(tab_order) do
            local tab = tabs[tab_key]
            local row = tab and tab.content:FindFirstChild(key)
            if row and row.set_external then
                row.set_external(false)
                return
            end
        end
    end

    return state, callbacks, tabs, set_status, force_toggle_off
end)()

-- ============================================================
-- ESP
-- ============================================================
local function esp_module(state, callbacks, tabs, set_status, force_toggle_off)
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local Workspace = game:GetService("Workspace")
    local LocalPlayer = Players.LocalPlayer

    local entries = {}
    local ball_hl, ball_bb = nil, nil
    local ball_part = nil
    local crates = {}
    local crate_patterns = { "Crate", "Box", "Bonus", "Pickup", "Reward" }

    local function remove_player(plr)
        local e = entries[plr]
        if not e then return end
        if e.hl then e.hl:Destroy() end
        if e.bb then e.bb:Destroy() end
        entries[plr] = nil
    end

    local function add_player(plr)
        if plr == LocalPlayer then return end
        if entries[plr] then remove_player(plr) end
        local char = plr.Character
        if not char then return end

        local hl = Instance.new("Highlight")
        hl.FillColor = Color3.fromRGB(150, 60, 225)
        hl.OutlineColor = Color3.fromRGB(232, 226, 238)
        hl.FillTransparency = 0.7
        hl.OutlineTransparency = 0
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Enabled = state.esp_players
        hl.Parent = char

        local head = char:FindFirstChild("Head")
        local bb = Instance.new("BillboardGui")
        bb.Size = UDim2.new(0, 150, 0, 34)
        bb.StudsOffset = Vector3.new(0, 2.3, 0)
        bb.AlwaysOnTop = true
        bb.Enabled = state.esp_players
        bb.Adornee = head or char:FindFirstChild("HumanoidRootPart")
        bb.Parent = head or char:FindFirstChild("HumanoidRootPart") or char

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.TextColor3 = Color3.fromRGB(232, 226, 238)
        label.Font = Enum.Font.GothamBold
        label.TextSize = 13
        label.TextStrokeTransparency = 0.35
        label.Text = plr.Name
        label.Parent = bb

        entries[plr] = { hl = hl, bb = bb, label = label }
    end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            if plr.Character then add_player(plr) end
            plr.CharacterAdded:Connect(function()
                task.wait(0.3)
                add_player(plr)
            end)
            plr.CharacterRemoving:Connect(function() remove_player(plr) end)
        end
    end

    Players.PlayerAdded:Connect(function(plr)
        if plr == LocalPlayer then return end
        plr.CharacterAdded:Connect(function()
            task.wait(0.3)
            add_player(plr)
        end)
        plr.CharacterRemoving:Connect(function() remove_player(plr) end)
    end)

    Players.PlayerRemoving:Connect(remove_player)

    local function is_ball(inst)
        if not (inst:IsA("BasePart") or inst:IsA("Model")) then return false end
        local n = inst.Name:lower()
        return n:find("ball") ~= nil or n:find("volley") ~= nil
    end

    local function find_ball()
        for _, inst in ipairs(Workspace:GetChildren()) do
            if is_ball(inst) then return inst end
        end
        for _, inst in ipairs(Workspace:GetDescendants()) do
            if is_ball(inst) then return inst end
        end
        return nil
    end

    local function clear_ball()
        if ball_hl then ball_hl:Destroy() ball_hl = nil end
        if ball_bb then ball_bb:Destroy() ball_bb = nil end
        ball_part = nil
    end

    local function attach_ball(inst)
        if not inst or ball_part == inst then return end
        clear_ball()
        ball_part = inst

        ball_hl = Instance.new("Highlight")
        ball_hl.Adornee = inst
        ball_hl.FillColor = Color3.fromRGB(0, 200, 255)
        ball_hl.FillTransparency = 0.35
        ball_hl.OutlineColor = Color3.fromRGB(255, 255, 255)
        ball_hl.OutlineTransparency = 0
        ball_hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        ball_hl.Enabled = state.esp_ball
        ball_hl.Parent = inst

        ball_bb = Instance.new("BillboardGui")
        ball_bb.Adornee = inst
        ball_bb.Size = UDim2.new(0, 90, 0, 22)
        ball_bb.StudsOffset = Vector3.new(0, 2.5, 0)
        ball_bb.AlwaysOnTop = true
        ball_bb.Enabled = state.esp_ball
        ball_bb.Parent = inst

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.Text = "BOLA"
        label.TextColor3 = Color3.fromRGB(0, 200, 255)
        label.Font = Enum.Font.GothamBold
        label.TextSize = 12
        label.TextStrokeTransparency = 0
        label.Parent = ball_bb
    end

    local function matches_crate(inst)
        for _, p in ipairs(crate_patterns) do
            if inst.Name:find(p, 1, true) then return true end
        end
        return false
    end

    local function add_crate(inst)
        if crates[inst] then return end
        if #crate_patterns == 0 then return end
        local count = 0
        for _ in pairs(crates) do count = count + 1 end
        if count >= 250 then return end

        local hl = Instance.new("Highlight")
        hl.FillColor = Color3.fromRGB(255, 200, 60)
        hl.OutlineColor = Color3.fromRGB(255, 225, 130)
        hl.FillTransparency = 0.55
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Enabled = state.esp_crates
        hl.Parent = inst
        crates[inst] = hl
    end

    local function scan_crates()
        for _, inst in ipairs(Workspace:GetDescendants()) do
            if (inst:IsA("BasePart") or inst:IsA("Model")) and matches_crate(inst) then
                add_crate(inst)
            end
        end
    end

    Workspace.DescendantAdded:Connect(function(inst)
        if state.esp_crates and (inst:IsA("BasePart") or inst:IsA("Model")) and matches_crate(inst) then
            task.defer(add_crate, inst)
        end
        if state.esp_ball and is_ball(inst) and not (ball_part and ball_part.Parent) then
            task.defer(attach_ball, inst)
        end
    end)

    Workspace.DescendantRemoving:Connect(function(inst)
        crates[inst] = nil
        if inst == ball_part then clear_ball() end
    end)

    task.spawn(function()
        while task.wait(0.25) do
            if state.esp_ball then
                if not (ball_part and ball_part.Parent) then
                    local b = find_ball()
                    if b then attach_ball(b) end
                end
            end
            if state.esp_crates then scan_crates() end
        end
    end)

    RunService.Heartbeat:Connect(function()
        if not state.esp_players then return end
        local cam = Workspace.CurrentCamera
        if not cam then return end
        for plr, e in pairs(entries) do
            local char = plr.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp and e.label then
                if state.esp_distance then
                    local d = (hrp.Position - cam.CFrame.Position).Magnitude
                    e.label.Text = string.format("%s [%dm]", plr.Name, math.floor(d))
                else
                    e.label.Text = plr.Name
                end
            end
        end
    end)

    callbacks.esp_players = function(v)
        for plr, e in pairs(entries) do
            if e.hl then e.hl.Enabled = v end
            if e.bb then e.bb.Enabled = v end
        end
        if v then
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer and not entries[plr] and plr.Character then
                    add_player(plr)
                end
            end
        end
    end

    callbacks.esp_ball = function(v)
        if ball_hl then ball_hl.Enabled = v end
        if ball_bb then ball_bb.Enabled = v end
        if v and not (ball_part and ball_part.Parent) then
            local b = find_ball()
            if b then attach_ball(b) end
        end
    end

    callbacks.esp_crates = function(v)
        if v then scan_crates() end
        for inst, hl in pairs(crates) do
            if inst.Parent then hl.Enabled = v end
        end
    end
end
-- ============================================================
-- COMBAT
-- ============================================================
local function combat_module(state, callbacks, tabs, set_status, force_toggle_off)
    local Players = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local Workspace = game:GetService("Workspace")
    local RunService = game:GetService("RunService")
    local LocalPlayer = Players.LocalPlayer

    local function find_knit_remote(service_name, remote_name)
        for _, inst in ipairs(ReplicatedStorage:GetDescendants()) do
            if inst:IsA("RemoteFunction") and inst.Name == remote_name then
                local parent = inst.Parent
                local service = parent and parent.Parent
                if service and service.Name == service_name then return inst end
            end
        end
        return nil
    end

    local function find_remote_by_keywords(keywords)
        for _, inst in ipairs(ReplicatedStorage:GetDescendants()) do
            if inst:IsA("RemoteEvent") or inst:IsA("RemoteFunction") then
                local n = inst.Name:lower()
                for _, kw in ipairs(keywords) do
                    if n:find(kw, 1, true) then return inst end
                end
            end
        end
        return nil
    end

    local create_hitbox_remote = find_knit_remote("BallService", "CreateHitbox")
    local has_hook = (hookmetamethod ~= nil) and (getrawmetatable ~= nil) and (setreadonly ~= nil)
    local newc = newcclosure or function(f) return f end

    if create_hitbox_remote then
        set_status("CreateHitbox encontrado")
    else
        set_status("CreateHitbox não achado — hitbox só visual")
    end

    if create_hitbox_remote and has_hook then
        local mt = getrawmetatable(game)
        local old_namecall = mt.__namecall
        setreadonly(mt, false)

        mt.__namecall = newc(function(self, ...)
            local method = getnamecallmethod()
            local args = { ... }

            if self == create_hitbox_remote and method == "InvokeServer" and state.hitbox_enabled then
                local mult = state.hitbox_size / 6
                for i, a in ipairs(args) do
                    if typeof(a) == "number" then
                        if a >= 0.5 and a <= 50 then
                            args[i] = a * mult
                        end
                    elseif typeof(a) == "Vector3" then
                        local m = a.Magnitude
                        if m >= 0.5 and m <= 50 then
                            args[i] = a * mult
                        end
                    end
                end
                return old_namecall(self, table.unpack(args))
            end

            return old_namecall(self, ...)
        end)

        setreadonly(mt, true)
    end

    local visual_part = nil

    local function destroy_visual()
        if visual_part then
            visual_part:Destroy()
            visual_part = nil
        end
    end

    local function rebuild_visual()
        destroy_visual()
        if not state.hitbox_enabled then return end

        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end

        local p = Instance.new("Part")
        p.Name = "P_HitboxVisual"
        p.Size = Vector3.new(state.hitbox_size, state.hitbox_size, state.hitbox_size)
        p.Transparency = 0.75
        p.Color = Color3.fromRGB(150, 60, 225)
        p.Material = Enum.Material.ForceField
        p.CanCollide = false
        p.CanQuery = false
        p.CanTouch = false
        p.Massless = true
        p.Anchored = false
        p.Parent = char

        p.CFrame = hrp.CFrame
        local weld = Instance.new("WeldConstraint")
        weld.Part0 = hrp
        weld.Part1 = p
        weld.Parent = p

        visual_part = p
    end

    callbacks.hitbox_enabled = function() rebuild_visual() end
    callbacks.hitbox_size = function(v)
        if visual_part then
            visual_part.Size = Vector3.new(v, v, v)
        end
    end

    LocalPlayer.CharacterAdded:Connect(function()
        visual_part = nil
        task.wait(0.4)
        rebuild_visual()
    end)

    local serve_remote = find_remote_by_keywords({ "serve" })
    local spike_remote = find_remote_by_keywords({ "spike", "attack", "hit" })
    local dive_remote = find_remote_by_keywords({ "dive" })

    if not serve_remote and not spike_remote and not dive_remote then
        set_status("ações: nenhum remote achado")
    else
        set_status("ações: " .. (serve_remote and "serve " or "") .. (spike_remote and "spike " or "") .. (dive_remote and "dive" or ""))
    end

    local function get_ball()
        for _, inst in ipairs(Workspace:GetDescendants()) do
            if inst:IsA("BasePart") and inst.Name:lower():find("ball", 1, true) then
                return inst
            end
        end
        return nil
    end

    local function fire(remote)
        if not remote then return end
        task.spawn(function()
            pcall(function()
                if remote:IsA("RemoteEvent") then
                    remote:FireServer()
                else
                    remote:InvokeServer()
                end
            end)
        end)
    end

    local last_action = 0
    RunService.Heartbeat:Connect(function()
        if not (state.auto_serve or state.auto_spike or state.auto_dive) then return end
        local now = os.clock()
        if now - last_action < 0.25 then return end

        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end

        local ball = get_ball()
        if not ball then return end

        local dist = (ball.Position - hrp.Position).Magnitude
        if dist > state.hit_range then return end

        if state.auto_serve and serve_remote then
            fire(serve_remote)
            last_action = now
        elseif state.auto_spike and spike_remote then
            fire(spike_remote)
            last_action = now
        elseif state.auto_dive and dive_remote then
            fire(dive_remote)
            last_action = now
        end
    end)
end

-- ============================================================
-- SPIN
-- ============================================================
local function spin_module(state, callbacks, tabs, set_status, force_toggle_off)
    local Players = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local TeleportService = game:GetService("TeleportService")
    local LocalPlayer = Players.LocalPlayer

    local PINNED = { lucky_style = nil, lucky_ability = nil, style = nil, ability = nil }

    local SAVE_PATTERNS = {
        "save", "sync", "profile", "datastore", "persist",
        "checkpoint", "autosave", "updatedata", "setdata", "commit", "store",
    }
    local LUCKY_ARG = true

    local remotes = {}
    for _, inst in ipairs(ReplicatedStorage:GetDescendants()) do
        if inst:IsA("RemoteFunction") or inst:IsA("RemoteEvent") then
            remotes[#remotes + 1] = inst
        end
    end

    local function find_by_fullname(name)
        if not name then return nil end
        for _, inst in ipairs(remotes) do
            if inst:GetFullName() == name then return inst end
        end
        return nil
    end

    local function find_remote(service_key, name_keys)
        for _, inst in ipairs(remotes) do
            local parent = inst.Parent
            local service = parent and parent.Parent
            local sname = service and service.Name:lower() or ""
            local rname = inst.Name:lower()
            if sname:find(service_key, 1, true) then
                for _, nk in ipairs(name_keys) do
                    if rname:find(nk, 1, true) then return inst end
                end
            end
        end
        return nil
    end

    local function resolve_pool(pool)
        pool = pool or state.spin_pool
        local is_ability = pool:find("Ability") ~= nil
        local is_lucky = pool:find("Lucky") ~= nil
        local service_key = is_ability and "ability" or "style"

        local remote
        if is_ability then
            remote = find_by_fullname(PINNED.lucky_ability)
        else
            remote = find_by_fullname(PINNED.lucky_style)
        end
        if not remote then
            remote = find_by_fullname(is_ability and PINNED.ability or PINNED.style)
        end

        if not remote then
            if is_lucky then
                remote = find_remote(service_key, { "lucky" })
            end
            if not remote then
                remote = find_remote(service_key, { "spin", "roll" })
            end
        end

        if not remote and not is_ability then
            remote = find_remote("idle", { "spin", "wheel" })
        end

        if not remote then return nil, false end

        local lucky = is_lucky and not remote.Name:lower():find("lucky", 1, true)
        return remote, lucky
    end

    local function has_lucky_remote()
        return find_remote("style", { "lucky" }) or find_remote("ability", { "lucky" })
    end

    local function read_spins(pool)
        local want_lucky = (pool or state.spin_pool):find("Lucky") ~= nil

        local function score(name)
            name = name:lower()
            if not name:find("spin", 1, true) then return -1 end
            if want_lucky then
                return name:find("lucky", 1, true) and 3 or -1
            end
            return name:find("lucky", 1, true) and -1 or 2
        end

        local best, best_score = nil, -1
        local function consider(inst, name)
            local s = score(name)
            if s > best_score and (inst:IsA("IntValue") or inst:IsA("NumberValue")) then
                best, best_score = inst, s
            end
        end

        for name, val in pairs(LocalPlayer:GetAttributes()) do
            if type(val) == "number" then
                local s = score(name)
                if s > best_score then
                    best, best_score = val, s
                end
            end
        end

        for _, inst in ipairs(LocalPlayer:GetDescendants()) do
            if inst:IsA("IntValue") or inst:IsA("NumberValue") then
                consider(inst, inst.Name)
            end
        end

        if best == nil then return nil end
        if type(best) == "number" then return best end
        return best.Value
    end

    local lock = false
    local hooked = false
    local newc = newcclosure or function(f) return f end

    local function is_save_remote(inst)
        local n = inst.Name:lower()
        for _, p in ipairs(SAVE_PATTERNS) do
            if n:find(p, 1, true) then return true end
        end
        return false
    end

    local function install_hook()
        if hooked then return end
        if not (getrawmetatable and hookmetamethod and setreadonly and newcclosure) then return end
        local mt = getrawmetatable(game)
        local old = mt.__namecall
        setreadonly(mt, false)
        mt.__namecall = newc(function(self, ...)
            local method = getnamecallmethod()
            if lock and (method == "InvokeServer" or method == "FireServer") then
                if typeof(self) == "Instance" and is_save_remote(self) then
                    return nil
                end
            end
            return old(self, ...)
        end)
        setreadonly(mt, true)
        hooked = true
    end

    install_hook()
    -- (continuação spin_module — cola isso imediatamente após o end acima, mas DENTRO da função spin_module)
        local rolling_back = false

    local function do_rollback(reason)
        if rolling_back then return end
        rolling_back = true
        lock = true
        set_status("rollback: " .. tostring(reason or "manual"))
        task.wait(0.4)
        pcall(function()
            TeleportService:Teleport(game.PlaceId, LocalPlayer)
        end)
        task.delay(4, function()
            pcall(function() LocalPlayer:Kick("rollback") end)
        end)
    end

    callbacks.rollback_now = function()
        do_rollback("botão")
    end

    local function normalize(s)
        return tostring(s):lower():gsub("%s+", ""):gsub("[%p]", "")
    end

    local function matches_target(value, target)
        if not value then return false end
        local t = normalize(target)
        if type(value) == "string" then
            return normalize(value):find(t, 1, true) ~= nil
        elseif type(value) == "table" then
            for _, v in pairs(value) do
                if matches_target(v, target) then return true end
            end
        end
        return false
    end

    local function check_attributes(target)
        for name, val in pairs(LocalPlayer:GetAttributes()) do
            if type(val) == "string" and matches_target(val, target) then
                return true
            end
        end
        return false
    end

    local spins_done = 0
    local spin_busy = false
    local last_spin = 0

    local function do_spin()
        if spin_busy then return end
        local remote, lucky = resolve_pool(state.spin_pool)
        if not remote then
            set_status("remote de spin não achado")
            force_toggle_off("auto_spin")
            return
        end

        spin_busy = true
        local args = lucky and { LUCKY_ARG } or {}
        local ok, res = pcall(function() return remote:InvokeServer(table.unpack(args)) end)
        spin_busy = false
        spins_done = spins_done + 1

        if ok and matches_target(res, state.spin_target) then
            lock = false
            set_status("ALVO: " .. state.spin_target .. " — salvando")
            force_toggle_off("auto_spin")
            task.wait(2)
            pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
            return
        end

        if check_attributes(state.spin_target) then
            lock = false
            set_status("alvo confirmado nos atributos")
            force_toggle_off("auto_spin")
        end
    end

    task.spawn(function()
        while true do
            task.wait(0.15)

            if state.auto_rollback then
                local count = read_spins(state.spin_pool)
                if count == nil then count = -spins_done end
                if count <= state.rollback_at then
                    do_rollback("spins acabaram")
                    break
                end
            end

            if state.auto_spin then
                local now = os.clock()
                if now - last_spin >= state.spin_delay then
                    if state.max_spins > 0 and spins_done >= state.max_spins then
                        set_status("limite de spins atingido")
                        force_toggle_off("auto_spin")
                    else
                        last_spin = now
                        do_spin()
                    end
                end
            end
        end
    end)

    callbacks.auto_spin = function(v)
        if v then
            lock = true
            spins_done = 0
            set_status("auto spin ativo")
            local remote = resolve_pool(state.spin_pool)
            if not remote then
                set_status("remote não achado")
                force_toggle_off("auto_spin")
            end
        else
            if not state.auto_rollback then lock = false end
        end
    end

    callbacks.auto_rollback = function(v)
        if v then
            lock = true
            set_status("auto rollback armado")
            if not has_lucky_remote() then
                set_status("aviso: remote lucky não achado")
            end
        else
            if not state.auto_spin then lock = false end
        end
    end

    callbacks.spin_delay = function() end
    callbacks.max_spins = function() end
    callbacks.rollback_at = function() end
    callbacks.spin_target = function() end
end

-- ============================================================
-- MISC
-- ============================================================
local function misc_module(state, callbacks, tabs, set_status, force_toggle_off)
    local Players = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local TeleportService = game:GetService("TeleportService")
    local VirtualUser = game:GetService("VirtualUser")
    local LocalPlayer = Players.LocalPlayer

    local codes_list = {
        "UPDATE_100", "TSH_IS_BACK", "CLANS",
        "CENTURYWOW!", "LUCKYSPIN20!",
        "UPDATE_99", "SEASON_21", "LET_IT_SNOW",
        "UPDATE_98", "KORUTO", "HIGH_NOON",
    }

    local function find_knit_remote(service_name, remote_name)
        for _, inst in ipairs(ReplicatedStorage:GetDescendants()) do
            if inst:IsA("RemoteFunction") and inst.Name == remote_name then
                local parent = inst.Parent
                local service = parent and parent.Parent
                if service and service.Name == service_name then return inst end
            end
        end
        return nil
    end

    local function redeem_all()
        local remote = find_knit_remote("CodeService", "Redeem")
        if not remote then
            set_status("CodeService.Redeem não achado")
            force_toggle_off("auto_redeem")
            return
        end

        local ok_count = 0
        for i, code in ipairs(codes_list) do
            set_status(string.format("código %d/%d: %s", i, #codes_list, code))
            local ok, res = pcall(function() return remote:InvokeServer(code) end)
            if ok and res then ok_count = ok_count + 1 end
            task.wait(0.35)
        end

        set_status(string.format("códigos: %d/%d aceitos", ok_count, #codes_list))
        force_toggle_off("auto_redeem")
    end

    callbacks.auto_redeem = function(v)
        if v then task.spawn(redeem_all) end
    end

    task.spawn(function()
        while task.wait(30) do
            if state.anti_afk then
                pcall(function()
                    VirtualUser:CaptureController()
                    VirtualUser:ClickButton1(Vector2.new(0, 0))
                end)
            end
        end
    end)

    callbacks.anti_afk = function(v)
        if v then set_status("anti-afk ligado") end
    end

    callbacks.rejoin_now = function()
        pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
    end

    LocalPlayer.PlayerGui.ChildAdded:Connect(function(child)
        if state.auto_rejoin and child.Name == "ErrorPrompt" then
            task.wait(2)
            callbacks.rejoin_now()
        end
    end)

    callbacks.auto_rejoin = function(v)
        if v then set_status("rejoin automático armado") end
    end
end

-- ============================================================
-- BOOT
-- ============================================================
local ok_boot, err_boot = pcall(function()
    esp_module(state, callbacks, tabs, set_status, force_toggle_off)
    combat_module(state, callbacks, tabs, set_status, force_toggle_off)
    spin_module(state, callbacks, tabs, set_status, force_toggle_off)
    misc_module(state, callbacks, tabs, set_status, force_toggle_off)
end)

if ok_boot then
    set_status("hub carregado — 4 abas")
    print("[Fusion] hub carregado")
else
    warn("[Fusion] erro no boot: " .. tostring(err_boot))
end
