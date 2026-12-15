-- Fusion Hub · modulo core
return function(F)
--[[
    FUSION HUB · Volleyball Legends
    Interface preta/roxa com avatar 3D girando e busca. Abas: Combate (hitbox da bola), ESP, Spins, Misc, Config.
    Botão quadrado (ícone F) no canto superior direito abre e fecha a janela.
    A versão anterior (ESP, predictor, hitbox) está em legacy.lua.
]]

local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local RunService       = game:GetService("RunService")
local Workspace        = game:GetService("Workspace")

local LP   = Players.LocalPlayer
local GENV = (getgenv and getgenv()) or _G

if GENV.FusionHub and GENV.FusionHub.Unload then
    pcall(GENV.FusionHub.Unload)
end
if GENV.BlackHub and GENV.BlackHub.Unload then
    pcall(GENV.BlackHub.Unload)
end

------------------------------------------------------------------------
-- CORES / FONTES  (preto + roxo)
------------------------------------------------------------------------
local C = {
    bg      = Color3.fromRGB(16, 11, 26),
    body    = Color3.fromRGB(12, 8, 20),
    rail    = Color3.fromRGB(19, 13, 31),
    item    = Color3.fromRGB(27, 19, 44),
    stroke  = Color3.fromRGB(46, 33, 72),
    discord = Color3.fromRGB(24, 17, 38),
    text    = Color3.fromRGB(246, 246, 250),
    muted   = Color3.fromRGB(150, 142, 168),
    purple  = Color3.fromRGB(124, 58, 237),
    purple2 = Color3.fromRGB(168, 85, 247),
    green   = Color3.fromRGB(74, 222, 128),
}
local FONT   = Enum.Font.Gotham
local FONT_M = Enum.Font.GothamMedium
local FONT_B = Enum.Font.GothamBold

local UIX = {}   -- estado/referencias compartilhadas entre os modulos
local conns = {}
local function bind(sig, fn)
    local c = sig:Connect(fn)
    conns[#conns + 1] = c
    return c
end

------------------------------------------------------------------------
-- HELPERS
------------------------------------------------------------------------
local function new(cls, props, parent)
    local o = Instance.new(cls)
    for k, v in pairs(props or {}) do
        o[k] = v
    end
    if parent then o.Parent = parent end
    return o
end

local function corner(o, r)
    new("UICorner", { CornerRadius = r or UDim.new(0, 10) }, o)
end

local function border(o, col, th, trans)
    new("UIStroke", {
        Color = col or C.stroke,
        Thickness = th or 1,
        Transparency = trans or 0,
    }, o)
end

-- relogio de parede com fallback (DateTime pode faltar em executor antigo)
local function nowMs()
    local ok, t = pcall(function()
        return DateTime.now().UnixTimestampMillis
    end)
    if ok and t then return t end
    local ok2, t2 = pcall(function() return tick() end)
    if ok2 and t2 then return t2 * 1000 end
    return math.floor(os.clock() * 1000)
end

-- clique unico: cobre mouse/touch e evita disparo duplo (MouseButton1Click + TouchTap)
local function onClick(obj, fn)
    local last = -1000
    local function fire()
        local now = nowMs()
        if now - last < 250 then return end
        last = now
        fn()
    end
    obj.MouseButton1Click:Connect(fire)
    if obj.TouchTap then
        obj.TouchTap:Connect(fire)
    end
end

local function guiParent()
    if gethui then
        local ok, h = pcall(gethui)
        if ok and h then return h end
    end
    local ok, cg = pcall(function() return game:GetService("CoreGui") end)
    if ok and cg then return cg end
    return LP:WaitForChild("PlayerGui")
end

------------------------------------------------------------------------
F.C, F.FONT, F.FONT_B, F.FONT_M, F.GENV, F.LP, F.Players, F.RunService, F.UIX, F.UserInputService, F.Workspace, F.bind, F.border, F.conns, F.corner, F.guiParent, F.new, F.nowMs, F.onClick = C, FONT, FONT_B, FONT_M, GENV, LP, Players, RunService, UIX, UserInputService, Workspace, bind, border, conns, corner, guiParent, new, nowMs, onClick
end
