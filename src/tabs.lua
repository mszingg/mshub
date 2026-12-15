-- Fusion Hub · modulo tabs
return function(F)
local C, FONT_B, ICON_SIZE, MAX_SIZE, NORMAL_SIZE, UIX, UserInputService, bind, corner, fitScale, float, guardButton, hdrIcons, header, lucideSlots, main, new, onClick, pages, rail, screen, searchRows, sqBtn, xBtn = F.C, F.FONT_B, F.ICON_SIZE, F.MAX_SIZE, F.NORMAL_SIZE, F.UIX, F.UserInputService, F.bind, F.corner, F.fitScale, F.float, F.guardButton, F.hdrIcons, F.header, F.lucideSlots, F.main, F.new, F.onClick, F.pages, F.rail, F.screen, F.searchRows, F.sqBtn, F.xBtn
-- ABAS
------------------------------------------------------------------------
local TABS = {
    { key = "main",    icon = "house",       glyph = "P" },
    { key = "combate", icon = "swords",      glyph = "C" },
    { key = "esp",     icon = "eye",         glyph = "E" },
    { key = "spins",   icon = "rotate-cw",   glyph = "S" },
    { key = "misc",    icon = "layout-grid", glyph = "M" },
    { key = "config",  icon = "settings",    glyph = "B" },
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
        Size = UDim2.new(0, 22, 0, 22),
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
        Size = UDim2.new(0, 42, 0, 42),
        Position = UDim2.new(0, 7, 0, 10 + (i - 1) * 50),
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
selectTab("main")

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
    while UIX.alive do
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
            local ok2, asset = pcall(Lucide.GetAsset, slot.name, 22)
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
        for _, s in ipairs(lucideSlots) do
            local ok2, asset = pcall(Lucide.GetAsset, s.name, s.size)
            if ok2 and asset then
                s.img.Image = asset.Url
                s.img.ImageRectOffset = asset.ImageRectOffset
                s.img.ImageRectSize = asset.ImageRectSize
                s.img.ImageTransparency = 0
                s.fb.Visible = false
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

-- mantem a janela/botao dentro da tela (evita "sumir" arrastada pra fora)
local function clampPos(frame, pos, margin)
    local sz = screen.AbsoluteSize
    local fs = frame.AbsoluteSize
    if sz.X <= 0 or sz.Y <= 0 then return pos end
    local ap = frame.AnchorPoint
    local x = sz.X * pos.X.Scale + pos.X.Offset - ap.X * fs.X
    local y = sz.Y * pos.Y.Scale + pos.Y.Offset - ap.Y * fs.Y
    local cx = math.clamp(x, math.min(0, margin - fs.X), math.max(0, sz.X - margin))
    local cy = math.clamp(y, 0, math.max(0, sz.Y - margin))
    return UDim2.new(pos.X.Scale, pos.X.Offset + (cx - x), pos.Y.Scale, pos.Y.Offset + (cy - y))
end

local dragging, dragInput, startInput, startPos = false, nil, nil, nil
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        if UIX.pressed or overButton(input.Position) then return end
        dragging = true
        dragInput = input
        startInput = input.Position
        startPos = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End and dragInput == input then
                dragging = false
            end
        end)
    end
end)
bind(UserInputService.InputEnded, function(input)
    if input == dragInput then dragging = false end
end)
bind(UserInputService.InputChanged, function(input)
    if not dragging or not dragInput then return end
    if dragInput.UserInputType == Enum.UserInputType.Touch then
        if input ~= dragInput then return end          -- so o dedo que comecou o arraste
    else
        if input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
        if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
            dragging = false
            return
        end
    end
    local d = input.Position - startInput
    main.Position = clampPos(main, UDim2.new(
        startPos.X.Scale, startPos.X.Offset + d.X,
        startPos.Y.Scale, startPos.Y.Offset + d.Y
    ), 90)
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
    UIX.pressed = false
    main.Visible = false
    float.Visible = true
end
onClick(xBtn, closeToFloat)

------------------------------------------------------------------------
-- BOTÃO FLUTUANTE: arrastar e reabrir
------------------------------------------------------------------------
local floatDrag, floatMoved, floatInput = false, false, nil
local floatStartPos, floatStartInput = nil, nil

float.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        floatDrag = true
        floatMoved = false
        floatInput = input
        floatStartInput = input.Position
        floatStartPos = float.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End and floatInput == input then
                floatDrag = false
            end
        end)
    end
end)
bind(UserInputService.InputEnded, function(input)
    if input == floatInput then floatDrag = false end
end)

bind(UserInputService.InputChanged, function(input)
    if not floatDrag or not floatInput then return end
    if floatInput.UserInputType == Enum.UserInputType.Touch then
        if input ~= floatInput then return end
    else
        if input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
        if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
            floatDrag = false
            return
        end
    end
    local d = input.Position - floatStartInput
    if d.Magnitude > 6 then floatMoved = true end
    float.Position = clampPos(float, UDim2.new(
        floatStartPos.X.Scale, floatStartPos.X.Offset + d.X,
        floatStartPos.Y.Scale, floatStartPos.Y.Offset + d.Y
    ), 30)
end)

local function reopen()
    if floatMoved then return end
    UIX.pressed = false
    main.Visible = not main.Visible
    if main.Visible then
        pcall(function() main.Position = clampPos(main, main.Position, 90) end)
    end
end
onClick(float, reopen)

------------------------------------------------------------------------
end
