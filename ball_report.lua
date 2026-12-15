--[[
    FUSION BALL REPORT · Volleyball Legends
    Mostra na tela os candidatos a bola (nome, tamanho, anchored, velocidade)
    e um botao COPIAR que joga tudo na area de transferencia.
    Rode com a bola em jogo e tira print da janela.
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer

local function guiParent()
    if gethui then
        local ok, h = pcall(gethui)
        if ok and h then return h end
    end
    local ok, cg = pcall(function() return game:GetService("CoreGui") end)
    if ok and cg then return cg end
    return LP:WaitForChild("PlayerGui")
end

local screen = Instance.new("ScreenGui")
screen.Name = "FusionBallReport"
screen.ResetOnSpawn = false
screen.IgnoreGuiInset = true
screen.DisplayOrder = 99999
local parent = guiParent()
local okParent = pcall(function() screen.Parent = parent end)
if not okParent or not screen.Parent then
    pcall(function() screen.Parent = LP:WaitForChild("PlayerGui") end)
end

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 640, 0, 430)
frame.Position = UDim2.new(0.5, 0, 0.5, 0)
frame.AnchorPoint = Vector2.new(0.5, 0.5)
frame.BackgroundColor3 = Color3.fromRGB(9, 8, 13)
frame.BorderSizePixel = 0
frame.Parent = screen

local c1 = Instance.new("UICorner")
c1.CornerRadius = UDim.new(0, 14)
c1.Parent = frame

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(120, 80, 200)
stroke.Thickness = 1
stroke.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -28, 0, 34)
title.Position = UDim2.new(0, 14, 0, 8)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.TextColor3 = Color3.fromRGB(245, 245, 250)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = "BALL REPORT"
title.Parent = frame

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -28, 1, -100)
scroll.Position = UDim2.new(0, 14, 0, 46)
scroll.BackgroundColor3 = Color3.fromRGB(14, 11, 20)
scroll.BorderSizePixel = 0
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.ScrollBarThickness = 4
scroll.ScrollBarImageColor3 = Color3.fromRGB(168, 85, 247)
scroll.Parent = frame

local sc = Instance.new("UICorner")
sc.CornerRadius = UDim.new(0, 10)
sc.Parent = scroll

local pad = Instance.new("UIPadding")
pad.PaddingTop = UDim.new(0, 8)
pad.PaddingLeft = UDim.new(0, 10)
pad.PaddingRight = UDim.new(0, 10)
pad.PaddingBottom = UDim.new(0, 8)
pad.Parent = scroll

local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0, 4)
list.Parent = scroll

local function addLine(text, color)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 30)
    l.BackgroundTransparency = 1
    l.Font = Enum.Font.Code
    l.TextSize = 13
    l.TextColor3 = color or Color3.fromRGB(210, 205, 225)
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.TextWrapped = true
    l.Text = text
    l.Parent = scroll
    return l
end

