--[[
    FUSION DUMP · Volleyball Legends
    Coleta dados do jogo pra ajustar ESP / Ball Predictor / Hitbox.
    Rode no Arceus X, depois o arquivo fica em Downloads:
        /sdcard/Download/fusion_dump.txt
    Se nao criar la, ele salva no workspace do executor
    (ex: /sdcard/Arceus X/workspace/fusion_dump.txt).
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer

-- se quiser testar redimensionar a bola de verdade, deixa true
local TEST_RESIZE = true

-- true = despeja TODAS as partes do mapa (arquivo fica enorme)
local DUMP_ALL_PARTS = false

local out = {}
local function w(s) out[#out + 1] = s end

local function path(obj)
    local parts = {}
    local o = obj
    while o and o ~= game do
        parts[#parts + 1] = o.Name .. "[" .. o.ClassName .. "]"
        o = o.Parent
    end
    local inv = {}
    for i = #parts, 1, -1 do
        inv[#inv + 1] = parts[i]
    end
    return table.concat(inv, "/")
end

local BALL_WORDS = { "ball", "volley", "bola", "sphere", "esfera", "vball" }

local function hasBallWord(name)
    local n = string.lower(tostring(name or ""))
    for _, word in ipairs(BALL_WORDS) do
        if string.find(n, word, 1, true) then return true end
    end
    return false
end

local function inCharacter(part)
    local m = part:FindFirstAncestorOfClass("Model")
    while m do
        if Players:GetPlayerFromCharacter(m) then return true end
        local p = m.Parent
        m = p and p:FindFirstAncestorOfClass("Model") or nil
    end
    return false
end

local function partLine(d)
    local mesh = "no"
    if d:IsA("MeshPart") then
        mesh = tostring(d.MeshId)
    else
        local sm = d:FindFirstChildOfClass("SpecialMesh")
        if sm then mesh = tostring(sm.MeshId) end
    end
    return string.format(
        "- %s | %s | size=(%.2f,%.2f,%.2f) pos=(%.1f,%.1f,%.1f) anchored=%s vel=%.1f trans=%.2f mesh=%s",
        path(d), d.ClassName,
        d.Size.X, d.Size.Y, d.Size.Z,
        d.Position.X, d.Position.Y, d.Position.Z,
        tostring(d.Anchored),
        d.AssemblyLinearVelocity.Magnitude,
        d.Transparency,
        mesh
    )
end

w("=== FUSION DUMP ===")
w("data: " .. os.date("%Y-%m-%d %H:%M:%S"))
w("game: " .. tostring(game.Name))
w("placeId: " .. tostring(game.PlaceId))
w("jobId: " .. tostring(game.JobId))
w("gravity: " .. tostring(Workspace.Gravity))
w("local player: " .. LP.Name .. " (" .. tostring(LP.UserId) .. ")")
w("")

------------------------------------------------------------------------
-- 1) partes com nome de bola
------------------------------------------------------------------------
w("### 1. PARTES COM NOME DE BOLA (fora de personagem)")
local namedCount = 0
local candidates = {}

for _, d in ipairs(Workspace:GetDescendants()) do
    if d:IsA("BasePart") and hasBallWord(d.Name) and not inCharacter(d) then
        namedCount = namedCount + 1
        candidates[#candidates + 1] = d
        if namedCount <= 40 then
            w(partLine(d))
        end
    end
end
w("total: " .. namedCount)
w("")

------------------------------------------------------------------------
-- 2) partes pequenas soltas (sem nome de bola) - top 30
------------------------------------------------------------------------
w("### 2. PARTES PEQUENAS NAO-ANCORADAS (possivel bola com outro nome)")
local small = {}
for _, d in ipairs(Workspace:GetDescendants()) do
    if d:IsA("BasePart") and not inCharacter(d) and not d.Anchored then
        local m = math.max(d.Size.X, d.Size.Y, d.Size.Z)
        if m <= 8 and m >= 0.3 then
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

------------------------------------------------------------------------
-- 3) models/folders com nome de bola
------------------------------------------------------------------------
w("### 3. MODELS/FOLDERS COM NOME DE BOLA")
local modelCount = 0
local function scanContainer(root, label)
    for _, d in ipairs(root:GetDescendants()) do
        if (d:IsA("Model") or d:IsA("Folder")) and hasBallWord(d.Name) then
            modelCount = modelCount + 1
            if modelCount <= 25 then
                local firstPart = d:FindFirstChildWhichIsA("BasePart", true)
                w("- " .. label .. " " .. path(d)
                    .. " | filhos=" .. tostring(#d:GetChildren())
                    .. " | primeiraParte=" .. (firstPart and firstPart:GetFullName() or "nenhuma"))
            end
        end
    end
end
scanContainer(Workspace, "[ws]")
scanContainer(ReplicatedStorage, "[rs]")
w("total: " .. modelCount)
w("")

------------------------------------------------------------------------
-- 4) remotes (pra depois achar o remote do spike)
------------------------------------------------------------------------
w("### 4. REMOTES (ReplicatedStorage)")
local remoteCount = 0
for _, d in ipairs(ReplicatedStorage:GetDescendants()) do
    if d:IsA("RemoteEvent") or d:IsA("RemoteFunction")
        or d:IsA("UnreliableRemoteEvent") then
        remoteCount = remoteCount + 1
        if remoteCount <= 60 then
            w("- " .. path(d))
        end
    end
end
w("total: " .. remoteCount)
w("")

------------------------------------------------------------------------
-- 5) melhor candidato + teste de resize
------------------------------------------------------------------------
w("### 5. MELHOR CANDIDATO (a mesma regra da hitbox)")
local best, bestScore = nil, -999
for _, d in ipairs(candidates) do
    local score = 0
    local n = string.lower(d.Name)
    if n == "ball" or n == "volleyball" or n == "bola" then score = score + 8 end
    if not d.Anchored then score = score + 6 end
    if d.AssemblyLinearVelocity.Magnitude > 0.5 then score = score + 4 end
    if d:IsA("MeshPart") then score = score + 1 end
    if score > bestScore then
        best, bestScore = d, score
    end
end

if not best then
    w("nenhum candidato encontrado por nome.")
    -- usa a menor parte solta como tentativa
    if small[1] then best = small[1].part end
end

if best then
    w("escolhida: " .. path(best) .. " (score " .. tostring(bestScore) .. ")")
    w("size original: " .. tostring(best.Size))
    w("transparency original: " .. tostring(best.Transparency))
    w("color original: " .. tostring(best.Color))
    w("anchored: " .. tostring(best.Anchored))
    w("network owner: " .. tostring(best:GetNetworkOwner() and best:GetNetworkOwner().Name or "servidor"))

    if TEST_RESIZE then
        local original = best.Size
        local ok = pcall(function()
            best.Size = original * 3
        end)
        w("teste resize: aplicado=" .. tostring(ok))
        task.wait(1.2)
        w("size depois de 1.2s: " .. tostring(best.Size)
            .. " (revertido=" .. tostring(best.Size ~= original * 3) .. ")")
        pcall(function() best.Size = original end)
        w("size restaurado: " .. tostring(best.Size))
    end
else
    w("NENHUMA parte candidata. manda esse dump mesmo assim.")
end

------------------------------------------------------------------------
-- 6) todas as partes (opcional)
------------------------------------------------------------------------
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

w("")
w("=== FIM ===")

local text = table.concat(out, "\n")

------------------------------------------------------------------------
-- salvar
------------------------------------------------------------------------
local savedTo = {}
local paths = {
    "fusion_dump.txt",
    "/sdcard/Download/fusion_dump.txt",
    "/storage/emulated/0/Download/fusion_dump.txt",
    "/sdcard/Arceus X/workspace/fusion_dump.txt",
}

if writefile then
    for _, p in ipairs(paths) do
        local ok = pcall(function()
            writefile(p, text)
        end)
        if ok then
            savedTo[#savedTo + 1] = p
        end
    end
end

print("[FUSION DUMP] " .. tostring(#savedTo) .. " arquivo(s) salvo(s):")
for _, p in ipairs(savedTo) do
    print("  -> " .. p)
end

if #savedTo == 0 then
    print("[FUSION DUMP] nao consegui salvar. conteudo abaixo:")
    print(text)
end

if setclipboard then
    pcall(function()
        setclipboard(text)
        print("[FUSION DUMP] copiado pra area de transferencia")
    end)
end

print("[FUSION DUMP] pronto. volta pro chat e diz que rodou.")
