--[[
    FUSION HUB · Volleyball Legends  ·  loader
    Carrega os modulos da raiz do repo na ordem abaixo. Todos compartilham a tabela F.
      core        servicos, cores, helpers
      interface   janela, botao F, cabecalho, avatar 3D
      components  linhas, toggle, slider, paginas
      hitbox      deteccao da bola + hitbox (aba Combate)
      esp         headline + ball predictor (aba ESP)
      spins       auto spin + rollback (aba Spins)
      misc        modo leve (aba Misc)
      tabs        abas, busca, arrastar, botao flutuante
      unload      descarregar + logo

    Uso (fixando uma versao):
      getgenv().FUSION_REF = "<hash do commit>"
      loadstring(game:HttpGet("https://raw.githubusercontent.com/mszingg/mshub/<hash>/main.lua"))()
    Sem FUSION_REF usa a branch main (o GitHub guarda cache ~5 min).
]]

local GENV = (getgenv and getgenv()) or _G
local REF = GENV.FUSION_REF or "main"
local BASE = "https://raw.githubusercontent.com/mszingg/mshub/" .. REF .. "/"
local ORDER = { "core", "interface", "components", "hitbox", "esp", "spins", "farm", "misc", "tools", "tabs", "unload" }

local F = {}

-- BYPASS: escudo de kick + filtro de remote + janela stealth da hitbox
pcall(function()
    if GENV.FusionBypass then
        F.Bypass = GENV.FusionBypass
    else
        local src = game:HttpGet(BASE .. "bypass.lua")
        local fn = loadstring(src)
        if fn then F.Bypass = fn() end
    end
end)

-- tela de carregamento: opcional, baixada a parte (se falhar o loader segue sem ela)
local Splash = { show = function() end, step = function() end, done = function() end, fail = function() end, logo = function() end }
pcall(function()
    local src = game:HttpGet(BASE .. "splash.lua")
    local fn = loadstring(src)
    local S = fn and fn()
    if type(S) == "table" then
        for k, f in pairs(Splash) do
            if type(S[k]) ~= "function" then S[k] = f end
        end
        Splash = S
    end
end)

local function fail(name, why)
    Splash.fail(name)
    warn("[FUSION] falha no modulo '" .. name .. "': " .. tostring(why))
    -- desfaz o que ja foi criado
    local U = F.UIX
    if U then
        for _, k in ipairs({ "hitboxCleanup", "espCleanup", "spinsCleanup", "farmCleanup", "miscCleanup" }) do
            if U[k] then pcall(U[k]) end
        end
        if U.screen then pcall(function() U.screen:Destroy() end) end
    end
    if F.conns then
        for _, c in ipairs(F.conns) do pcall(function() c:Disconnect() end) end
    end
end

print("[FUSION] carregando modulos (ref " .. tostring(REF) .. ")")
pcall(Splash.show)
for i, name in ipairs(ORDER) do
    Splash.step(i, #ORDER, name)
    task.wait()
    local okGet, src = pcall(function() return game:HttpGet(BASE .. name .. ".lua") end)
    if not okGet or type(src) ~= "string" or #src < 30 then
        return fail(name, "nao baixou (" .. tostring(src) .. ")")
    end
    local fn, err = loadstring(src)
    if not fn then
        return fail(name, "sintaxe: " .. tostring(err))
    end
    local okRun, e = pcall(function() fn()(F) end)
    if not okRun then
        return fail(name, e)
    end
    if name == "interface" then
        pcall(Splash.logo, F)                                   -- logo oficial no loader
        pcall(function() F.float.Visible = false end)           -- botao F so aparece depois de carregar
    end
end
Splash.done()
pcall(function() F.float.Visible = true end)
