-- Fusion Hub · modulo hitbox
return function(F)
local C, FONT_M, LP, Players, RunService, UIX, Workspace, addLucide, bind, border, corner, makeList, makeSlider, makeToggle, new, nowMs, onClick, pCombate, rowBase = F.C, F.FONT_M, F.LP, F.Players, F.RunService, F.UIX, F.Workspace, F.addLucide, F.bind, F.border, F.corner, F.makeList, F.makeSlider, F.makeToggle, F.new, F.nowMs, F.onClick, F.pCombate, F.rowBase
------------------------------------------------------------------------
-- DETECCAO DA BOLA
------------------------------------------------------------------------
local BALL_WORDS = {
    "ball", "volley", "voley", "volei", "bola", "pelota",
    "sphere", "esfera", "vball",
}
local BAD_WORDS = {
    "spawn", "particle", "effect", "trigger", "zone", "marker",
    "goal", "decor", "fusion", "camera", "sound", "beam", "logo",
    "lobby", "interactables", "crowd", "leaderboard",
}

local function hasWord(name, words)
    local n = string.lower(tostring(name or ""))
    for _, word in ipairs(words) do
        if string.find(n, word, 1, true) then return true end
    end
    return false
end

local function inCharacter(part)
    local ok, res = pcall(function()
        local m = part:FindFirstAncestorOfClass("Model")
        while m do
            if Players:GetPlayerFromCharacter(m) then return true end
            -- qualquer rig com Humanoid (jogador, NPC, personagem custom)
            if m:FindFirstChildOfClass("Humanoid") then return true end
            local p = m.Parent
            m = p and p:FindFirstAncestorOfClass("Model") or nil
        end
        return false
    end)
    -- cuidado: "ok and res or true" transformava false em true
    if not ok then return true end
    return res == true
end

local function meshHasBall(part)
    local ok, res = pcall(function()
        if part:IsA("MeshPart") then
            return string.find(string.lower(part.MeshId), "ball", 1, true) ~= nil
        end
        local sm = part:FindFirstChildOfClass("SpecialMesh")
        if sm and sm.MeshId ~= "" then
            return string.find(string.lower(sm.MeshId), "ball", 1, true) ~= nil
        end
        return false
    end)
    return ok and res or false
end

local function parentHasBall(part)
    local ok, res = pcall(function()
        local a = part.Parent
        local depth = 0
        while a and a ~= Workspace and depth < 4 do
            -- nao usa o nome do personagem (jogador pode se chamar "Ball...")
            if Players:GetPlayerFromCharacter(a) or a:FindFirstChildOfClass("Humanoid") then
                return false
            end
            if hasWord(a.Name, BAD_WORDS) then return false end
            if hasWord(a.Name, BALL_WORDS) then return true end
            a = a.Parent
            depth = depth + 1
        end
        return false
    end)
    return ok and res or false
end

-- nome/mesh/pasta indicam bola (sem olhar formato)
local function hasBallName(part)
    return hasWord(part.Name, BALL_WORDS)
        or meshHasBall(part)
        or parentHasBall(part)
end

local function isSphere(part)
    if part.ClassName ~= "Part" then return false end
    local ok, res = pcall(function()
        return part.Shape == Enum.PartType.Ball
    end)
    return ok and res or false
end

local function isSmall(part)
    local s = part.Size
    return s.X <= 12 and s.Y <= 12 and s.Z <= 12
end

local function isBallCandidate(part)
    if not part or not part:IsA("BasePart") then return false end
    if not isSmall(part) then return false end
    if hasWord(part.Name, BAD_WORDS) then return false end

    local named = hasBallName(part)

    if inCharacter(part) then
        -- bola na mao de um jogador: so vale se o nome/mesh diz bola
        return named
    end

    -- no mapa: nome, mesh, pasta pai ou formato esferico
    return named or isSphere(part)
end

local function ballScore(part)
    local score = 0
    local n = string.lower(part.Name)
    if n == "ball" or n == "volleyball" or n == "bola" then score = score + 8 end
    -- bola do jogo: Workspace.CLIENT_BALL_<id> (Model com Cube.001)
    local okc, isClient = pcall(function()
        return part:FindFirstAncestorWhichIsA("Model") ~= nil
            and string.find(string.lower(part:FindFirstAncestorWhichIsA("Model").Name), "client_ball", 1, true) ~= nil
    end)
    if okc and isClient then score = score + 20 end
    if not part.Anchored then
        score = score + 6
    else
        score = score - 3
    end
    if part.AssemblyLinearVelocity.Magnitude > 0.5 then score = score + 4 end
    if part:IsA("MeshPart") then score = score + 1 end
    if isSphere(part) then score = score + 3 end
    if not part.CanCollide then score = score - 2 end
    return score
