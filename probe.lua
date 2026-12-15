-- Fusion probe (gravador): descobre como entrar na partida (circulo -> time/posicao) e como o jogo rebate.
-- Rode no lobby, entre no circulo, escolha time e posicao e, se der, rebata a bola. O probe grava tudo por
-- ~2 min (contador na tela) e copia um resumo. O completo fica em fusion_probe.txt / fusion_probe_resumo.txt
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local CAS = game:GetService("ContextActionService")
local Workspace = game:GetService("Workspace")
local LP = Players.LocalPlayer
local GENV = (getgenv and getgenv()) or _G
local SECONDS = tonumber(GENV.FUSION_PROBE_SECONDS) or 120

local function safe(f, d) local ok, r = pcall(f) if ok and r ~= nil then return r end return d end
local function path(i) return safe(function() return i:GetFullName() end, "?") end
local function cut(s, n) s = tostring(s) if #s > n then return string.sub(s, 1, n) .. "~" end return s end
local SEC, ORDER = {}, { "head", "spy", "touch", "gui", "snap", "A", "B", "C", "D", "E", "F" }
for _, k in ipairs(ORDER) do SEC[k] = {} end
local function W(k, s) local t = SEC[k] t[#t + 1] = tostring(s) end
local t0 = os.clock()
local function tm() return string.format("[%.1fs]", os.clock() - t0) end

-- valor -> texto curto (instancias viram caminho)
local function fmt(v, depth)
    depth = depth or 0
    local ty = typeof(v)
    if ty == "string" then return "'" .. cut(v, 60) .. "'" end
    if ty == "Instance" then return "<" .. v.ClassName .. " " .. cut(path(v), 90) .. ">" end
    if ty == "table" then
        if depth >= 2 then return "{..}" end
        local parts, n = {}, 0
        for k, x in pairs(v) do
            n = n + 1
            if n > 10 then parts[#parts + 1] = "..." break end
            parts[#parts + 1] = tostring(k) .. "=" .. fmt(x, depth + 1)
        end
        return "{" .. table.concat(parts, ", ") .. "}"
    end
    return cut(tostring(v), 60)
end

------------------------------------------------------------------------
-- aviso na tela (contador)
------------------------------------------------------------------------
local gui, label
pcall(function()
    gui = Instance.new("ScreenGui")
    gui.Name = "FusionProbe"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 999
    label = Instance.new("TextLabel")
    label.Size = UDim2.new(0, 320, 0, 54)
    label.Position = UDim2.new(0, 10, 0, 70)
    label.BackgroundColor3 = Color3.fromRGB(20, 12, 36)
    label.BackgroundTransparency = 0.2
    label.TextColor3 = Color3.new(1, 1, 1)
    label.TextSize = 13
    label.TextWrapped = true
    label.Font = Enum.Font.GothamMedium
    label.Text = "FUSION PROBE · iniciando..."
    label.Parent = gui
    local ok = pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
    if not ok or not gui.Parent then gui.Parent = LP:WaitForChild("PlayerGui") end
end)
local function status(s) if label then pcall(function() label.Text = s end) end end

------------------------------------------------------------------------
-- gravadores: remotes, toques do personagem, mudancas de interface
------------------------------------------------------------------------
local spyOn, spyN, spyCount = true, 0, {}
if hookmetamethod and getnamecallmethod then
    pcall(function()
        local wrap = newcclosure or function(f) return f end
        local old
        old = hookmetamethod(game, "__namecall", wrap(function(self, ...)
            local method = getnamecallmethod()
            if spyOn and (method == "FireServer" or method == "InvokeServer") then
                local args = table.pack(...)
                task.spawn(function()
                    pcall(function()
                        local p = path(self)
                        spyCount[p] = (spyCount[p] or 0) + 1
                        if spyCount[p] <= 6 and spyN < 80 then
                            spyN = spyN + 1
                            local parts = {}
                            for i = 1, math.min(args.n, 8) do parts[#parts + 1] = fmt(args[i]) end
                            W("spy", string.format("%s %s:%s(%s)", tm(), cut(p, 110), method, table.concat(parts, ", ")))
                        end
                    end)
                end)
            end
            return old(self, ...)
        end))
    end)
end

local touchSeen, conns = {}, {}
local function watchChar(c)
    local hrp = c and c:WaitForChild("HumanoidRootPart", 5)
    if not hrp then return end
    conns[#conns + 1] = hrp.Touched:Connect(function(part)
        local p = path(part)
        if not touchSeen[p] and not string.find(p, LP.Name, 1, true) then
            touchSeen[p] = true
            if #SEC.touch < 40 then
                local pos = part.Position
                W("touch", string.format("%s toquei %s @%.0f,%.0f,%.0f", tm(), cut(p, 110), pos.X, pos.Y, pos.Z))
            end
        end
    end)
end
if LP.Character then task.spawn(watchChar, LP.Character) end
conns[#conns + 1] = LP.CharacterAdded:Connect(function(c) task.spawn(watchChar, c) end)

local guiSeen = {}
local function enabledGuis()
    local set = {}
    for _, g in ipairs(LP.PlayerGui:GetChildren()) do
        if g:IsA("ScreenGui") and g.Enabled and g.Name ~= "FusionHub" and g.Name ~= "FusionProbe" then set[g.Name] = true end
    end
    return set
end
guiSeen = enabledGuis()

local function visibleButtons(limit)
    local out = {}
    for _, g in ipairs(LP.PlayerGui:GetDescendants()) do
        if g:IsA("GuiButton") and g.Visible then
            local sg = g:FindFirstAncestorOfClass("ScreenGui")
            if sg and sg.Enabled and sg.Name ~= "FusionHub" and sg.Name ~= "FusionProbe" then
                local t = g:IsA("TextButton") and g.Text or ""
                if t == "" then
                    local tl = g:FindFirstChildWhichIsA("TextLabel", true)
                    t = tl and tl.Text or ""
                end
                out[#out + 1] = string.format("%s '%s'", cut(path(g), 100), cut(t, 28))
                if #out >= limit then break end
            end
        end
    end
    return out
end

------------------------------------------------------------------------
-- A..E) varredura estatica
------------------------------------------------------------------------
W("head", "=== FUSION PROBE ===")
W("head", "jogador=" .. LP.Name .. " | placeId=" .. tostring(game.PlaceId) .. " | decompile=" .. tostring(decompile ~= nil)
    .. " | hook=" .. tostring(hookmetamethod ~= nil) .. " | gravando=" .. SECONDS .. "s")
local hrp0 = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
if hrp0 then
    pcall(function() W("head", string.format("pos inicial=%.0f,%.0f,%.0f", hrp0.Position.X, hrp0.Position.Y, hrp0.Position.Z)) end)
end

status("FUSION PROBE · lendo o mapa...")
local nA = 0
for _, d in ipairs(Workspace:GetDescendants()) do
    if d:IsA("ProximityPrompt") or d:IsA("ClickDetector") then
        nA = nA + 1
        if nA <= 30 then
            local extra = ""
            if d:IsA("ProximityPrompt") then
                extra = string.format(" acao='%s' obj='%s' hold=%.1f", d.ActionText, d.ObjectText, d.HoldDuration)
            end
            W("A", cut(path(d), 120) .. extra)
        end
    end
end
W("A", "total=" .. nA)

-- circulos do lobby: partes com TouchInterest (Interactables)
local lobby = Workspace:FindFirstChild("Volleyball Lobby")
local inter = lobby and lobby:FindFirstChild("Interactables")
if inter then
    for _, c in ipairs(inter:GetChildren()) do
        local pos = safe(function() return c:IsA("Model") and c:GetPivot().Position or c.Position end, nil)
        local nTouch = 0
        for _, d in ipairs(c:GetDescendants()) do
            if d:IsA("TouchTransmitter") then nTouch = nTouch + 1 end
        end
        W("B", string.format("Interactables.%s [%s] toques=%d %s", c.Name, c.ClassName, nTouch,
            pos and string.format("@%.0f,%.0f,%.0f", pos.X, pos.Y, pos.Z) or ""))
    end
else
    W("B", "Volleyball Lobby.Interactables nao encontrado")
end
local nB, seenB = 0, {}
for _, d in ipairs(Workspace:GetDescendants()) do
    local n = string.lower(d.Name)
    if (string.find(n, "pod", 1, true) or string.find(n, "queue", 1, true) or string.find(n, "court", 1, true) or string.find(n, "team", 1, true))
    and not string.find(n, "podium", 1, true) then
        local key = path(d.Parent or d) .. "/" .. d.Name
        if not seenB[key] then
            seenB[key] = true
            nB = nB + 1
            if nB <= 25 then W("B", cut(path(d), 110) .. " [" .. d.ClassName .. "]") end
        end
    end
end

local Knit = safe(function() return require(RS.Packages.Knit) end, nil)
W("C", "knit=" .. tostring(Knit ~= nil))
for _, svcName in ipairs({ "PodService", "GameService" }) do
    local svc = Knit and safe(function() return Knit.GetService(svcName) end, nil)
    if svc then
        local names = {}
        for k, v in pairs(svc) do names[#names + 1] = k .. ":" .. type(v) end
        table.sort(names)
        W("C", svcName .. " -> " .. cut(table.concat(names, " "), 500))
    end
end
local podSvc = Knit and safe(function() return Knit.GetService("PodService") end, nil)
if podSvc and podSvc.Pods and podSvc.Pods.Get then
    local ok, pods = pcall(function() return podSvc.Pods:Get() end)
    if ok and type(pods) == "table" then
        local n = 0
        for k, v in pairs(pods) do
            n = n + 1
            if n <= 4 then W("C", "pod[" .. tostring(k) .. "] " .. cut(fmt(v), 260)) end
        end
        W("C", "pods=" .. n)
    end
end

local nD = 0
for name, info in pairs(safe(function() return CAS:GetAllBoundActionInfo() end, {})) do
    nD = nD + 1
    if nD <= 30 then
        local ins = {}
        for _, i in ipairs(info.inputTypes or {}) do ins[#ins + 1] = tostring(i) end
        W("D", string.format("%s | %s", name, cut(table.concat(ins, ","), 70)))
    end
end
W("D", "total=" .. nD)
for _, l in ipairs(visibleButtons(40)) do W("E", l) end

------------------------------------------------------------------------
-- gravacao com contador
------------------------------------------------------------------------
local tEnd = os.clock() + SECONDS
while os.clock() < tEnd do
    local left = math.ceil(tEnd - os.clock())
    status(string.format("FUSION PROBE · gravando %ds\nVa ao circulo, escolha TIME e POSICAO e rebata a bola", left))
    local now = enabledGuis()
    for n in pairs(now) do if not guiSeen[n] then W("gui", tm() .. " tela abriu: " .. n) end end
    for n in pairs(guiSeen) do if not now[n] then W("gui", tm() .. " tela fechou: " .. n) end end
    guiSeen = now
    -- foto dos botoes quando aparece tela nova
    task.wait(1.5)
end
spyOn = false
for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
for _, l in ipairs(visibleButtons(60)) do W("snap", l) end
local counts = {}
for p, n in pairs(spyCount) do counts[#counts + 1] = string.format("%s x%d", cut(p, 80), n) end
table.sort(counts)
W("spy", "-- contagem por remote: " .. cut(table.concat(counts, " | "), 1500))

------------------------------------------------------------------------
-- F) codigo dos modulos relevantes
------------------------------------------------------------------------
status("FUSION PROBE · lendo codigo do jogo...")
local list, seen = {}, {}
for _, getter in ipairs({ getloadedmodules, getscripts }) do
    if getter then
        for _, sc in ipairs(safe(getter, {})) do
            if not seen[sc] then seen[sc] = true list[#list + 1] = sc end
        end
    end
end
local TIERS = { "pod", "joinidle", "actions.binding", "actions.move.jump", "actions.move.dive", "gamecontroller.actions", "controllers.gamecontroller" }
local picks, picked = {}, {}
for _, tier in ipairs(TIERS) do
    for _, sc in ipairs(list) do
        local n = string.lower(path(sc))
        if not picked[sc] and string.find(n, tier, 1, true) and not string.find(n, "packages._index", 1, true)
        and not string.find(n, "domove", 1, true) and not string.find(n, "podium", 1, true) then
            picked[sc] = true
            picks[#picks + 1] = sc
            if #picks >= 12 then break end
        end
    end
    if #picks >= 12 then break end
end
local KEYS = { "requestqueue", "requestleave", "teamlock", "pods", "bindaction", "registeraction", "actionname",
    "spike", "bump", "jumpset", "forceinteract", "teleport", "queue", "position", "team" }
local full = {}
for _, sc in ipairs(picks) do
    local name = path(sc)
    local ok, src = pcall(decompile, sc)
    if ok and type(src) == "string" then
        full[#full + 1] = "-- " .. name .. "\n" .. src
        local lines = {}
        for ln in string.gmatch(src, "[^\n]*") do lines[#lines + 1] = ln end
        W("F", "### " .. name .. " (" .. #lines .. " linhas)")
        local used, last = 0, 0
        for i, ln in ipairs(lines) do
            local low = string.lower(ln)
            for _, k in ipairs(KEYS) do
                if string.find(low, k, 1, true) and not string.find(low, "upvalues:", 1, true) then
                    local t = cut(string.gsub(ln, "^%s+", ""), 110)
                    used = used + #t + 8
                    if used <= 900 and i > last then W("F", string.format("%4d| %s", i, t)) last = i end
                    break
                end
            end
            if used > 900 then break end
        end
    end
    task.wait()
end

local parts = {}
for _, k in ipairs(ORDER) do
    if #SEC[k] > 0 then
        parts[#parts + 1] = (k == "head" and "" or ("## " .. k)) 
        for _, l in ipairs(SEC[k]) do parts[#parts + 1] = l end
    end
end
parts[#parts + 1] = "=== FIM ==="
local text = table.concat(parts, "\n")
pcall(function() writefile("fusion_probe.txt", table.concat(full, "\n\n")) end)
pcall(function() writefile("fusion_probe_resumo.txt", text) end)
if #text > 19000 then text = string.sub(text, 1, 19000) end
local copied = pcall(function() setclipboard(text) end)
status("FUSION PROBE · pronto! copiado=" .. tostring(copied) .. "\nCole aqui no chat (ou anexe fusion_probe_resumo.txt)")
print("[FUSION] probe pronto; copiado=" .. tostring(copied))
task.delay(12, function() if gui then pcall(function() gui:Destroy() end) end end)