local function fullPath(obj)
    local parts = {}
    local o = obj
    while o and o ~= game do
        parts[#parts + 1] = o.Name
        o = o.Parent
    end
    local inv = {}
    for i = #parts, 1, -1 do
        inv[#inv + 1] = parts[i]
    end
    return table.concat(inv, "/")
end

local BALL_WORDS = {
    "ball", "volley", "voley", "volei", "bola", "pelota",
    "sphere", "esfera", "vball",
}
local BAD_WORDS = {
    "spawn", "particle", "effect", "trigger", "zone", "marker",
    "goal", "decor", "fusion", "camera", "sound", "beam", "logo",
}

local function hasWord(name, words)
    local n = string.lower(tostring(name or ""))
    for _, word in ipairs(words) do
        if string.find(n, word, 1, true) then return true end
    end
    return false
end

local function hasBallWord(name)
    return hasWord(name, BALL_WORDS) and not hasWord(name, BAD_WORDS)
end

local function inCharacter(part)
    local ok, res = pcall(function()
        local m = part:FindFirstAncestorOfClass("Model")
        while m do
            if Players:GetPlayerFromCharacter(m) then return true end
            if m:FindFirstChildOfClass("Humanoid") then return true end
            local p = m.Parent
            m = p and p:FindFirstAncestorOfClass("Model") or nil
        end
        return false
    end)
    if not ok then return true end
    return res == true
end

local function meshText(d)
    local ok, res = pcall(function()
        if d:IsA("MeshPart") then return tostring(d.MeshId) end
        local sm = d:FindFirstChildOfClass("SpecialMesh")
        if sm then return tostring(sm.MeshId) end
        return "no"
    end)
    return ok and res or "?"
end

local function shapeText(d)
    local ok, res = pcall(function()
        if d.ClassName == "Part" then return tostring(d.Shape.Name) end
        return d.ClassName
    end)
    return ok and res or "?"
end

local report = {}

local function scan()
    for _, ch in ipairs(scroll:GetChildren()) do
        if ch:IsA("TextLabel") then ch:Destroy() end
    end
    report = {}

    local named, small = {}, {}
    for _, d in ipairs(Workspace:GetDescendants()) do
        if d:IsA("BasePart") and not inCharacter(d) then
            if hasBallWord(d.Name) then
                named[#named + 1] = d
            elseif not d.Anchored then
                local m = math.max(d.Size.X, d.Size.Y, d.Size.Z)
                if m >= 0.3 and m <= 8 then
                    small[#small + 1] = { part = d, m = m }
                end
            end
        end
    end
    table.sort(small, function(a, b) return a.m < b.m end)

    addLine("nome de bola: " .. #named .. "  |  partes soltas pequenas: " .. #small,
        Color3.fromRGB(168, 85, 247))
    report[#report + 1] = "nome de bola: " .. #named .. " | soltas: " .. #small

    addLine("--- COM NOME DE BOLA ---", Color3.fromRGB(150, 142, 168))
    report[#report + 1] = "--- COM NOME DE BOLA ---"

    for i = 1, math.min(#named, 12) do
        local d = named[i]
        local line = string.format("%s | %s | size %.1f,%.1f,%.1f | anch %s | vel %.1f",
            d.Name, d.ClassName,
            d.Size.X, d.Size.Y, d.Size.Z,
            tostring(d.Anchored),
            d.AssemblyLinearVelocity.Magnitude)
        addLine(line)
        report[#report + 1] = line
        local loc = "   " .. fullPath(d)
        addLine(loc, Color3.fromRGB(150, 142, 168))
        report[#report + 1] = loc
        local info = "   shape=" .. shapeText(d) .. " | mesh=" .. meshText(d)
        addLine(info, Color3.fromRGB(120, 110, 145))
        report[#report + 1] = info
    end

    addLine("--- SOLTAS PEQUENAS ---", Color3.fromRGB(150, 142, 168))
    report[#report + 1] = "--- SOLTAS PEQUENAS ---"

    for i = 1, math.min(#small, 8) do
        local d = small[i].part
        local line = string.format("%s | size %.1f,%.1f,%.1f | vel %.1f",
            d.Name,
            d.Size.X, d.Size.Y, d.Size.Z,
            d.AssemblyLinearVelocity.Magnitude)
        addLine(line)
        report[#report + 1] = line
        local loc = "   " .. fullPath(d)
        addLine(loc, Color3.fromRGB(150, 142, 168))
        report[#report + 1] = loc
        local info = "   shape=" .. shapeText(d) .. " | mesh=" .. meshText(d)
        addLine(info, Color3.fromRGB(120, 110, 145))
        report[#report + 1] = info
    end

    local best = named[1] or (small[1] and small[1].part)
    if best then
        addLine("MELHOR: " .. fullPath(best), Color3.fromRGB(74, 222, 128))
        report[#report + 1] = "MELHOR: " .. fullPath(best)
    else
        addLine("NENHUMA BOLA ENCONTRADA", Color3.fromRGB(248, 113, 113))
        report[#report + 1] = "NENHUMA BOLA ENCONTRADA"
    end
end

local copyBtn = Instance.new("TextButton")
copyBtn.Size = UDim2.new(0, 110, 0, 34)
copyBtn.Position = UDim2.new(0, 14, 1, -46)
copyBtn.BackgroundColor3 = Color3.fromRGB(139, 92, 246)
copyBtn.BorderSizePixel = 0
copyBtn.Font = Enum.Font.GothamBold
copyBtn.TextSize = 13
copyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
copyBtn.Text = "COPIAR"
copyBtn.Parent = frame
local cb = Instance.new("UICorner")
cb.CornerRadius = UDim.new(0, 8)
cb.Parent = copyBtn

local refreshBtn = copyBtn:Clone()
refreshBtn.Position = UDim2.new(0, 134, 1, -46)
refreshBtn.BackgroundColor3 = Color3.fromRGB(34, 28, 46)
refreshBtn.Text = "ATUALIZAR"
refreshBtn.Parent = frame

local closeBtn = copyBtn:Clone()
closeBtn.Position = UDim2.new(1, -124, 1, -46)
closeBtn.BackgroundColor3 = Color3.fromRGB(34, 28, 46)
closeBtn.Text = "FECHAR"
closeBtn.Parent = frame

copyBtn.MouseButton1Click:Connect(function()
    local text = table.concat(report, "\n")
    if setclipboard then
        pcall(function() setclipboard(text) end)
        copyBtn.Text = "COPIADO!"
        task.delay(1.5, function() copyBtn.Text = "COPIAR" end)
    else
        copyBtn.Text = "SEM CTRL+C"
        task.delay(1.5, function() copyBtn.Text = "COPIAR" end)
    end
end)

refreshBtn.MouseButton1Click:Connect(function()
    scan()
end)

closeBtn.MouseButton1Click:Connect(function()
    screen:Destroy()
end)

-- arrastar
local dragging, startPos, startInput = false, nil, nil
frame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        startInput = input.Position
        startPos = frame.Position
    end
end)
game:GetService("UserInputService").InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
    or input.UserInputType == Enum.UserInputType.Touch) then
        local d = input.Position - startInput
        frame.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + d.X,
            startPos.Y.Scale, startPos.Y.Offset + d.Y
        )
    end
end)
game:GetService("UserInputService").InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

scan()
task.delay(2, scan)

print("[FUSION BALL REPORT] aberto")
