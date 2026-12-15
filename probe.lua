-- Fusion probe: coleta o que falta pro Auto farm (fila/pods do lobby + como o jogo dispara bump/set/spike)
-- Roda no LOBBY (e, se der, de novo durante uma partida). Copia um resumo e salva o completo em fusion_probe.txt
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local CAS = game:GetService("ContextActionService")
local Workspace = game:GetService("Workspace")
local LP = Players.LocalPlayer
local out, full = {}, {}
local function w(s) out[#out + 1] = tostring(s) end
local function safe(f, d) local ok, r = pcall(f) if ok and r ~= nil then return r end return d end
local function path(i) return safe(function() return i:GetFullName() end, "?") end
local function cut(s, n) s = tostring(s) if #s > n then return string.sub(s, 1, n) .. "~" end return s end

w("=== FUSION PROBE ===")
w("jogador=" .. LP.Name .. " | decompile=" .. tostring(decompile ~= nil) .. " | placeId=" .. tostring(game.PlaceId))
local ch = LP.Character
local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
if hrp then pcall(function() w(string.format("pos=%.0f,%.0f,%.0f", hrp.Position.X, hrp.Position.Y, hrp.Position.Z)) end) end

-- A) prompts / cliques / toques do lobby (entradas de fila)
w("")
w("## A) interativos (ProximityPrompt / ClickDetector) no Workspace")
local nA = 0
for _, d in ipairs(Workspace:GetDescendants()) do
    if d:IsA("ProximityPrompt") or d:IsA("ClickDetector") then
        nA = nA + 1
        if nA <= 40 then
            local extra = ""
            if d:IsA("ProximityPrompt") then
                extra = string.format(" acao='%s' obj='%s' hold=%.1f dist=%.0f", d.ActionText, d.ObjectText, d.HoldDuration, d.MaxActivationDistance)
            end
            local par = d.Parent
            local pos = par and par:IsA("BasePart") and par.Position
            w(string.format("%s%s%s", cut(path(d), 120), extra, pos and string.format(" @%.0f,%.0f,%.0f", pos.X, pos.Y, pos.Z) or ""))
        end
    end
end
w("total=" .. nA)

