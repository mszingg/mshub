-- Fusion Hub · modulo components
return function(F)
local C, FONT, FONT_B, FONT_M, UIX, UserInputService, bind, border, content, corner, new, onClick = F.C, F.FONT, F.FONT_B, F.FONT_M, F.UIX, F.UserInputService, F.bind, F.border, F.content, F.corner, F.new, F.onClick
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
        TextSize = 13,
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
            TextSize = 11,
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
    local tweenService = game:GetService("TweenService")
    local function apply()
        local info = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        tweenService:Create(track, info, { BackgroundColor3 = state and C.purple or Color3.fromRGB(40, 31, 58) }):Play()
        tweenService:Create(knob, info, {
            BackgroundColor3 = state and Color3.fromRGB(255, 255, 255) or C.muted,
            Position = state and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
        }):Play()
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
UIX.alive = true

makePage("main")
local pCombate = makePage("combate")
for _, key in ipairs({ "esp", "spins", "misc", "config" }) do
    makePage(key)
end
F.addLucide, F.lucideSlots, F.makeList, F.makeSlider, F.makeToggle, F.pCombate, F.pages, F.rowBase, F.searchRows = addLucide, lucideSlots, makeList, makeSlider, makeToggle, pCombate, pages, rowBase, searchRows
end