end

local SKIP_ROOTS = {}
local function refreshSkipRoots()
    SKIP_ROOTS = {}
    for _, n in ipairs({ "Volleyball Lobby", "Map", "Effects", "LightingZones", "Permissions", "Terrain" }) do
        local r = Workspace:FindFirstChild(n)
        if r then SKIP_ROOTS[#SKIP_ROOTS + 1] = r end
    end
end
local function inSkipRoot(d)
    for _, r in ipairs(SKIP_ROOTS) do
        if d:IsDescendantOf(r) then return true end
    end
    return false
end

local function findBall()
    refreshSkipRoots()
    local best, bestScore = nil, -999
    local fast, fastSpeed = nil, 6          -- fallback: parte solta mais rapida
    local parts = Workspace:GetDescendants()

    for _, d in ipairs(parts) do
        if d:IsA("BasePart") and not inSkipRoot(d) then
            if isSmall(d) and not hasWord(d.Name, BAD_WORDS) then
                -- candidata por nome / mesh / formato / pasta pai
                if isBallCandidate(d) then
                    local score = ballScore(d)
                    if score > bestScore then
                        best, bestScore = d, score
                    end
                end

                -- candidata por movimento (bola com nome desconhecido)
                if not d.Anchored and d.CanCollide and d.Transparency < 0.95 then
                    local sp = d.AssemblyLinearVelocity.Magnitude
                    if sp > fastSpeed
                        and (not inCharacter(d) or hasBallName(d)) then
                        fast, fastSpeed = d, sp
                    end
                end
            end
        end
    end

    return best or fast
end

local ballRef = nil
local ballManual = false

-- a bola em cache continua valida mesmo depois da hitbox aumentar ela
local function validBall(p)
    if not (p and p.Parent and p:IsA("BasePart")) then return false end
    if ballManual and p == ballRef then return true end
    if inCharacter(p) and not hasBallName(p) then return false end
    return true
end

local lastScanMs = 0
local scanGap = 900

-- bola do cliente: Workspace.CLIENT_BALL_<id> (a mesma que o auto farm usa); tem prioridade
local lastCB = 0
local function clientBall()
    local ch = LP.Character
    local root = ch and ch:FindFirstChild("HumanoidRootPart")
    local best, bd = nil, 300
    for _, c in ipairs(Workspace:GetChildren()) do
        if string.sub(c.Name, 1, 11) == "CLIENT_BALL" then
            local part
            if c:IsA("BasePart") then
                part = c
            else
                part = c:FindFirstChild("Cube.001", true)
                if not (part and part:IsA("BasePart")) then
                    part = nil
                    for _, d in ipairs(c:GetDescendants()) do
                        if d:IsA("BasePart") then part = d break end
                    end
                end
            end
            if part then
                local d = root and (part.Position - root.Position).Magnitude or 0
                if d < bd then best, bd = part, d end
            end
        end
    end
    return best
end

local function getBall()
    local now0 = os.clock()
    if now0 - lastCB > 0.25 then
        lastCB = now0
        local okc, cb = pcall(clientBall)
        if okc and cb and cb ~= ballRef then
            ballRef = cb
            ballManual = false
            pcall(function() print("[FUSION] bola (CLIENT_BALL): " .. cb:GetFullName()) end)
        end
    end
    if validBall(ballRef) then return ballRef end

    -- bola em cache sumiu (fim de ponto / respawn): procura imediatamente
    if ballRef ~= nil then
        ballRef = nil
        lastScanMs = 0
        scanGap = 900
    end

    if ballManual then
        ballManual = false
    end

    -- nao varre o mapa todo a cada frame
    local now = nowMs()
    if now - lastScanMs < scanGap then
        return nil
    end
    lastScanMs = now

    local found = findBall()
    if found then
        scanGap = 900
        if found ~= ballRef then
            pcall(function()
                print("[FUSION] bola detectada: " .. found:GetFullName())
            end)
        end
    else
        -- se nao achou, espera mais antes de varrer de novo (evita lag)
        scanGap = math.min(scanGap * 1.5, 4000)
    end
    ballRef = found
    return ballRef
end

local function requestScan()
    lastScanMs = 0
    scanGap = 900
end

-- forca nova varredura quando o personagem respawna (inicio de partida)
bind(LP.CharacterAdded, requestScan)

-- e quando algo com nome de bola aparece no mapa
bind(Workspace.DescendantAdded, function(inst)
    if (inst:IsA("BasePart") or inst:IsA("Model")) and hasWord(inst.Name, BALL_WORDS) then
        requestScan()
    end
end)

------------------------------------------------------------------------
-- HITBOX (tamanho + cor + opacidade)
------------------------------------------------------------------------
local hitbox = {
    on = false,
    size = 12,
    opacity = 0.6,
    color = Color3.fromRGB(168, 85, 247),
    saved = {},
}

-- BYPASS: duty-cycle stealth (expandida ON / original OFF com jitter)
local BYPASS = F.Bypass or (getgenv and getgenv()).FusionBypass

local function restoreOne(part, rec)
    if not (part and part.Parent and rec) then return end
    if BYPASS and BYPASS.release then BYPASS.release(part) end
    pcall(function()
        part.Size = rec.size
        part.Color = rec.color
        part.Transparency = rec.transparency
    end)
end

-- indicador visual: esfera transparente no tamanho da hitbox + miolo no tamanho real da bola
local function makeVisPart(name, shape)
    local p = Instance.new("Part")
    p.Name = name
    p.Shape = shape
    p.Anchored = true
    p.CanCollide = false
    p.CanTouch = false
    p.CanQuery = false
    p.CastShadow = false
    p.Material = Enum.Material.SmoothPlastic
    p.Parent = Workspace
    return p
end

local function updateVis(ball, base, v)
    pcall(function()
        local vis = hitbox.vis
        if not vis then
            vis = {
                bubble = makeVisPart("FusionHitboxVis", Enum.PartType.Ball),
                core = makeVisPart("FusionHitboxCore", Enum.PartType.Ball),
            }
            hitbox.vis = vis
        end
        local pos = ball.Position
        vis.bubble.Size = Vector3.new(v, v, v)
        vis.bubble.Color = hitbox.color
        vis.bubble.Transparency = math.clamp(1 - hitbox.opacity, 0, 1)
        vis.bubble.CFrame = CFrame.new(pos)
        local c = math.max(base.X, base.Y, base.Z)
        vis.core.Size = Vector3.new(c, c, c)
        vis.core.Color = Color3.fromRGB(255, 255, 255)
        vis.core.Transparency = 0.15
        vis.core.CFrame = CFrame.new(pos)
    end)
end

local function destroyVis()
    local vis = hitbox.vis
    hitbox.vis = nil
    if vis then
        pcall(function() vis.bubble:Destroy() end)
        pcall(function() vis.core:Destroy() end)
    end
end

local function applyHitbox()
    local ball = getBall()
    if not ball then return end
    if inCharacter(ball) and not hasBallName(ball) then return end

    -- se a bola mudou (respawn / marcacao manual), devolve a antiga ao normal
    for old, rec in pairs(hitbox.saved) do
        if old ~= ball then
            restoreOne(old, rec)
            hitbox.saved[old] = nil
        elseif not (old and old.Parent) then
            hitbox.saved[old] = nil
        end
    end

    local rec = hitbox.saved[ball]
    if not rec then
        rec = {
            size = ball.Size,
            color = ball.Color,
            transparency = ball.Transparency,
        }
        hitbox.saved[ball] = rec
    end

    local base = rec.size
    local v = math.max(hitbox.size, base.X, base.Y, base.Z)
    local vals = {
        size         = Vector3.new(v, v, v),
        transparency = 1,              -- a peça real fica invisivel; quem aparece e o indicador
    }
    if BYPASS and BYPASS.hold then
        BYPASS.hold(ball, vals)
    else
        pcall(function()
            ball.Size = vals.size
            ball.Transparency = vals.transparency
        end)
    end
    updateVis(ball, base, v)
end

local function restoreHitbox()
    destroyVis()
    for part, rec in pairs(hitbox.saved) do
        restoreOne(part, rec)
    end
    hitbox.saved = {}
end

------------------------------------------------------------------------
-- COMBATE: UI DA HITBOX DA BOLA
------------------------------------------------------------------------
local hbList = makeList(pCombate, 0)
local gearBtn, settingsPanel
local PANEL_BTN = Color3.fromRGB(40, 28, 64)

local hbRow = makeToggle(hbList, 0, "Hitbox da bola", false, function(on)
    hitbox.on = on
    if on then
        requestScan()
        applyHitbox()
    else
        restoreHitbox()
    end
    if gearBtn then
        gearBtn.Visible = on
        if not on then gearBtn.BackgroundColor3 = PANEL_BTN end
    end
    if settingsPanel and not on then settingsPanel.Visible = false end
end, 56, "", nil)

-- engrenagem (so aparece com a hitbox ligada)
gearBtn = new("TextButton", {
    Size = UDim2.new(0, 32, 0, 32),
    Position = UDim2.new(1, -106, 0.5, -16),
    BackgroundColor3 = PANEL_BTN,
    BorderSizePixel = 0,
    Text = "",
    AutoButtonColor = false,
    Visible = false,
}, hbRow)
corner(gearBtn, UDim.new(0, 9))
border(gearBtn, C.stroke)
addLucide(gearBtn, "settings", 18, C.purple2)

-- tamanho: slider (mesmo estilo da opacidade)
makeSlider(hbList, 10, "Tamanho", 4, 40, hitbox.size, function(v)
    hitbox.size = v
    if hitbox.on then applyHitbox() end
end, 1, "", nil, "studs")

-- painel da engrenagem: opacidade + cor
settingsPanel = new("Frame", {
    Size = UDim2.new(1, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    LayoutOrder = 20,
    BackgroundTransparency = 1,
    Visible = false,
}, hbList)
new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, settingsPanel)

makeSlider(settingsPanel, 1, "Opacidade", 0, 100, math.floor(hitbox.opacity * 100 + 0.5), function(v)
    hitbox.opacity = v / 100
    if hitbox.on then applyHitbox() end
end, 5, "", nil, "%")

local colorRow = rowBase(settingsPanel, 2, 56, "Cor", "", nil, 240)
local PALETTE = {
    Color3.fromRGB(168, 85, 247),
    Color3.fromRGB(236, 72, 153),
    Color3.fromRGB(34, 211, 238),
    Color3.fromRGB(74, 222, 128),
    Color3.fromRGB(250, 204, 21),
    Color3.fromRGB(248, 113, 113),
}
local swatches = {}
local function setPalette(col)
    hitbox.color = col
    for _, sw in ipairs(swatches) do
        local on = (sw.color == col)
        sw.stroke.Color = on and Color3.fromRGB(255, 255, 255) or C.stroke
        sw.stroke.Thickness = on and 2 or 1
    end
    if hitbox.on then applyHitbox() end
end
for i, col in ipairs(PALETTE) do
    local b = new("TextButton", {
        Size = UDim2.new(0, 26, 0, 26),
        Position = UDim2.new(1, -((#PALETTE - i + 1) * 34) - 6, 0.5, -13),
        BackgroundColor3 = col,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
    }, colorRow)
    corner(b, UDim.new(0, 8))
    local st = new("UIStroke", { Color = C.stroke, Thickness = 1 }, b)
    swatches[#swatches + 1] = { btn = b, color = col, stroke = st }
    onClick(b, function() setPalette(col) end)
end
setPalette(hitbox.color)

onClick(gearBtn, function()
    settingsPanel.Visible = not settingsPanel.Visible
    gearBtn.BackgroundColor3 = settingsPanel.Visible and C.purple or PANEL_BTN
end)

-- mantem o tamanho/cor aplicados (a bola pode trocar a cada ponto)
bind(RunService.RenderStepped, function()
    if hitbox.on then applyHitbox() end
end)

-- status da bola (ajuda a ver se achou e se o jogo desfez o tamanho)
local statusLbl = new("TextLabel", {
    Size = UDim2.new(1, 0, 0, 22),
    LayoutOrder = 100,
    BackgroundTransparency = 1,
    Font = FONT_M,
    Text = "",
    TextSize = 11,
    TextColor3 = C.muted,
    TextXAlignment = Enum.TextXAlignment.Left,
    Visible = false,
}, hbList)
task.spawn(function()
    while UIX.alive do
        if hitbox.on then
            statusLbl.Visible = true
            local b = ballRef
            if b and b.Parent then
                local ok, txt = pcall(function()
                    return string.format("bola: %s  ·  %.0f studs", b.Name, b.Size.X)
                end)
                statusLbl.Text = ok and txt or "bola: ?"
                statusLbl.TextColor3 = C.green
            else
                statusLbl.Text = "bola não encontrada"
                statusLbl.TextColor3 = C.purple2
            end
        else
            statusLbl.Visible = false
        end
        task.wait(0.4)
    end
end)


------------------------------------------------------------------------
-- exporta para os outros modulos
F.ballRef = function() return ballRef end
UIX.hitboxCleanup = restoreHitbox
F.getBall, F.hitbox, F.inCharacter, F.combatList = getBall, hitbox, inCharacter, hbList
end