-- B) objetos com "pod"/"queue"/"court" no nome
w("")
w("## B) objetos pod/queue/court (Workspace)")
local nB, seenB = 0, {}
for _, d in ipairs(Workspace:GetDescendants()) do
    local n = string.lower(d.Name)
    if (string.find(n, "pod", 1, true) or string.find(n, "queue", 1, true) or string.find(n, "court", 1, true)) and not string.find(n, "podium", 1, true) then
        local p = d.Parent and path(d.Parent) or ""
        local key = p .. "/" .. d.Name
        if not seenB[key] then
            seenB[key] = true
            nB = nB + 1
            if nB <= 30 then
                local attrs = {}
                for k, v in pairs(safe(function() return d:GetAttributes() end, {})) do attrs[#attrs + 1] = k .. "=" .. tostring(v) end
                w(string.format("%s [%s] %s", cut(path(d), 110), d.ClassName, cut(table.concat(attrs, ","), 90)))
            end
        end
    end
end
w("total=" .. nB)

-- C) Knit PodService / GameService no cliente
w("")
w("## C) Knit (cliente)")
local Knit = safe(function() return require(RS.Packages.Knit) end, nil)
w("knit=" .. tostring(Knit ~= nil))
for _, svcName in ipairs({ "PodService", "GameService", "PartyService" }) do
    local svc = Knit and safe(function() return Knit.GetService(svcName) end, nil)
    if svc then
        local names = {}
        for k, v in pairs(svc) do names[#names + 1] = k .. ":" .. type(v) end
        table.sort(names)
        w(svcName .. " -> " .. cut(table.concat(names, " "), 700))
    else
        w(svcName .. " -> (nao obtido)")
    end
end
local podSvc = Knit and safe(function() return Knit.GetService("PodService") end, nil)
if podSvc and podSvc.Pods and podSvc.Pods.Get then
    local ok, pods = pcall(function() return podSvc.Pods:Get() end)
    if ok and type(pods) == "table" then
        local n = 0
        for k, v in pairs(pods) do
            n = n + 1
            if n <= 6 then
                local parts = {}
                if type(v) == "table" then
                    for kk, vv in pairs(v) do
                        if type(vv) ~= "table" then parts[#parts + 1] = tostring(kk) .. "=" .. cut(vv, 24)
                        else parts[#parts + 1] = tostring(kk) .. "={..}" end
                    end
                end
                w("pod[" .. tostring(k) .. "] " .. cut(table.concat(parts, " "), 200))
            end
        end
        w("pods=" .. n)
    else
        w("Pods:Get falhou")
    end
end

-- D) acoes registradas no ContextActionService
w("")
w("## D) ContextActionService (acoes ligadas)")
local bound = safe(function() return CAS:GetAllBoundActionInfo() end, {})
local nD = 0
for name, info in pairs(bound) do
    nD = nD + 1
    if nD <= 40 then
        local ins = {}
        for _, i in ipairs(info.inputTypes or {}) do ins[#ins + 1] = tostring(i) end
        w(string.format("%s | stack=%s | %s", name, tostring(info.stackOrder), cut(table.concat(ins, ","), 80)))
    end
end
w("total=" .. nD)

-- E) botoes na tela (mobile)
w("")
w("## E) botoes visiveis no PlayerGui")
local nE = 0
for _, g in ipairs(LP.PlayerGui:GetDescendants()) do
    if (g:IsA("TextButton") or g:IsA("ImageButton")) and g.Visible then
        local gui = g:FindFirstAncestorOfClass("ScreenGui")
        if gui and gui.Enabled then
            local t = g:IsA("TextButton") and g.Text or ""
            local nm = string.lower(g.Name .. " " .. t)
            if string.find(nm, "play", 1, true) or string.find(nm, "queue", 1, true) or string.find(nm, "join", 1, true)
            or string.find(nm, "ready", 1, true) or string.find(nm, "start", 1, true) or string.find(nm, "bump", 1, true)
            or string.find(nm, "set", 1, true) or string.find(nm, "spike", 1, true) or string.find(nm, "dive", 1, true)
            or string.find(nm, "jump", 1, true) or string.find(nm, "serve", 1, true) or string.find(nm, "ranked", 1, true)
            or string.find(nm, "match", 1, true) then
                nE = nE + 1
                if nE <= 40 then w(string.format("%s '%s'", cut(path(g), 110), cut(t, 24))) end
            end
        end
    end
end
w("total=" .. nE)

-- F) codigo dos modulos relevantes
w("")
w("## F) codigo (resumo; o completo vai em fusion_probe.txt)")
local list, seen = {}, {}
for _, getter in ipairs({ getloadedmodules, getscripts }) do
    if getter then
        for _, sc in ipairs(safe(getter, {})) do
            if not seen[sc] then seen[sc] = true list[#list + 1] = sc end
        end
    end
end
w("modulos=" .. #list)
local TIERS = {
    { "pod" }, { "joinidle" }, { "actions.binding" }, { "actions.move.jump" }, { "actions.move.dive" },
    { "gamecontroller.actions" }, { "controllers.gamecontroller" },
}
local picks, picked = {}, {}
for _, tier in ipairs(TIERS) do
    for _, sc in ipairs(list) do
        local n = string.lower(path(sc))
        if not picked[sc] and string.find(n, tier[1], 1, true)
        and not string.find(n, "packages._index", 1, true) and not string.find(n, "domove", 1, true)
        and not string.find(n, "podium", 1, true) then
            picked[sc] = true
            picks[#picks + 1] = sc
            if #picks >= 14 then break end
        end
    end
    if #picks >= 14 then break end
end
local KEYS = { "requestqueue", "requestleave", "teamlock", "pods", "bindaction", "createaction", "registeraction", "actionname",
    "domove", "spike", "bump", "jumpset", "forceinteract", "contextaction", "inputbegan", "teleport", "queue", "ignoreserver" }
for _, sc in ipairs(picks) do
    local name = path(sc)
    local ok, src = pcall(decompile, sc)
    if ok and type(src) == "string" then
        full[#full + 1] = "-- " .. name .. "\n" .. src
        local lines = {}
        for ln in string.gmatch(src, "[^\n]*") do lines[#lines + 1] = ln end
        w("")
        w("### " .. name .. " (" .. #lines .. " linhas)")
        local used, last = 0, 0
        for i, ln in ipairs(lines) do
            local low = string.lower(ln)
            for _, k in ipairs(KEYS) do
                if string.find(low, k, 1, true) and not string.find(low, "upvalues:", 1, true) then
                    for j = math.max(i - 1, last + 1), math.min(i + 1, #lines) do
                        local t = string.gsub(lines[j], "^%s+", "")
                        t = cut(t, 120)
                        used = used + #t + 8
                        if used <= 1300 then w(string.format("%4d| %s", j, t)) end
                    end
                    last = math.min(i + 1, #lines)
                    break
                end
            end
            if used > 1300 then w("  ... (cortado)") break end
        end
    else
        w("### " .. name .. " (decompile falhou)")
    end
    task.wait()
end
w("=== FIM ===")

local text = table.concat(out, "\n")
pcall(function() writefile("fusion_probe.txt", table.concat(full, "\n\n")) end)
pcall(function() writefile("fusion_probe_resumo.txt", text) end)
if #text > 19000 then text = string.sub(text, 1, 19000) end
local copied = pcall(function() setclipboard(text) end)
print("[FUSION] probe pronto; copiado=" .. tostring(copied) .. " | arquivos fusion_probe.txt / fusion_probe_resumo.txt")
