--[[
    FUSION BYPASS · Volleyball Legends
    O main.lua puxa isso por HttpGet antes de montar a UI.

    1. escudo de kick  — __namecall + __index engolem Player:Kick
    2. filtro de remote — FireServer/InvokeServer com nome de anticheat morrem aqui
    3. janela stealth da hitbox — duty-cycle: expandida ON, valor original OFF,
       com jitter aleatório, pra varredura do servidor sempre cair no pristine
]]
if getgenv and getgenv().FusionBypass then
    return getgenv().FusionBypass
end

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local LP         = Players.LocalPlayer

local Bypass = {}

------------------------------------------------------------------------
-- 1. ESCUDO DE KICK + FILTRO DE REMOTE
------------------------------------------------------------------------
local BLOCK_PATTERNS = {
    "anticheat", "anti_cheat", "anti-cheat", "antichit",
    "report", "flag", "suspicious", "audit",
    "integrity", "cheat", "exploit", "detect", "monitor",
}

function Bypass.blockRemote(name)
    if type(name) == "string" then
        BLOCK_PATTERNS[#BLOCK_PATTERNS + 1] = name:lower()
    end
end

local function isPlayer(t)
    return t == LP or (typeof(t) == "Instance" and t:IsA("Player"))
end

local function blocked(name)
    name = tostring(name):lower()
    for i = 1, #BLOCK_PATTERNS do
        if name:find(BLOCK_PATTERNS[i], 1, true) then
            return true
        end
    end
    return false
end

local shieldOk = pcall(function()
    local mt = getrawmetatable(game)
    local oldNC, oldIdx = mt.__namecall, mt.__index
    setreadonly(mt, false)

    mt.__namecall = newcclosure(function(self, ...)
        local method = getnamecallmethod()
        if method == "Kick" and isPlayer(self) then
            warn("[FUSION BYPASS] kick bloqueado")
            return nil
        end
        if method == "FireServer" or method == "InvokeServer" then
            local ok, name = pcall(function() return self.Name end)
            if ok and blocked(name) then
                warn("[FUSION BYPASS] remote filtrado: " .. tostring(name))
                return nil
            end
        end
        return oldNC(self, ...)
    end)

    mt.__index = newcclosure(function(self, k)
        if k == "Kick" and isPlayer(self) then
            return function() end
        end
        return oldIdx(self, k)
    end)

    setreadonly(mt, true)
end)
Bypass.shield = shieldOk

------------------------------------------------------------------------
-- 3. JANELA STEALTH DA HITBOX
------------------------------------------------------------------------
local held      = {}   -- [part] = { expanded = vals, snap = {size,color,transparency} }
local phaseOn   = true -- janela atual: true = expandida, false = pristine
local acc       = 0
local ON_MIN, ON_MAX     = 0.45, 0.70  -- segundos expandida (com jitter)
local OFF_MIN, OFF_MAX   = 0.14, 0.30  -- segundos no valor original

function Bypass.setWindow(onMin, onMax, offMin, offMax)
    ON_MIN, ON_MAX   = onMin, onMax
    OFF_MIN, OFF_MAX = offMin, offMax
end

local function write(part, vals)
    pcall(function()
        if vals.size         then part.Size         = vals.size end
        if vals.color        then part.Color        = vals.color end
        if vals.transparency then part.Transparency = vals.transparency end
    end)
end

-- o main chama a cada frame de aplicação: atualiza os valores expandidos
function Bypass.hold(part, vals)
    if not (part and vals) then return end
    local rec = held[part]
    if not rec then
        rec = {
            snap = {
                size         = part.Size,
                color        = part.Color,
                transparency = part.Transparency,
            },
        }
        held[part] = rec
        write(part, vals)          -- primeira aplicação: imediata
    elseif phaseOn then
        write(part, vals)          -- janela aberta: aplica na hora (slider responde)
    end
    rec.expanded = vals
end

function Bypass.release(part)
    local rec = held[part]
    if not rec then return end
    held[part] = nil
    if rec.snap and part.Parent then
        write(part, rec.snap)
    end
end

function Bypass.releaseAll()
    for part in pairs(held) do
        Bypass.release(part)
    end
end

-- evento de risco: respawn = janela de varredura do anticheat — volta ao original
pcall(function()
    LP.CharacterAdded:Connect(function()
        Bypass.releaseAll()
        phaseOn, acc = true, 0
    end)
end)

RunService.Heartbeat:Connect(function(dt)
    if not next(held) then
        phaseOn, acc = true, 0
        return
    end
    acc = acc + dt
    if phaseOn then
        if acc >= ON_MIN + math.random() * (ON_MAX - ON_MIN) then
            for part, rec in pairs(held) do
                if part.Parent and rec.snap then write(part, rec.snap) end
            end
            phaseOn, acc = false, 0
        end
    else
        if acc >= OFF_MIN + math.random() * (OFF_MAX - OFF_MIN) then
            for part, rec in pairs(held) do
                if part.Parent and rec.expanded then write(part, rec.expanded) end
            end
            phaseOn, acc = true, 0
        end
    end
end)

Bypass.version = 1
getgenv().FusionBypass = Bypass
print("[FUSION BYPASS] ativo · shield=" .. tostring(shieldOk))
return Bypass
