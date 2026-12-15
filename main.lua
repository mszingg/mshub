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

------------------------------------------------------------------------
-- TELA DE CARREGAMENTO (nunca derruba o loader: tudo em pcall)
------------------------------------------------------------------------
local Splash = {}
do
    local gui, bar, status, card, pct
    local function guiParent()
        local ok, h = pcall(function() return gethui and gethui() end)
        if ok and h then return h end
        local ok2, cg = pcall(function() return game:GetService("CoreGui") end)
        if ok2 and cg then return cg end
        return game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
    end
    function Splash.show()
        pcall(function()
            gui = Instance.new("ScreenGui")
            gui.Name = "FusionLoader"
            gui.IgnoreGuiInset = true
            gui.ResetOnSpawn = false
            gui.DisplayOrder = 2000000
            gui.Parent = guiParent()

            local dim = Instance.new("Frame")
            dim.Size = UDim2.new(1, 0, 1, 0)
            dim.BackgroundColor3 = Color3.fromRGB(8, 6, 14)
            dim.BackgroundTransparency = 0.25
            dim.BorderSizePixel = 0
            dim.Parent = gui

            card = Instance.new("Frame")
            card.Size = UDim2.new(0, 300, 0, 170)
            card.Position = UDim2.new(0.5, 0, 0.5, 0)
            card.AnchorPoint = Vector2.new(0.5, 0.5)
            card.BackgroundColor3 = Color3.fromRGB(20, 14, 34)
            card.BorderSizePixel = 0
            card.Parent = dim
            local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0, 16); cc.Parent = card
            local cs = Instance.new("UIStroke"); cs.Color = Color3.fromRGB(92, 56, 160); cs.Thickness = 1.5; cs.Parent = card

            local logo = Instance.new("TextLabel")
            logo.Size = UDim2.new(0, 52, 0, 52)
            logo.Position = UDim2.new(0.5, 0, 0, 18)
            logo.AnchorPoint = Vector2.new(0.5, 0)
            logo.BackgroundColor3 = Color3.fromRGB(124, 58, 237)
            logo.BorderSizePixel = 0
            logo.Font = Enum.Font.GothamBlack
            logo.Text = "F"
            logo.TextSize = 32
            logo.TextColor3 = Color3.fromRGB(255, 255, 255)
            logo.Parent = card
            local lc = Instance.new("UICorner"); lc.CornerRadius = UDim.new(0, 12); lc.Parent = logo

            local title = Instance.new("TextLabel")
            title.Size = UDim2.new(1, 0, 0, 22)
            title.Position = UDim2.new(0, 0, 0, 78)
            title.BackgroundTransparency = 1
            title.Font = Enum.Font.GothamBold
            title.Text = "Fusion Hub"
            title.TextSize = 17
            title.TextColor3 = Color3.fromRGB(240, 236, 252)
            title.Parent = card

            status = Instance.new("TextLabel")
            status.Size = UDim2.new(1, -24, 0, 16)
            status.Position = UDim2.new(0, 12, 0, 104)
            status.BackgroundTransparency = 1
            status.Font = Enum.Font.Gotham
            status.Text = "Carregando..."
            status.TextSize = 12
            status.TextColor3 = Color3.fromRGB(160, 150, 190)
            status.Parent = card

            local track = Instance.new("Frame")
            track.Size = UDim2.new(1, -40, 0, 8)
            track.Position = UDim2.new(0, 20, 0, 132)
            track.BackgroundColor3 = Color3.fromRGB(38, 28, 62)
            track.BorderSizePixel = 0
            track.Parent = card
            local tc = Instance.new("UICorner"); tc.CornerRadius = UDim.new(1, 0); tc.Parent = track

            bar = Instance.new("Frame")
            bar.Size = UDim2.new(0, 0, 1, 0)
            bar.BackgroundColor3 = Color3.fromRGB(168, 85, 247)
            bar.BorderSizePixel = 0
            bar.Parent = track
            local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(1, 0); bc.Parent = bar

            pct = Instance.new("TextLabel")
            pct.Size = UDim2.new(1, 0, 0, 14)
            pct.Position = UDim2.new(0, 0, 0, 146)
            pct.BackgroundTransparency = 1
            pct.Font = Enum.Font.GothamMedium
            pct.Text = "0%"
            pct.TextSize = 11
            pct.TextColor3 = Color3.fromRGB(124, 100, 190)
            pct.Parent = card
        end)
    end
    function Splash.step(i, n, name)
        pcall(function()
            if not gui then return end
            local a = i / n
            status.Text = "Carregando " .. name .. "..."
            pct.Text = math.floor(a * 100) .. "%"
            game:GetService("TweenService"):Create(bar, TweenInfo.new(0.25), { Size = UDim2.new(a, 0, 1, 0) }):Play()
        end)
    end
    function Splash.done()
        pcall(function()
            if not gui then return end
            status.Text = "Pronto!"
            pct.Text = "100%"
            bar.Size = UDim2.new(1, 0, 1, 0)
        end)
        task.delay(0.5, function() pcall(function() if gui then gui:Destroy() gui = nil end end) end)
    end
    function Splash.fail(name)
        pcall(function()
            if not gui then return end
            status.Text = "Falha no modulo " .. tostring(name)
            status.TextColor3 = Color3.fromRGB(248, 113, 113)
            bar.BackgroundColor3 = Color3.fromRGB(248, 113, 113)
        end)
        task.delay(4, function() pcall(function() if gui then gui:Destroy() gui = nil end end) end)
    end
end

local function fail(name, why)
    Splash.fail(name)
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

Splash.show()
for i, name in ipairs(ORDER) do
    Splash.step(i, #ORDER, name)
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
Splash.done()
