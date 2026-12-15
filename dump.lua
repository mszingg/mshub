--[[
    FUSION DUMP v2 · Volleyball Legends
    Coleta dados do jogo pra ajustar ESP / Ball Predictor / Hitbox.

    v2: tudo protegido com pcall (nao morre no meio), checa se o arquivo
    foi realmente criado (isfile), detecta bola igual a hitbox do hub
    (nome, model pai, mesh) e mede o resize com tolerancia.
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer

local TEST_RESIZE = true        -- testa aumentar a bola 3x por 1.2s
local DUMP_ALL_PARTS = false    -- true = despeja TODAS as partes do mapa

local out = {}
local function w(s) out[#out + 1] = tostring(s) end

local function safe(fn, default)
    local ok, v = pcall(fn)
    if ok and v ~= nil then return v end
    return default
end

local function path(obj)
    local ok, res = pcall(function()
        local parts = {}
        local o = obj
        local guard = 0
        while o and o ~= game and guard < 40 do
            parts[#parts + 1] = o.Name .. "[" .. o.ClassName .. "]"
            o = o.Parent
            guard = guard + 1
        end
        local inv = {}
        for i = #parts, 1, -1 do
            inv[#inv + 1] = parts[i]
        end
        return table.concat(inv, "/")
    end)
    if ok then return res end
    return "?"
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

local function inCharacter(part)
    return safe(function()
        local m = part:FindFirstAncestorOfClass("Model")
        while m do
            if Players:GetPlayerFromCharacter(m) then return true end
            if m:FindFirstChildOfClass("Humanoid") then return true end
            local p = m.Parent
            m = p and p:FindFirstAncestorOfClass("Model") or nil
        end
        return false
    end, false)
end

local function isSphere(part)
    if part.ClassName ~= "Part" then return false end
    return safe(function() return part.Shape == Enum.PartType.Ball end, false)
end

local function meshInfo(d)
    return safe(function()
        if d:IsA("MeshPart") then return tostring(d.MeshId) end
        local sm = d:FindFirstChildOfClass("SpecialMesh")
        if sm then return tostring(sm.MeshId) end
        return "no"
    end, "erro")
end

local function partLine(d)
    local size = safe(function() return d.Size end, Vector3.zero)
    local pos = safe(function() return d.Position end, Vector3.zero)
    local anch = safe(function() return d.Anchored end, true)
    local vel = safe(function() return d.AssemblyLinearVelocity.Magnitude end, 0)
    local trans = safe(function() return d.Transparency end, 0)
    return string.format(
        "- %s | %s | size=(%.2f,%.2f,%.2f) pos=(%.1f,%.1f,%.1f) anchored=%s vel=%.1f trans=%.2f mesh=%s",
        path(d), safe(function() return d.ClassName end, "?"),
        size.X, size.Y, size.Z,
        pos.X, pos.Y, pos.Z,
        tostring(anch), vel, trans, meshInfo(d)
    )
end

-- mesma regra da hitbox do hub
local function ballScore(part)
    local score = 0
    local n = string.lower(safe(function() return part.Name end, ""))
    if n == "ball" or n == "volleyball" or n == "bola" then score = score + 8 end
    if not safe(function() return part.Anchored end, true) then score = score + 6 end
    if safe(function() return part.AssemblyLinearVelocity.Magnitude end, 0) > 0.5 then
        score = score + 4
    end
    if safe(function() return part:IsA("MeshPart") end, false) then
        score = score + 1
    end
    if isSphere(part) then score = score + 3 end
    if safe(function() return part.CanCollide end, true) == false then
        score = score - 2
    end
    return score
end

local function isBallCandidate(part)
    if not part or not part:IsA("BasePart") then return false end
    if inCharacter(part) then return false end
    if hasWord(safe(function() return part.Name end, ""), BAD_WORDS) then
        return false
    end
    local size = safe(function() return part.Size end, Vector3.zero)
    local small = size.X <= 12 and size.Y <= 12 and size.Z <= 12
    if not small then return false end

    if hasWord(safe(function() return part.Name end, ""), BALL_WORDS) then
        return true
    end

    local mesh = string.lower(meshInfo(part))
    if string.find(mesh, "ball", 1, true) then return true end

    if isSphere(part) then return true end

    return safe(function()
        local a = part.Parent
        local depth = 0
        while a and a ~= Workspace and depth < 4 do
            if hasWord(a.Name, BALL_WORDS) then return true end
            a = a.Parent
            depth = depth + 1
        end
        return false
    end, false)
end

------------------------------------------------------------------------
-- coleta
------------------------------------------------------------------------
w("=== FUSION DUMP v2 ===")
w("data: " .. tostring(safe(function() return os.date("%Y-%m-%d %H:%M:%S") end, "?")))
w("game: " .. tostring(safe(function() return game.Name end, "?")))
w("placeId: " .. tostring(safe(function() return game.PlaceId end, "?")))
w("jobId: " .. tostring(safe(function() return game.JobId end, "")))
w("gravity: " .. tostring(safe(function() return Workspace.Gravity end, "?")))
w("local player: " .. LP.Name .. " (" .. tostring(LP.UserId) .. ")")
w("")

local candidates, small = {}, {}

local buildOk, buildErr = pcall(function()
    --------------------------------------------------------------------
    -- 1) partes candidatas (nome / model pai / mesh)
    --------------------------------------------------------------------
    w("### 1. CANDIDATAS A BOLA (fora de personagem)")
    local total = 0
    for _, d in ipairs(Workspace:GetDescendants()) do
        if d:IsA("BasePart") and isBallCandidate(d) then
            total = total + 1
            candidates[#candidates + 1] = d
            if total <= 40 then
                w(partLine(d))
            end
        end
    end
    w("total: " .. total)
    w("")

    --------------------------------------------------------------------
    -- 2) partes pequenas soltas
    --------------------------------------------------------------------
    w("### 2. PARTES PEQUENAS NAO-ANCORADAS")
    for _, d in ipairs(Workspace:GetDescendants()) do
        if d:IsA("BasePart") and not inCharacter(d)
            and not hasWord(safe(function() return d.Name end, ""), BAD_WORDS) then
            local anch = safe(function() return d.Anchored end, true)
            local size = safe(function() return d.Size end, Vector3.zero)
            local m = math.max(size.X, size.Y, size.Z)
            if not anch and m >= 0.3 and m <= 8 then
                small[#small + 1] = { part = d, m = m }
            end
        end
    end
    table.sort(small, function(a, b) return a.m < b.m end)
    local shown = 0
    for _, item in ipairs(small) do
        shown = shown + 1
        if shown <= 30 then
            w(partLine(item.part))
        end
    end
    w("total: " .. #small)
    w("")

    --------------------------------------------------------------------
    -- 3) models/folders com nome de bola
    --------------------------------------------------------------------
    w("### 3. MODELS/FOLDERS COM NOME DE BOLA")
    local modelCount = 0
    local function scanContainer(root, label)
        for _, d in ipairs(root:GetDescendants()) do
            local okName = safe(function() return d.Name end, "")
            if (d:IsA("Model") or d:IsA("Folder")) and hasWord(okName, BALL_WORDS) then
                modelCount = modelCount + 1
                if modelCount <= 25 then
                    local firstPart = safe(function()
                        return d:FindFirstChildWhichIsA("BasePart", true)
                    end, nil)
                    w("- " .. label .. " " .. path(d)
                        .. " | filhos=" .. tostring(#d:GetChildren())
                        .. " | primeiraParte=" .. (firstPart and path(firstPart) or "nenhuma"))
                end
            end
        end
    end
    pcall(scanContainer, Workspace, "[ws]")
    pcall(scanContainer, ReplicatedStorage, "[rs]")
    w("total: " .. modelCount)
    w("")

    --------------------------------------------------------------------
    -- 4) remotes
    --------------------------------------------------------------------
    w("### 4. REMOTES (ReplicatedStorage)")
    local remoteCount = 0
    for _, d in ipairs(ReplicatedStorage:GetDescendants()) do
        local okClass = safe(function() return d.ClassName end, "")
        if okClass == "RemoteEvent" or okClass == "RemoteFunction"
        or okClass == "UnreliableRemoteEvent" then
            remoteCount = remoteCount + 1
            if remoteCount <= 60 then
                w("- " .. path(d))
            end
        end
    end
    w("total: " .. remoteCount)
    w("")
end)

if not buildOk then
    w("ERRO durante a coleta: " .. tostring(buildErr))
    w("")
end

------------------------------------------------------------------------
-- 5) melhor candidato + teste de resize
------------------------------------------------------------------------
w("### 5. MELHOR CANDIDATO")
local best, bestScore = nil, -999
for _, d in ipairs(candidates) do
    local score = ballScore(d)
    if score > bestScore then
        best, bestScore = d, score
    end
end

if not best and small[1] then
    best = small[1].part
    bestScore = -1
    w("(nenhuma candidata por nome, usando a menor parte solta)")
end

if best then
    local size0 = safe(function() return best.Size end, Vector3.zero)
    w("escolhida: " .. path(best) .. " (score " .. tostring(bestScore) .. ")")
    w("size: " .. tostring(size0))
    w("transparency: " .. tostring(safe(function() return best.Transparency end, "?")))
    w("color: " .. tostring(safe(function() return best.Color end, "?")))
    w("anchored: " .. tostring(safe(function() return best.Anchored end, "?")))

    -- GetNetworkOwner e API server-only: chamar no client da erro e matava o dump
    w("network owner: n/d (API server-only)")

    if TEST_RESIZE then
        local applied = false
        pcall(function()
            best.Size = size0 * 3
            applied = true
        end)
        w("resize aplicado: " .. tostring(applied))
        if applied then
            task.wait(1.2)
            local newSize = safe(function() return best.Size end, size0)
            local diff = (newSize - size0 * 3).Magnitude
            w(string.format("size depois de 1.2s: %s | revertido=%s",
                tostring(newSize), tostring(diff > 0.05)))
            pcall(function() best.Size = size0 end)
            w("size restaurado: " .. tostring(safe(function() return best.Size end, "?")))
        end
    end
else
    w("NENHUMA parte candidata encontrada.")
end
w("")

if DUMP_ALL_PARTS then
    w("### 6. TODAS AS PARTES DO WORKSPACE")
    local total = 0
    for _, d in ipairs(Workspace:GetDescendants()) do
        if d:IsA("BasePart") then
            total = total + 1
            if total <= 5000 then
                w(partLine(d))
            end
        end
    end
    w("total de partes: " .. total)
    w("")
end

w("=== FIM ===")

local text = table.concat(out, "\n")

------------------------------------------------------------------------
-- salvar (verificando de verdade com isfile)
------------------------------------------------------------------------
local attempts = {
    "fusion_dump.txt",
    "/sdcard/Download/fusion_dump.txt",
    "/storage/emulated/0/Download/fusion_dump.txt",
    "/sdcard/Arceus X/Workspace/fusion_dump.txt",
    "/sdcard/Arceus X/workspace/fusion_dump.txt",
}

local saved = {}
local wrote = {}
if writefile then
    for _, p in ipairs(attempts) do
        local okWrite = pcall(function() writefile(p, text) end)
        if okWrite then wrote[#wrote + 1] = p end
        local exists = false
        if isfile then
            exists = safe(function() return isfile(p) end, false)
        end
        if exists then
            saved[#saved + 1] = p
        end
    end
end

if #saved > 0 then
    print("[FUSION DUMP] arquivo confirmado em " .. tostring(#saved) .. " lugar(es)")
elseif #wrote > 0 then
    print("[FUSION DUMP] writefile respondeu OK, mas isfile nao confirmou:")
    for _, p in ipairs(wrote) do print("  -> " .. p) end
else
    print("[FUSION DUMP] nao consegui salvar arquivo")
end

if #saved == 0 and #wrote == 0 then
    print("[FUSION DUMP] writefile nao funcionou neste executor. resumo:")
    print("  candidatas: " .. tostring(#candidates) .. " | soltas: " .. tostring(#small))
    if best then
        print("  melhor: " .. path(best))
        print("  size: " .. tostring(safe(function() return best.Size end, "?")))
    end
end

if setclipboard then
    local okClip = pcall(function() setclipboard(text) end)
    if okClip then
        print("[FUSION DUMP] texto copiado (cole no chat)")
    end
end

print("[FUSION DUMP] pronto")
