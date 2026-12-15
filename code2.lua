-- Fusion code reader: le o codigo do jogo que mexe com a bola (Arceus X: decompile)
local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local out = {}
local function w(s) out[#out + 1] = tostring(s) end
local function safe(f, d) local ok, r = pcall(f) if ok and r ~= nil then return r end return d end

local TARGETS = { "common.physics", "tools.hitbox", "configuration.game" }
local KEYS = { "hitbox", "interact", "createhitbox", "magnitude", "radius", "range", "distance", "reach", "client_ball", "serverid" }

local list, seen = {}, {}
for _, getter in ipairs({ getloadedmodules, getscripts }) do
    if getter then
        for _, sc in ipairs(safe(getter, {})) do
            if not seen[sc] then seen[sc] = true list[#list + 1] = sc end
        end
    end
end
w("=== FUSION CODE 2 ===")
w("decompile=" .. tostring(decompile ~= nil) .. " scripts=" .. #list)

local picks = {}
for _, sc in ipairs(list) do
    local n = string.lower(safe(function() return sc:GetFullName() end, ""))
    for _, t in ipairs(TARGETS) do
        if string.find(n, t, 1, true) and not string.find(n, "packages._index", 1, true) then
            picks[#picks + 1] = sc break
        end
    end
    if #picks >= 14 then break end
end
w("alvos: " .. #picks)

local full, budget = {}, 17000
for _, sc in ipairs(picks) do
    local name = safe(function() return sc:GetFullName() end, "?")
    local ok, src = pcall(decompile, sc)
    if ok and type(src) == "string" then
        full[#full + 1] = "-- " .. name .. "\n" .. src
        local lines = {}
        for ln in string.gmatch(src, "[^\n]*") do lines[#lines + 1] = ln end
        w("")
        w("## " .. name .. " (" .. #lines .. " linhas)")
        local used = 0
        for i, ln in ipairs(lines) do
            if ln ~= "" and not string.find(ln, "upvalues:", 1, true) then
                local t = string.sub(ln, 1, 140)
                used = used + #t + 1
                if used > 6000 then w("  ... (cortado; fusion_code2.txt tem tudo)") break end
                w(string.format("%4d| %s", i, t))
            end
        end
        local last = 0
        for i, ln in ipairs({}) do
            local low = string.lower(ln)
            for _, k in ipairs(KEYS) do
                if string.find(low, k, 1, true) then
                    for j = math.max(i - 2, last + 1), math.min(i + 3, #lines) do
                        local t = string.sub(lines[j], 1, 130)
                        budget = budget - #t - 1
                        if budget > 0 then w(string.format("%4d| %s", j, t)) end
                    end
                    w("  ----")
                    last = math.min(i + 3, #lines)
                    break
                end
            end
            if budget <= 0 then break end
        end
    else
        w("## " .. name .. " (decompile falhou)")
    end
    task.wait()
end
w("=== FIM ===")
local text = table.concat(out, "\n")
pcall(function() writefile("fusion_code2.txt", table.concat(full, "\n\n")) end)
pcall(function() writefile("fusion_code2_resumo.txt", text) end)
if #text > 19000 then text = string.sub(text, 1, 19000) end
local copied = pcall(function() setclipboard(text) end)
print("[FUSION] codigo lido; copiado=" .. tostring(copied) .. " | arquivos fusion_code2.txt / fusion_code2_resumo.txt")
