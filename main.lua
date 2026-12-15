--[[
    FUSION HUB · Volleyball Legends  ·  loader
    Carrega os modulos da pasta src/ na ordem abaixo. Todos compartilham a tabela F.
      core        servicos, cores, helpers
      interface   janela, botao F, cabecalho, avatar 3D
      components  linhas, toggle, slider, paginas
      hitbox      deteccao da bola + hitbox (aba Combate)
      esp         headline + ball predictor (aba ESP)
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
local BASE = "https://raw.githubusercontent.com/mszingg/mshub/" .. REF .. "/src/"
local ORDER = { "core", "interface", "components", "hitbox", "esp", "farm", "misc", "tabs", "unload" }

local F = {}

local function fail(name, why)
    warn("[FUSION] falha no modulo '" .. name .. "': " .. tostring(why))
    -- desfaz o que ja foi criado
    local U = F.UIX
    if U then
        for _, k in ipairs({ "hitboxCleanup", "espCleanup", "farmCleanup", "miscCleanup" }) do
            if U[k] then pcall(U[k]) end
        end
        if U.screen then pcall(function() U.screen:Destroy() end) end
    end
    if F.conns then
        for _, c in ipairs(F.conns) do pcall(function() c:Disconnect() end) end
    end
end

for _, name in ipairs(ORDER) do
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
end
