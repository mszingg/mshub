--[[
    FUSION DUMP · Volleyball Legends
    Coleta tudo que precisa pra ajustar o hub e copia o relatorio:
      1) estrutura do jogo (workspace, ReplicatedStorage, scripts, GUI)
      2) candidatas a bola + atributos/filhos da bola
      3) janela de 15s: amostras da bola, toques na bola e remotes disparados
         (faca uma batida/bump na bola durante a contagem)
      4) teste: aumentar a bola 3x e ver se o jogo desfaz

    Rode com a PARTIDA ROLANDO e a bola em jogo.
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RS = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer

local SPY_SECONDS = 15
local SAMPLES_PER_SEC = 4

------------------------------------------------------------------------
-- util
------------------------------------------------------------------------
local head, key, struct = {}, {}, {}   -- cabecalho / captura (prioridade) / estrutura
local cur = head
local function w(s) cur[#cur + 1] = tostring(s) end

local function safe(fn, default)
    local ok, v = pcall(fn)
    if ok and v ~= nil then return v end
    return default
end

local function path(o)
    return safe(function() return o:GetFullName() end, "?")
end

local function fmtValue(v, depth)
    local t = typeof(v)
    if t == "Instance" then
        return "Instance<" .. path(v) .. ">"
    elseif t == "table" then
        depth = depth or 0
        if depth >= 2 then return "{...}" end
        local parts, n = {}, 0
        for k, x in pairs(v) do
            n = n + 1
            if n > 8 then
                parts[#parts + 1] = "..."
                break
            end
            parts[#parts + 1] = tostring(k) .. "=" .. fmtValue(x, depth + 1)
        end
        return "{" .. table.concat(parts, ", ") .. "}"
    elseif t == "string" then
        return '"' .. string.sub(v, 1, 40) .. '"'
    end
    return tostring(v)
end

------------------------------------------------------------------------
-- aviso na tela
------------------------------------------------------------------------
local function guiParent()
    if gethui then
        local ok, h = pcall(gethui)
        if ok and h then return h end
    end
    local ok, cg = pcall(function() return game:GetService("CoreGui") end)
    if ok and cg then return cg end
    return LP:WaitForChild("PlayerGui")
end

local gui, label
do
    local parent = guiParent()
    local old = parent:FindFirstChild("FusionDump")
    if old then pcall(function() old:Destroy() end) end

    gui = Instance.new("ScreenGui")
    gui.Name = "FusionDump"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 99999
    local okParent = pcall(function() gui.Parent = parent end)
    if not okParent or not gui.Parent then
        pcall(function() gui.Parent = LP:WaitForChild("PlayerGui") end)
    end

    label = Instance.new("TextLabel")
    label.Size = UDim2.new(0, 380, 0, 44)
    label.AnchorPoint = Vector2.new(0.5, 0)
    label.Position = UDim2.new(0.5, 0, 0, 14)
    label.BackgroundColor3 = Color3.fromRGB(16, 11, 26)
    label.BorderSizePixel = 0
    label.Font = Enum.Font.GothamBold
    label.TextSize = 14
    label.TextColor3 = Color3.fromRGB(246, 246, 250)
    label.Text = "FUSION DUMP · iniciando..."
    label.Parent = gui
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 10)
    c.Parent = label
    local s = Instance.new("UIStroke")
    s.Color = Color3.fromRGB(124, 58, 237)
    s.Thickness = 1.5
    s.Parent = label
end

local function status(t)
    pcall(function() label.Text = t end)
end

------------------------------------------------------------------------
-- deteccao da bola (mesma regra do hub)
------------------------------------------------------------------------
local BALL_WORDS = { "ball", "volley", "voley", "volei", "bola", "pelota", "sphere", "esfera", "vball" }
local BAD_WORDS = { "spawn", "particle", "effect", "trigger", "zone", "marker", "goal", "decor", "fusion", "camera", "sound", "beam", "logo" }

local function hasWord(name, words)
    local n = string.lower(tostring(name or ""))
    for _, word in ipairs(words) do
        if string.find(n, word, 1, true) then return true end
    end
    return false
end

local function inCharacter(part)
    return safe(function()
        local a = part.Parent
        while a and a ~= Workspace do
            if a:IsA("Model") then
                if Players:GetPlayerFromCharacter(a) or a:FindFirstChildOfClass("Humanoid") then
                    return true
                end
            end
            a = a.Parent
        end
        return false
    end, false)
end

local function meshInfo(d)
    return safe(function()
        if d:IsA("MeshPart") then return tostring(d.MeshId) end
        local sm = d:FindFirstChildOfClass("SpecialMesh")
        if sm then return tostring(sm.MeshId) end
        return "no"
    end, "?")
end

local function isSphere(part)
    return safe(function()
        return part.ClassName == "Part" and part.Shape == Enum.PartType.Ball
    end, false)
end

local function isBallCandidate(part)
    if not part or not part:IsA("BasePart") then return false end
    local size = safe(function() return part.Size end, Vector3.zero)
    if size.X > 12 or size.Y > 12 or size.Z > 12 then return false end
    local name = safe(function() return part.Name end, "")
    if hasWord(name, BAD_WORDS) then return false end
    local named = hasWord(name, BALL_WORDS)
        or string.find(string.lower(meshInfo(part)), "ball", 1, true) ~= nil
        or safe(function()
            local a = part.Parent
            local depth = 0
            while a and a ~= Workspace and depth < 4 do
                if Players:GetPlayerFromCharacter(a) or a:FindFirstChildOfClass("Humanoid") then
                    return false
                end
                if hasWord(a.Name, BALL_WORDS) then return true end
                a = a.Parent
                depth = depth + 1
            end
            return false
        end, false)
    if inCharacter(part) then return named end
    return named or isSphere(part)
end

local function ballScore(part)
    local score = 0
    local n = string.lower(safe(function() return part.Name end, ""))
    if n == "ball" or n == "volleyball" or n == "bola" then score = score + 8 end
    if safe(function() return part.Anchored end, true) then score = score - 3 else score = score + 6 end
    if safe(function() return part.AssemblyLinearVelocity.Magnitude end, 0) > 0.5 then score = score + 4 end
    if safe(function() return part:IsA("MeshPart") end, false) then score = score + 1 end
    if isSphere(part) then score = score + 3 end
    if safe(function() return part.CanCollide end, true) == false then score = score - 2 end
    return score
end

local function findBall()
    local best, bestScore = nil, -999
    for _, d in ipairs(Workspace:GetDescendants()) do
        if d:IsA("BasePart") and isBallCandidate(d) then
            local s = ballScore(d)
            if s > bestScore then best, bestScore = d, s end
        end
    end
    return best
end

local function describePart(p)
    return safe(function()
        return string.format(
            "%s | %s | size=%.2f,%.2f,%.2f | anch=%s coll=%s touch=%s query=%s | group=%s | vel=%.1f | trans=%.2f | mesh=%s",
            path(p), p.ClassName, p.Size.X, p.Size.Y, p.Size.Z,
            tostring(p.Anchored), tostring(p.CanCollide), tostring(p.CanTouch), tostring(p.CanQuery),
            tostring(p.CollisionGroup), p.AssemblyLinearVelocity.Magnitude, p.Transparency, meshInfo(p))
    end, "?")
end

local function tree(root, maxDepth, maxLines, title, skip)
    w("-- " .. title .. " --")
    skip = skip or {}
    local n, chars = 0, 0
    local function walk(inst, depth)
        for _, c in ipairs(safe(function() return inst:GetChildren() end, {})) do
            if n >= maxLines then return end
            if safe(function() return c:FindFirstChildOfClass("Humanoid") ~= nil end, false) then
                chars = chars + 1                      -- personagens so contam
            elseif skip[c.Name] == "hide" then
                -- some da lista
            else
                n = n + 1
                w(string.rep("  ", depth + 1) .. c.Name .. " [" .. c.ClassName .. "]")
                if depth + 1 < maxDepth and not skip[c.Name] then walk(c, depth + 1) end
            end
        end
    end
    walk(root, 0)
    if chars > 0 then w("  (+" .. chars .. " personagens omitidos)") end
    if n >= maxLines then w("  ... (cortado em " .. maxLines .. " linhas)") end
end

------------------------------------------------------------------------
-- espiao de remotes (so registra o que VOCE dispara, 15s)
------------------------------------------------------------------------
local t0 = os.clock()
local spyActive = false
local spyLog, spyCount = {}, {}
local spyOk = false

-- bolas vivas agora (Models/pecas com nome de bola, fora do lobby/mapa)
local SKIPN = { ["Volleyball Lobby"] = true, Map = true, Effects = true, CutsceneCourt = true, LightingZones = true }
local function liveBalls()
    local out = {}
    for _, d in ipairs(Workspace:GetDescendants()) do
        if (d:IsA("Model") or d:IsA("BasePart")) and hasWord(d.Name, BALL_WORDS) and not hasWord(d.Name, BAD_WORDS) then
            local top = d
            while top.Parent and top.Parent ~= Workspace do top = top.Parent end
            if not SKIPN[top.Name] and not (d.Parent and d.Parent:IsA("Model") and hasWord(d.Parent.Name, BALL_WORDS)) then
                local pos = safe(function() return d:IsA("Model") and d:GetPivot().Position or d.Position end, nil)
                local dist = safe(function()
                    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
                    return hrp and pos and (hrp.Position - pos).Magnitude or nil
                end, nil)
                out[#out + 1] = string.format("%s [%s] pos=%s dist=%s attrs=%s",
                    path(d), d.ClassName,
                    pos and string.format("(%.1f,%.1f,%.1f)", pos.X, pos.Y, pos.Z) or "?",
                    dist and string.format("%.1f", dist) or "?",
                    fmtValue(safe(function() return d:GetAttributes() end, {})))
                if #out >= 4 then break end
            end
        end
    end
    return out
end

local function logCall(remote, method, args)
    local p = path(remote)
    if string.find(p, "BallService", 1, true) then
        pcall(function()
            for _, l in ipairs(liveBalls()) do
                spyLog[#spyLog + 1] = string.format("[%.2fs]    bola viva na hora do remote: %s", os.clock() - t0, l)
            end
        end)
    end
    spyCount[p] = (spyCount[p] or 0) + 1
    if spyCount[p] > 12 then return end
    local parts = {}
    for i = 1, math.min(args.n, 8) do
        parts[#parts + 1] = fmtValue(args[i])
    end
    spyLog[#spyLog + 1] = string.format("[%.2fs] %s:%s(%s)", os.clock() - t0, p, method, table.concat(parts, ", "))
end

if hookmetamethod and getnamecallmethod then
    spyOk = pcall(function()
        local wrap = newcclosure or function(f) return f end
        local old
        old = hookmetamethod(game, "__namecall", wrap(function(self, ...)
            local method = getnamecallmethod()
            if spyActive and (method == "FireServer" or method == "InvokeServer") then
                local args = table.pack(...)
                task.spawn(function() pcall(logCall, self, method, args) end)
            end
            return old(self, ...)
        end))
    end)
end

------------------------------------------------------------------------
-- 1) cabecalho + estrutura
------------------------------------------------------------------------
status("FUSION DUMP · lendo o jogo...")

w("=== FUSION DUMP ===")
w("data: " .. tostring(safe(function() return os.date("%Y-%m-%d %H:%M:%S") end, "?")))
w("placeId: " .. tostring(game.PlaceId) .. " | jobId: " .. tostring(safe(function() return game.JobId end, "")))
w("gravity: " .. tostring(safe(function() return Workspace.Gravity end, "?")))
w("jogador: " .. LP.Name .. " | executor: " .. tostring(safe(function() return identifyexecutor() end, "?")))
w("hookmetamethod: " .. tostring(hookmetamethod ~= nil) .. " | getcustomasset: " .. tostring(getcustomasset ~= nil)
    .. " | writefile: " .. tostring(writefile ~= nil) .. " | Drawing: " .. tostring(Drawing ~= nil))
w("")

cur = struct
tree(Workspace, 2, 70, "workspace (2 niveis)", { Terrain = true, Effects = true, Camera = "hide" })
w("")
tree(RS, 2, 60, "ReplicatedStorage (2 niveis)", { Content = true, Packages = true })
w("")
tree(LP:FindFirstChild("PlayerScripts") or LP, 1, 40, "PlayerScripts")
w("")
tree(LP:FindFirstChild("PlayerGui") or LP, 1, 30, "PlayerGui", { FusionHub = "hide", Leaderboard = "hide" })
w("")
if LP.Character then
end

w("-- todos os remotes do ReplicatedStorage --")
do
    local rc = 0
    for _, d in ipairs(safe(function() return RS:GetDescendants() end, {})) do
        local cls = safe(function() return d.ClassName end, "")
        if cls == "RemoteEvent" or cls == "RemoteFunction" or cls == "UnreliableRemoteEvent" then
            rc = rc + 1
            local p = string.gsub(path(d), "^ReplicatedStorage%.Packages%._Index%..-%.knit%.Services%.", "Svc.")
            if rc <= 200 then w("  " .. p) end
        end
    end
    w("  total: " .. rc)
end
w("")

------------------------------------------------------------------------
-- 2) candidatas a bola
------------------------------------------------------------------------
cur = key
status("FUSION DUMP · procurando a bola...")
w("-- modelos com nome de bola --")
do
    local mc = 0
    for _, d in ipairs(Workspace:GetDescendants()) do
        if d:IsA("Model") and hasWord(d.Name, BALL_WORDS) and not hasWord(d.Name, BAD_WORDS) then
            mc = mc + 1
            if mc <= 4 then
                w("  " .. path(d) .. " | primaryPart=" .. tostring(safe(function() return d.PrimaryPart and d.PrimaryPart.Name end, "nil")))
                local pn = 0
                for _, p in ipairs(d:GetDescendants()) do
                    if p:IsA("BasePart") then
                        pn = pn + 1
                        if pn <= 8 then w("      " .. describePart(p)) end
                    end
                end
                w("      partes: " .. pn)
                w("      atributos: " .. fmtValue(safe(function() return d:GetAttributes() end, {})))
            end
        end
    end
    w("  total: " .. mc)
    w("")
end
local cands, fast = {}, {}
for _, d in ipairs(Workspace:GetDescendants()) do
    if d:IsA("BasePart") then
        if isBallCandidate(d) then cands[#cands + 1] = d end
        local sp = safe(function()
            return (not d.Anchored) and d.AssemblyLinearVelocity.Magnitude or 0
        end, 0)
        if sp > 12 and not inCharacter(d) then fast[#fast + 1] = d end
    end
end
w("-- candidatas a bola: " .. #cands .. " --")
for i = 1, math.min(#cands, 10) do w("  " .. describePart(cands[i])) end
w("-- partes soltas rapidas (fora de personagem): " .. #fast .. " --")
for i = 1, math.min(#fast, 8) do w("  " .. describePart(fast[i])) end
w("")

local ball = findBall()
if ball then
    w("-- BOLA ESCOLHIDA --")
    w("  " .. describePart(ball))
    w("  atributos: " .. fmtValue(safe(function() return ball:GetAttributes() end, {})))
    w("  atributos do pai: " .. fmtValue(safe(function() return ball.Parent:GetAttributes() end, {})))
    w("  filhos:")
    local n = 0
    for _, c in ipairs(safe(function() return ball:GetChildren() end, {})) do
        n = n + 1
        if n <= 20 then w("    " .. c.Name .. " [" .. c.ClassName .. "]") end
    end
    w("")
else
    w("-- NENHUMA BOLA ENCONTRADA (entre numa partida com a bola em jogo) --")
    w("")
end

------------------------------------------------------------------------
-- 3) janela de captura: amostras + toques + remotes
------------------------------------------------------------------------
local samples, touches = {}, {}
local touchConn
if ball then
    touchConn = safe(function()
        return ball.Touched:Connect(function(other)
            if #touches < 30 then
                touches[#touches + 1] = string.format("[%.2fs] %s", os.clock() - t0, path(other))
            end
        end)
    end, nil)
end

spyActive = true
local total = SPY_SECONDS * SAMPLES_PER_SEC
local lastFind = os.clock()
for i = 1, total do
    if i % SAMPLES_PER_SEC == 1 then
        status(string.format("FUSION DUMP · FACA UMA BATIDA NA BOLA · %ds", math.ceil((total - i) / SAMPLES_PER_SEC) + 1))
    end
    if (not ball or not ball.Parent) and os.clock() - lastFind > 1 then
        lastFind = os.clock()
        ball = findBall()
    end
    if ball and ball.Parent and #samples < 70 then
        local line = safe(function()
            local pos, vel = ball.Position, ball.AssemblyLinearVelocity
            local dist = safe(function()
                local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
                return hrp and string.format("%.1f", (hrp.Position - pos).Magnitude) or "?"
            end, "?")
            return string.format("[%.2fs] pos=(%.1f,%.1f,%.1f) vel=(%.1f,%.1f,%.1f) size=%.2f anch=%s distJogador=%s",
                os.clock() - t0, pos.X, pos.Y, pos.Z, vel.X, vel.Y, vel.Z, ball.Size.X, tostring(ball.Anchored), dist)
        end, nil)
        if line then samples[#samples + 1] = line end
    end
    task.wait(1 / SAMPLES_PER_SEC)
end
spyActive = false
if touchConn then pcall(function() touchConn:Disconnect() end) end

w("-- amostras da bola (" .. SPY_SECONDS .. "s) --")
for _, l in ipairs(samples) do w("  " .. l) end
if #samples == 0 then w("  (sem amostras: bola nao encontrada)") end
w("")
w("-- partes que tocaram a bola (Touched) --")
for _, l in ipairs(touches) do w("  " .. l) end
if #touches == 0 then w("  (nenhum toque registrado)") end
w("")
w("-- remotes disparados por voce na janela (espiao " .. (spyOk and "ligado" or "INDISPONIVEL neste executor") .. ") --")
for _, l in ipairs(spyLog) do w("  " .. l) end
if #spyLog == 0 then w("  (nenhum)") end
w("  contagem por remote:")
for p, c in pairs(spyCount) do w("    " .. c .. "x " .. p) end
w("")

------------------------------------------------------------------------
-- 4) teste de resize
------------------------------------------------------------------------
status("FUSION DUMP · testando resize...")
if ball and ball.Parent then
    local okRead, s0 = pcall(function() return ball.Size end)
    if okRead then
        local c0 = safe(function() return ball.Transparency end, 0)
        local okSet = pcall(function()
            ball.Size = s0 * 3
            ball.Transparency = 0.5
        end)
        task.wait(1.2)
        local s1 = safe(function() return ball.Size end, s0)
        local reverted = okSet and math.abs(s1.X - s0.X * 3) > 0.05
        w("-- teste de resize x3 --")
        w(string.format("  aplicou=%s | tamanho antes=%.2f | depois de 1.2s=%.2f (alvo %.2f) | desfeito pelo jogo=%s",
            tostring(okSet), s0.X, s1.X, s0.X * 3, tostring(reverted)))
        pcall(function()
            ball.Size = s0
            ball.Transparency = c0
        end)
        w("  restaurado: " .. tostring(safe(function() return ball.Size end, "?")))
    end
else
    w("-- teste de resize: sem bola --")
end
-- codigo do cliente que fala com o servidor (busca por CreateHitbox)
cur = key
w("")
w("-- codigo do cliente: CreateHitbox --")
status("FUSION DUMP · lendo codigo do jogo...")
do
    w("  decompile=" .. tostring(decompile ~= nil) .. " getloadedmodules=" .. tostring(getloadedmodules ~= nil) .. " getscripts=" .. tostring(getscripts ~= nil))
    local list, seen = {}, {}
    for _, getter in ipairs({ getloadedmodules, getscripts }) do
        if getter then
            for _, sc in ipairs(safe(getter, {})) do
                if not seen[sc] then seen[sc] = true; list[#list + 1] = sc end
            end
        end
    end
    local picks = {}
    for _, sc in ipairs(list) do
        local n = string.lower(safe(function() return sc:GetFullName() end, ""))
        if (string.find(n, "ball", 1, true) or string.find(n, "hit", 1, true) or string.find(n, "controller", 1, true))
            and not string.find(n, "packages._index.gamebeast", 1, true) then
            picks[#picks + 1] = sc
        end
    end
    w("  scripts carregados: " .. #list .. " | filtrados: " .. #picks)
    for i = 1, math.min(#picks, 40) do
        w("    " .. string.gsub(safe(function() return picks[i]:GetFullName() end, "?"), "^ReplicatedStorage%.Packages%._Index%..-%.knit%.", "knit."))
    end
    local budget, hits = 5500, 0
    if decompile then
        for i = 1, math.min(#picks, 30) do
            local okd, src = pcall(decompile, picks[i])
            if okd and type(src) == "string" and string.find(src, "Hitbox", 1, true) then
                local lines = {}
                for ln in string.gmatch(src, "[^\n]*") do lines[#lines + 1] = ln end
                for li, ln in ipairs(lines) do
                    if string.find(ln, "CreateHitbox", 1, true) and budget > 0 then
                        hits = hits + 1
                        w("  >> " .. safe(function() return picks[i].Name end, "?") .. " linha " .. li)
                        for k = math.max(li - 14, 1), math.min(li + 8, #lines) do
                            local t = string.sub(lines[k], 1, 140)
                            budget = budget - #t
                            w("     " .. t)
                        end
                        if hits >= 3 then break end
                    end
                end
            end
            if hits >= 3 or budget <= 0 then break end
            task.wait()
        end
    end
    w("  trechos achados: " .. hits)
end
w("=== FIM ===")

------------------------------------------------------------------------
-- saida
------------------------------------------------------------------------
local MAX = 19000
local top = table.concat(head, "\n") .. "\n" .. table.concat(key, "\n")
local structText = table.concat(struct, "\n")
local fullText = top .. "\n" .. structText
local text = fullText
if #text > MAX then
    local room = math.max(MAX - #top - 80, 0)
    text = top .. "\n" .. string.sub(structText, 1, room) .. "\n... (estrutura cortada; o arquivo fusion_dump.txt tem tudo)"
end
local copied = false
if setclipboard then
    copied = pcall(function() setclipboard(text) end)
end
local saved = false
if writefile then
    saved = pcall(function() writefile("fusion_dump.txt", fullText) end)
end

-- console em pedacos (limite de tamanho por print)
for i = 1, #fullText, 3000 do
    print(string.sub(fullText, i, i + 2999))
end

if copied then
    status("FUSION DUMP · COPIADO! cole no chat")
elseif saved then
    status("FUSION DUMP · salvo em fusion_dump.txt")
else
    status("FUSION DUMP · veja o console (sem clipboard)")
end
task.delay(8, function()
    pcall(function() gui:Destroy() end)
end)
