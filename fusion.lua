-- Fusion Hub (bundle)
local F = {}
local M = {}
local Splash = (function()
-- Fusion Hub · tela de carregamento (opcional: se falhar, o loader segue sem ela)
-- preto e branco, cantos retos
local Splash = {}
do
    local TweenService = game:GetService("TweenService")
    local W = Color3.fromRGB(255, 255, 255)
    local G1 = Color3.fromRGB(170, 170, 170)
    local G2 = Color3.fromRGB(90, 90, 90)
    local G3 = Color3.fromRGB(38, 38, 38)
    local K = Color3.fromRGB(8, 8, 8)

    local gui, card, scale, bar, status, pct, logoFrame, logoTxt
    local function guiParent()
        local ok, h = pcall(function() return gethui and gethui() end)
        if ok and h then return h end
        local ok2, cg = pcall(function() return game:GetService("CoreGui") end)
        if ok2 and cg then return cg end
        return game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
    end
    local function mk(class, props, parent)
        local o = Instance.new(class)
        for k, v in pairs(props) do o[k] = v end
        o.Parent = parent
        return o
    end
    local function line(parent, x, y, w, h, color)
        return mk("Frame", { Position = UDim2.new(0, x, 0, y), Size = UDim2.new(0, w, 0, h),
            BackgroundColor3 = color, BorderSizePixel = 0 }, parent)
    end

    function Splash.show()
        pcall(function()
            gui = mk("ScreenGui", { Name = "FusionLoader", IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = 2000000 }, nil)
            gui.Parent = guiParent()

            mk("Frame", { Name = "Dim", Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(0, 0, 0),
                BackgroundTransparency = 0.4, BorderSizePixel = 0 }, gui)

            local ok, c = pcall(function() return Instance.new("CanvasGroup") end)
            card = ok and c or Instance.new("Frame")
            card.Name = "Card"
            card.Size = UDim2.new(0, 340, 0, 200)
            card.Position = UDim2.new(0.5, 0, 0.5, 0)
            card.AnchorPoint = Vector2.new(0.5, 0.5)
            card.BackgroundColor3 = K
            card.BorderSizePixel = 0
            card.Parent = gui
            mk("UIStroke", { Color = W, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, card)
            scale = mk("UIScale", { Scale = 0.94 }, card)

            -- marcas nos cantos (por dentro da borda)
            local m, L = 8, 12
            for _, cx in ipairs({ m, 340 - m - L }) do
                for _, cy in ipairs({ m, 200 - m - 1 }) do
                    line(card, cx, cy, L, 1, G2)
                end
            end
            for _, cx in ipairs({ m, 340 - m - 1 }) do
                for _, cy in ipairs({ m, 200 - m - L }) do
                    line(card, cx, cy, 1, L, G2)
                end
            end

            -- logo quadrado: branco com F preto
            local logo = mk("Frame", { Size = UDim2.new(0, 52, 0, 52), Position = UDim2.new(0.5, 0, 0, 26),
                AnchorPoint = Vector2.new(0.5, 0), BackgroundColor3 = W, BorderSizePixel = 0 }, card)
            logoFrame = logo
            logoTxt = mk("TextLabel", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack,
                Text = "F", TextSize = 34, TextColor3 = K }, logo)

            mk("TextLabel", { Size = UDim2.new(1, 0, 0, 20), Position = UDim2.new(0, 0, 0, 90), BackgroundTransparency = 1,
                Font = Enum.Font.GothamBold, Text = "F U S I O N   H U B", TextSize = 15, TextColor3 = W }, card)
            mk("TextLabel", { Size = UDim2.new(1, 0, 0, 12), Position = UDim2.new(0, 0, 0, 112), BackgroundTransparency = 1,
                Font = Enum.Font.GothamMedium, Text = "VOLLEYBALL LEGENDS", TextSize = 10, TextColor3 = G2 }, card)

            line(card, 28, 138, 284, 1, G3)

            status = mk("TextLabel", { Size = UDim2.new(0, 220, 0, 12), Position = UDim2.new(0, 28, 0, 148),
                BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, Text = "INICIANDO",
                TextSize = 10, TextColor3 = G1, TextXAlignment = Enum.TextXAlignment.Left }, card)
            pct = mk("TextLabel", { Size = UDim2.new(0, 50, 0, 12), Position = UDim2.new(1, -28, 0, 148),
                AnchorPoint = Vector2.new(1, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamBold,
                Text = "0%", TextSize = 10, TextColor3 = W, TextXAlignment = Enum.TextXAlignment.Right }, card)

            local track = mk("Frame", { Size = UDim2.new(0, 284, 0, 6), Position = UDim2.new(0, 28, 0, 168),
                BackgroundColor3 = K, BorderSizePixel = 0 }, card)
            mk("UIStroke", { Color = G2, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, track)
            bar = mk("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = W, BorderSizePixel = 0 }, track)

            TweenService:Create(scale, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1 }):Play()
        end)
    end

    -- logo oficial (PNG embutido no modulo interface): troca o quadrado com a letra F
    function Splash.logo(F)
        pcall(function()
            if not (gui and logoFrame and F.LOGO_B64 and F.b64decode) then return end
            assert(writefile and getcustomasset, "sem writefile/getcustomasset")
            writefile("fusion_logo.png", F.b64decode(F.LOGO_B64))
            local asset = getcustomasset("fusion_logo.png")
            assert(asset and asset ~= "", "asset vazio")
            logoFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            mk("UIStroke", { Color = W, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, logoFrame)
            mk("ImageLabel", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Image = asset,
                ScaleType = Enum.ScaleType.Fit }, logoFrame)
            logoTxt.Visible = false
        end)
    end

    function Splash.step(i, n, name)
        pcall(function()
            if not gui then return end
            local a = i / n
            status.Text = "CARREGANDO  " .. string.upper(name)
            pct.Text = math.floor(a * 100) .. "%"
            TweenService:Create(bar, TweenInfo.new(0.25, Enum.EasingStyle.Quad), { Size = UDim2.new(a, 0, 1, 0) }):Play()
        end)
    end

    local function close(delay)
        task.delay(delay, function()
            pcall(function()
                if not gui then return end
                local g = gui
                gui = nil
                local info = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
                pcall(function() TweenService:Create(card, info, { GroupTransparency = 1 }):Play() end)
                pcall(function() TweenService:Create(scale, info, { Scale = 0.96 }):Play() end)
                pcall(function() TweenService:Create(g.Dim, info, { BackgroundTransparency = 1 }):Play() end)
                task.wait(0.35)
                g:Destroy()
            end)
        end)
    end

    function Splash.done()
        pcall(function()
            if not gui then return end
            status.Text = "PRONTO"
            pct.Text = "100%"
            bar.Size = UDim2.new(1, 0, 1, 0)
        end)
        close(0.5)
    end

    function Splash.fail(name)
        pcall(function()
            if not gui then return end
            status.Text = "FALHA NO MODULO  " .. string.upper(tostring(name))
            status.TextColor3 = W
            bar.BackgroundColor3 = G2
        end)
        close(4)
    end
end
return Splash

end)()
Splash.show()
M["core"] = (function()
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

end)()
M["interface"] = (function()
-- Fusion Hub · modulo interface
return function(F)
local C, FONT, FONT_B, FONT_M, LP, Players, RunService, UIX, Workspace, bind, border, corner, guiParent, new = F.C, F.FONT, F.FONT_B, F.FONT_M, F.LP, F.Players, F.RunService, F.UIX, F.Workspace, F.bind, F.border, F.corner, F.guiParent, F.new
-- ROOT
------------------------------------------------------------------------
-- se sobrou algo de uma execucao anterior (genv perdido), limpa antes
local parentGui = guiParent()

for _, name in ipairs({
    "FusionPredictCircle", "FusionPredictAnchor",
    "FusionTagHolder", "FusionBallTag", "FusionBallTagGui",
}) do
    local old = Workspace:FindFirstChild(name)
    if old then pcall(function() old:Destroy() end) end
end

for _, container in ipairs({ parentGui, LP:FindFirstChild("PlayerGui") }) do
    if container then
        local old = container:FindFirstChild("FusionHub")
        if old then pcall(function() old:Destroy() end) end
    end
end

local screen = new("ScreenGui", {
    Name = "FusionHub",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 9999,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})

-- alguns executores bloqueiam CoreGui: cai pro PlayerGui sem morrer
local okParent = pcall(function() screen.Parent = parentGui end)
UIX.screen = screen
if not okParent or not screen.Parent then
    pcall(function() screen.Parent = LP:WaitForChild("PlayerGui") end)
end
if not screen.Parent then
    error("[FUSION HUB] nao consegui criar a interface (CoreGui/PlayerGui bloqueados)")
end

local NORMAL_SIZE = UDim2.new(0, 900, 0, 430)
local MAX_SIZE    = UDim2.new(0, 1100, 0, 545)

local main = new("Frame", {
    Size = NORMAL_SIZE,
    Position = UDim2.new(0.5, 0, 0.5, 0),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = C.bg,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Visible = false,   -- abre so quando clicar no botao F
}, screen)
corner(main, UDim.new(0, 20))
border(main, C.stroke)

local uiScale = new("UIScale", { Scale = 1 }, main)
local userScale = 1

local function fitScale()
    local cam = Workspace.CurrentCamera
    if not cam then return end
    local w = main.Size.X.Offset
    local h = main.Size.Y.Offset
    local vp = cam.ViewportSize
    local s = math.min(vp.X / (w + 280), vp.Y / (h + 60), 1)
    uiScale.Scale = math.clamp(s, 0.4, 1) * userScale
end
UIX.camConn = nil
local function hookCamera()
    fitScale()
    if UIX.camConn then
        pcall(function() UIX.camConn:Disconnect() end)
        UIX.camConn = nil
    end
    local cam = Workspace.CurrentCamera
    if cam then
        UIX.camConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(fitScale)
    end
end
hookCamera()
bind(Workspace:GetPropertyChangedSignal("CurrentCamera"), hookCamera)

------------------------------------------------------------------------
-- BOTÃO NO CANTO SUPERIOR DIREITO (abre/fecha a interface)
------------------------------------------------------------------------
-- logo "F" embutido (PNG 128x128 em base64): vira arquivo e depois asset
local LOGO_B64 = "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAAAAADmVT4XAAAKYElEQVR4Xu1aWY8cVxW+Wy09i21wEhkHO0GyE+OAjSwLS+PYUshCojyChPglPPDGT+CBF8TyEEUheUQxQnESRSBiZ+JgYzvxBISDEy/B9iy9V9Vd0DnnVnXXTC81mTFP9U2PeqZ6us9+zndPDWM1atSoUaNGjRo1atSoUeP/AM7xMVLS6KvTUO1d3OGj+DBHP/knj2ofNQR4Q/Em+nyQwx1cdtzRa/gE1/CvURF4kcSXNNicAhyFcxBIOuETKkDPKLl4cdh8kkxfwypsRgEII0YTdciNQ1O9sV4r0oC0GQ6Ac46+hzSorgCYjhgoge8mM9Gt3mJSgD55oBnKtc45W9KgsgKcMQHiBaY0uIEikUsgDYYklzQAt4P11llrSxqoaQlfJCsIF/jgXPhwgFOKxHaYh3jN+escnYGi4ck5a6xmDDXwqKoAA9ulEFJIUEFwNxQLSit8oEiMlk9XuAgCHcg1xmimSxlTTQHOQKgQSkmlpBBCwBWG3xR/B+53kATCmy9ASchElO4sc85ok2UJ/DzIjUoKYNSFkDIIwjhUAXpBQJZ7CeBf8jXGQIBmlK/kHZBunTU6Szvcaby6qRBwJlB+FM/HX5tTSoJDJMin5ObgYZLvHHkHI0b1AcGH+Gttus30y16pOKp4AAsA5IfxzrmXfyygECj9OIjP2yEh7wF5sQ6aH+oQXP05aDhAFQV8AIIwauza99N9FetmNC79dlWlQ92higJgKSRgEMbzc0/v0xh3an8YAhoHg4aIr1IXwswspoMJ0tfeuGlMqRVX8QBWvpQqbOx45BRmvoPszwcDifIa+Caci80bk4O8C269+u5yNzGYMNWTEFKZHBDNzh87YEn2UM8jaaULQwOzGBqCLb7yz+ZaN8WusJlGxDkTUikVNuZ2LUiTfyKJRB+P6+cUIpzSTLTO/Om/y81eoqEVb8YDUNfgAvDAocND0nJve/cPxnCBPADQNq+9cXlltdPtZ2aTIaAIcKFUOLtzITDY+9Yhn4IjXkJYmZ4989lau9fvZxoG4lAWTE9CTk1AqWjusSNDE76USmWaVYbj8svX/3a/1eklic6MtZtKQmhC4AMpo5mZE7NDDhjlijH46NVr7WY/SbJMGwPyh/Sd6gFs6EJIFc3sOVZ0Ombl/dvMWOJjoKZlnDzL4SfoBcQXnWX/OnO/1U6SzGQovuSAaQrgYMU5EMaN4w8ZIAKohXBvfpCkxlNRxoHngFRUiQCijHMuTbJ2kqTaGIP+LzlgmgKeB8AcnNl9IvewY1Ze//vddmahBrnjNqekNJEsFiiMP+ucsTpJtTaWxJdqkE1XwAdAqjg+us8KbME4Yd//YrWDDsAugJI5Dn/qzg65l4FvYzX+YC1SwnUJWyEHYPSqcHbXArcownHIgMVOJwFpMHxJMM4G0g4dYK3RxmjQAH6hmbz+XDJFAWTBUIUqip446GcP0Au++HnqBPgfQBL9IYUoArNcGCcg7hptx5QoEXJCJQ9IGTR2PB0YkX+CTBY1j2IukPsQD8nVA+GMM2NdprOeBRWACQxOJWVMVICOAtCFovjxI9DRqYasunJdzdtgVgLzowz0rBDyD/PQOq2zVlOkEHmwf8OhrIoHMAJCyCCeW5g1HPgtZJhwF3QsXzgqJWPCASGDNCiYJvnCWdGTyz+769X22bkBU0JAZFSFM4+eQHJnMQXj/3was+/8ZGr4WPKLZpCNCX4lD4C1kIJxfPzrGtxKXYxf7AW7f6RS340LOkB1gFTJMW6iz375Xt56xg6LSVb4s5CUYePhk5D7MMk5Y9Hy1VA8+6iW+Wk4JyBUkUzQeSD6+FeXTU9PHFTTqgAIthAqDo8+phnWMrQdeaUVHlowBQMoWD6EOyeITJ3/zfX2WmqxAMeNqYkK+CKXQkY7TvOMGQflxVyQfCJ3vRQAOYUE9GfBPMkoF50Qf37t5koz0UQ/xmswuQyxDako+PbhjOwHDcLLdxs/2JMBNx2aPGijb0nMSfP6H+8tN3t+/E7A5EwmLhQ3TgctB40f5CtzTXz32DAzog1MsSVgzAbdV95aXe70M+IfXy0EdMCHGpCPfz+xBvwPX+Hnt/c+k/fUdZsRP4fDe78+31pt99MUIrB+/lXuhDgIuZChOj1/n1vwP6QkXwqfm9NcTnDr0u+vrja7/TSFIbhx/pQwpQyhEQd7TvVh/uABiYcrt099UzOxdscaSEsoT2+4oOWAvPGHO51WL0mRgJUZ4KY6IY1CGYmTe+/hqAH7hfj3oacMZ+7N8wmIgJnPQQ/SkAMR6NluJ00zDTRg1ACs5gE8/OKZ+KEXU43ipZQiaMeHDXPq0w/vtLMMhj3NB+AjfjloTZZlJB4Y0FdvRHAi4jJWxw/e5w55oYTZ9wRkvDl7a7mNNM/ChBIgyJ9VOTjFGBQ/LQEmNKJiKRLueNFlsBEB8UK4eRis6vKlZquXaIPHjMGCyK8jgAHBY3IBThnHFHMZyaeOr/gFjRACZ70T+p17zQ5QTT+fqNnhSKZdJLp+mvenMCKqwWjupSBV2A1APsLJS/9odfqJ1hq9XPDwfGHl96FTCnCiAtCDsAcEB06t4UQG/+fllr59r9lDrg0EoZRl4CDywwj+Nwrj+gBWoFKN8JkddxQftp9b+dGldqcHZY5VXho09MuUATSMsY0IAxAE+5/vQgHk9kOaieTdlWY/gwAQQ1k/6ogkj7S3aiOiGpAyUqf33g2EgADk73Vy8XKri2cd3+Y2yKoqfEIZEhMJokdeyPjAfjx8iM7Z1XY/wTZLZHtLGHfIBg+oODz5ZCeABlTsHpwT73+CDoBKn0x2KmFkDuQn8sbuF5kLBvkPLhDNt1Za/Qw6Ha2gt4jRHoAxJFUcfO9oFxbD/o9gC2DF20vtbqppz7B1+SMVKByw89nAwl7YG2ktC8KlM8vNJK/AbcC4EAgp4/DQQqpgK061zYQw1869c6vZSWAM+2rfKkb3AeQhjZlTc13l5TumWO/S+St311Za/RQ7AJCArWOMAoLLINp/2mL+c2eFYssXPlhaSTrtdo8yoNKomY4RCiATkqoRLXwjkdD6rAzYjcXFG81+t5v0+8iDhm/7bAmjcwAiED38HOhiXcCyK+eu3Gn3uv0sSTOwvzglbh3jQiDC4NgBI51TrHnx3NJyt9tLdJZqremssQ0FSBijABNq9nmmA8lunv/weqvf7QHHB+HYgSpN+moYpQDwUcGfPMIje/UvF293k34C4nHN593/ID1ARyyR/nCmdeG9j1fTBCY/zT5cd1VietWx0QO4ZmX9g9/63V+/6OqB7bjoozu/22f/8J2NHDCJpQr3R62IQcojwR6w3JEUZAvYuOOHSSBlIKPYWWdw4UkrTvL9hlXnFjEyBMzyzLEMtn+F5Fx+dbJVDaOqANZ8jsFellbedLfb7zm3rQFM7AOOMeMVoFuv/hbttosflYT+tjttwYHke5o/ZtO5VYy60UT/HZG/VBwxttv5hDEK5PdFC4r/YKSPUaBQi+4Cl/9FZrsx9l5ffnPogZleo0aNGjVq1KhRo0aNGjU8/geb93tgKFU0VAAAAABJRU5ErkJggg=="

local function b64decode(data)
    local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    data = string.gsub(data, "[^" .. chars .. "=]", "")
    local bits = string.gsub(data, ".", function(x)
        if x == "=" then return "" end
        local f = string.find(chars, x, 1, true) - 1
        local r = ""
        for i = 6, 1, -1 do
            r = r .. ((f % 2 ^ i - f % 2 ^ (i - 1) > 0) and "1" or "0")
        end
        return r
    end)
    local out = string.gsub(bits, "%d%d%d?%d?%d?%d?%d?%d?", function(x)
        if #x ~= 8 then return "" end
        local c = 0
        for i = 1, 8 do
            if string.sub(x, i, i) == "1" then c = c + 2 ^ (8 - i) end
        end
        return string.char(c)
    end)
    return out
end

local logoSlots = {}   -- { img = ImageLabel, fb = TextLabel }

-- quadrado no canto superior direito: abre/fecha a janela
local float = new("TextButton", {
    Size = UDim2.new(0, 52, 0, 52),
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -16, 0, 12),
    BackgroundColor3 = Color3.fromRGB(0, 0, 0),
    BorderSizePixel = 0,
    Text = "",
    AutoButtonColor = false,
    Visible = true,
}, screen)
corner(float, UDim.new(0, 3))
new("UIStroke", { Color = C.purple, Thickness = 1.5, Transparency = 0.2 }, float)
do
    local img = new("ImageLabel", {
        Size = UDim2.new(1, -6, 1, -6),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        ImageTransparency = 1,
        ScaleType = Enum.ScaleType.Fit,
    }, float)
    local fb = new("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Font = FONT_B,
        Text = "F",
        TextSize = 26,
        TextColor3 = C.text,
    }, float)
    logoSlots[#logoSlots + 1] = { img = img, fb = fb }
end

-- evita que clicar num botão do topo arraste a janela
UIX.pressed = false
local function guardButton(btn)
    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            UIX.pressed = true
            task.delay(0.4, function() UIX.pressed = false end)
        end
    end)
end

------------------------------------------------------------------------
-- HEADER  (titulo + pills + busca)
------------------------------------------------------------------------
local HEADER_H = 84
local header = new("Frame", {
    Size = UDim2.new(1, 0, 0, HEADER_H),
    BackgroundTransparency = 1,
}, main)


do
    -- linha roxa com brilho no meio
    local accent = new("Frame", {
        Size = UDim2.new(1, 0, 0, 1),
        Position = UDim2.new(0, 0, 0, HEADER_H),
        BackgroundColor3 = C.purple,
        BorderSizePixel = 0,
    }, main)
    new("UIGradient", {
        Color = ColorSequence.new(C.purple, C.purple2),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.5, 0.25),
            NumberSequenceKeypoint.new(1, 1),
        }),
    }, accent)

    -- logo quadrado arredondado
    local logo = new("Frame", {
        Size = UDim2.new(0, 48, 0, 48),
        Position = UDim2.new(0, 18, 0, 18),
        BackgroundColor3 = Color3.fromRGB(30, 20, 52),
        BorderSizePixel = 0,
    }, header)
    corner(logo, UDim.new(0, 14))
    new("UIStroke", { Color = C.purple, Thickness = 1, Transparency = 0.35 }, logo)
    new("UIGradient", {
        Rotation = 45,
        Color = ColorSequence.new(Color3.fromRGB(78, 42, 142), Color3.fromRGB(20, 13, 36)),
    }, logo)
    local logoImg = new("ImageLabel", {
        Size = UDim2.new(1, -8, 1, -8),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        ImageTransparency = 1,
        ScaleType = Enum.ScaleType.Fit,
    }, logo)
    local logoFb = new("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Font = FONT_B,
        Text = "F",
        TextSize = 22,
        TextColor3 = C.text,
    }, logo)
    logoSlots[#logoSlots + 1] = { img = logoImg, fb = logoFb }

    -- titulo + subtitulo
    new("TextLabel", {
        Position = UDim2.new(0, 80, 0, 12),
        Size = UDim2.new(0, 220, 0, 20),
        BackgroundTransparency = 1,
        Font = FONT_B,
        Text = "Fusion Hub",
        TextSize = 16,
        TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, header)
    new("TextLabel", {
        Position = UDim2.new(0, 80, 0, 31),
        Size = UDim2.new(0, 240, 0, 14),
        BackgroundTransparency = 1,
        Font = FONT,
        Text = "Volleyball Legends",
        TextSize = 11,
        TextColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, header)

    -- pills (relogio + discord)
    local function pillBox(x, w, text)
        local p = new("Frame", {
            Size = UDim2.new(0, w, 0, 24),
            Position = UDim2.new(0, x, 0, 52),
            BackgroundColor3 = C.discord,
            BorderSizePixel = 0,
        }, header)
        corner(p, UDim.new(1, 0))
        new("UIStroke", { Color = C.purple, Thickness = 1, Transparency = 0.45 }, p)
        return new("TextLabel", {
            Size = UDim2.new(1, -12, 1, 0),
            Position = UDim2.new(0, 6, 0, 0),
            BackgroundTransparency = 1,
            Font = FONT_M,
            Text = text,
            TextSize = 11,
            TextColor3 = C.text,
        }, p)
    end
    local okTime, hhmm = pcall(function() return os.date("%H:%M") end)
    UIX.clock = pillBox(80, 64, okTime and hhmm or "--:--")
    pillBox(152, 176, "discord.gg/R4A3E3qes")

    -- busca
    local sbox = new("Frame", {
        Size = UDim2.new(0, 220, 0, 34),
        Position = UDim2.new(1, -320, 0, 25),
        BackgroundColor3 = C.item,
        BorderSizePixel = 0,
    }, header)
    corner(sbox, UDim.new(0, 10))
    border(sbox, C.stroke)
    local ring = new("Frame", {
        Size = UDim2.new(0, 11, 0, 11),
        Position = UDim2.new(0, 12, 0, 10),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, sbox)
    corner(ring, UDim.new(1, 0))
    new("UIStroke", { Color = C.muted, Thickness = 1.6 }, ring)
    local handle = new("Frame", {
        Size = UDim2.new(0, 6, 0, 2),
        Position = UDim2.new(0, 20, 0, 20),
        Rotation = 45,
        BackgroundColor3 = C.muted,
        BorderSizePixel = 0,
    }, sbox)
    corner(handle, UDim.new(1, 0))
    UIX.search = new("TextBox", {
        Size = UDim2.new(1, -40, 1, 0),
        Position = UDim2.new(0, 32, 0, 0),
        BackgroundTransparency = 1,
        Font = FONT,
        PlaceholderText = "Buscar em todas as abas...",
        PlaceholderColor3 = C.muted,
        Text = "",
        TextSize = 12,
        TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
    }, sbox)
    guardButton(UIX.search)
end

------------------------------------------------------------------------
-- BOTÕES DO TOPO  (ícones em asset)
------------------------------------------------------------------------
local ICON_SIZE = 15
local hdrIcons = {}

local function headerIcon(btn, name, fallbackGlyph)
    local img = new("ImageLabel", {
        Size = UDim2.new(0, ICON_SIZE, 0, ICON_SIZE),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Image = "",
        ImageTransparency = 1,
        ImageColor3 = C.muted,
        ScaleType = Enum.ScaleType.Fit,
    }, btn)
    -- só aparece se o asset não carregar
    local fb = new("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Font = FONT_B,
        Text = fallbackGlyph,
        TextSize = 13,
        TextColor3 = C.muted,
        Visible = true,
    }, btn)
    hdrIcons[#hdrIcons + 1] = { img = img, fb = fb, name = name }
    return img, fb
end

-- ✕  fecha
local xBtn = new("TextButton", {
    Size = UDim2.new(0, 30, 0, 30),
    Position = UDim2.new(1, -74, 0, 27),
    BackgroundColor3 = C.item,
    BorderSizePixel = 0,
    Text = "",
    AutoButtonColor = false,
}, header)
corner(xBtn, UDim.new(0, 8))
border(xBtn, C.stroke)
local xImg, xFb = headerIcon(xBtn, "x", "✕")

-- □  maximiza (quadrado vazado)
local sqBtn = new("TextButton", {
    Size = UDim2.new(0, 30, 0, 30),
    Position = UDim2.new(1, -38, 0, 27),
    BackgroundColor3 = C.item,
    BorderSizePixel = 0,
    Text = "",
    AutoButtonColor = false,
}, header)
corner(sqBtn, UDim.new(0, 8))
border(sqBtn, C.stroke)
local sqImg, sqFb = headerIcon(sqBtn, "maximize-2", "□")

local function setBtnHover(btn, img, fb, on)
    local col = on and C.purple2 or C.muted
    img.ImageColor3 = col
    fb.TextColor3 = col
    btn.BackgroundColor3 = on and Color3.fromRGB(28, 21, 40) or C.item
end
xBtn.MouseEnter:Connect(function() setBtnHover(xBtn, xImg, xFb, true) end)
xBtn.MouseLeave:Connect(function() setBtnHover(xBtn, xImg, xFb, false) end)
sqBtn.MouseEnter:Connect(function() setBtnHover(sqBtn, sqImg, sqFb, true) end)
sqBtn.MouseLeave:Connect(function() setBtnHover(sqBtn, sqImg, sqFb, false) end)

------------------------------------------------------------------------
-- RAIL (abas)
------------------------------------------------------------------------
local rail = new("Frame", {
    Size = UDim2.new(0, 56, 1, -116),
    Position = UDim2.new(0, 16, 0, 100),
    BackgroundColor3 = C.rail,
    BorderSizePixel = 0,
}, main)
corner(rail, UDim.new(0, 14))
border(rail, C.stroke)

------------------------------------------------------------------------
-- CONTEÚDO + PAINEL DO AVATAR
------------------------------------------------------------------------
local content = new("Frame", {
    Size = UDim2.new(1, -302, 1, -116),
    Position = UDim2.new(0, 86, 0, 100),
    BackgroundColor3 = C.body,
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, main)
corner(content, UDim.new(0, 14))
border(content, C.stroke)

local avatarPanel = new("Frame", {
    Size = UDim2.new(0, 200, 1, -116),
    Position = UDim2.new(1, -216, 0, 100),
    BackgroundColor3 = C.rail,
    BackgroundTransparency = 0.45,
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, main)
corner(avatarPanel, UDim.new(0, 14))
border(avatarPanel, C.stroke)

-- brilho roxo suave no fundo do avatar
local glow = new("Frame", {
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundColor3 = C.purple,
    BackgroundTransparency = 0,
    BorderSizePixel = 0,
}, avatarPanel)
new("UIGradient", {
    Rotation = 90,
    Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.82),
        NumberSequenceKeypoint.new(0.55, 1),
        NumberSequenceKeypoint.new(1, 0.9),
    }),
    Color = ColorSequence.new(Color3.fromRGB(120, 80, 210), Color3.fromRGB(6, 5, 9)),
}, glow)

------------------------------------------------------------------------
-- AVATAR 3D GIRANDO
------------------------------------------------------------------------
local viewport = new("ViewportFrame", {
    Size = UDim2.new(1, -18, 1, -18),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundTransparency = 1,
    Ambient = Color3.fromRGB(160, 150, 190),
    LightColor = Color3.fromRGB(255, 255, 255),
    LightDirection = Vector3.new(-0.4, -1, -0.7),
}, avatarPanel)

local world = new("WorldModel", {}, viewport)
local vcam = new("Camera", { FieldOfView = 30 }, viewport)
viewport.CurrentCamera = vcam

-- fallback 2D caso o clone do personagem falhe
local thumb = new("ImageLabel", {
    Size = UDim2.new(0.86, 0, 0.86, 0),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundTransparency = 1,
    Image = "",
    ScaleType = Enum.ScaleType.Fit,
    Visible = true,
}, avatarPanel)

local avatarParts = {}   -- { part = BasePart, cf = CFrame }
local spin = 0
local spinSpeed = 1.4
local spinning = true

local function clearAvatar()
    avatarParts = {}
    spin = 0
    for _, child in ipairs(world:GetChildren()) do
        pcall(function() child:Destroy() end)
    end
end

local function buildFrom(char)
    if not char then return false end
    if not char:FindFirstChild("HumanoidRootPart") then return false end

    local ok, clone = pcall(function()
        char.Archivable = true
        return char:Clone()
    end)
    if not ok or not clone then return false end

    -- ancora tudo
    for _, d in ipairs(clone:GetDescendants()) do
        if d:IsA("BasePart") then
            d.Anchored = true
            d.CanCollide = false
            d.CanQuery = false
            d.CanTouch = false
        end
    end

    -- tira o que pode mexer no modelo (mantem o Humanoid: roupa/acessorio
    -- so renderiza em modelo com Humanoid dentro do ViewportFrame)
    for _, d in ipairs(clone:GetDescendants()) do
        if d:IsA("Script") or d:IsA("LocalScript")
        or d:IsA("Sound") or d:IsA("ForceField") or d:IsA("BillboardGui")
        or d:IsA("ParticleEmitter") or d:IsA("Trail")
        or d:IsA("JointInstance") then
            pcall(function() d:Destroy() end)
        end
    end

    local hum = clone:FindFirstChildOfClass("Humanoid")
    if hum then
        pcall(function()
            hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
            hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
            hum.BreakJointsOnDeath = false
        end)
    end

    local root = clone:FindFirstChild("HumanoidRootPart") or clone:FindFirstChildWhichIsA("BasePart")
    if not root then
        clone:Destroy()
        return false
    end
    clone.PrimaryPart = root

    -- centraliza na origem
    local cf, size = clone:GetBoundingBox()
    if not cf or not size then
        clone:Destroy()
        return false
    end
    local center = cf.Position
    for _, d in ipairs(clone:GetDescendants()) do
        if d:IsA("BasePart") then
            d.CFrame = d.CFrame - center
        end
    end

    clearAvatar()

    avatarParts = {}
    for _, d in ipairs(clone:GetDescendants()) do
        if d:IsA("BasePart") then
            avatarParts[#avatarParts + 1] = { part = d, cf = d.CFrame }
        end
    end

    clone.Parent = world

    local h = math.max(size.Y, 1)
    local dist = h * 2.15 + 1.6
    vcam.CFrame = CFrame.new(Vector3.new(0, h * 0.03, dist), Vector3.new(0, 0, 0))

    thumb.Visible = false
    spin = 0
    return true
end

local function showFallback()
    if #avatarParts > 0 then return end
    thumb.Visible = true
    task.spawn(function()
        local ok, url = pcall(function()
            return Players:GetUserThumbnailAsync(
                LP.UserId,
                Enum.ThumbnailType.AvatarBust,
                Enum.ThumbnailSize.Size420x420
            )
        end)
        if ok and url then
            thumb.Image = url
        end
    end)
end

local function tryBuild(tries)
    task.spawn(function()
        for _ = 1, tries do
            local char = LP.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                local ok, built = pcall(buildFrom, char)
                if ok and built then return end
            end
            task.wait(0.25)
        end
        showFallback()
    end)
end

tryBuild(40)

bind(LP.CharacterAdded, function()
    clearAvatar()
    task.wait(0.5)
    tryBuild(20)
end)

bind(RunService.RenderStepped, function(dt)
    if not spinning or #avatarParts == 0 then return end
    spin = spin + dt * spinSpeed
    local rot = CFrame.Angles(0, spin, 0)
    for _, entry in ipairs(avatarParts) do
        if entry.part and entry.part.Parent then
            entry.part.CFrame = rot * entry.cf
        end
    end
end)

------------------------------------------------------------------------
F.ICON_SIZE, F.LOGO_B64, F.MAX_SIZE, F.NORMAL_SIZE, F.b64decode, F.clearAvatar, F.content, F.fitScale, F.float, F.guardButton, F.hdrIcons, F.header, F.logoSlots, F.main, F.rail, F.screen, F.sqBtn, F.xBtn = ICON_SIZE, LOGO_B64, MAX_SIZE, NORMAL_SIZE, b64decode, clearAvatar, content, fitScale, float, guardButton, hdrIcons, header, logoSlots, main, rail, screen, sqBtn, xBtn
end

end)()
M["components"] = (function()
-- Fusion Hub · modulo components
return function(F)
local C, FONT, FONT_B, FONT_M, UIX, UserInputService, bind, border, content, corner, new, onClick = F.C, F.FONT, F.FONT_B, F.FONT_M, F.UIX, F.UserInputService, F.bind, F.border, F.content, F.corner, F.new, F.onClick
-- WIDGETS  (linha: icone + titulo + descricao + controle)
------------------------------------------------------------------------
local searchRows = {}
local function registerRow(row, text)
    searchRows[#searchRows + 1] = { row = row, label = string.lower(text or "") }
end

-- lista rolavel com layout automatico (o "y" dos widgets vira LayoutOrder)
local function makeList(parent, top)
    local s = new("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, -top),
        Position = UDim2.new(0, 0, 0, top),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = C.purple,
        ScrollingDirection = Enum.ScrollingDirection.Y,
    }, parent)
    new("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, s)
    new("UIPadding", {
        PaddingRight = UDim.new(0, 6),
        PaddingBottom = UDim.new(0, 12),
    }, s)
    return s
end

local lucideSlots = {}   -- icones Lucide pedidos (carregados no fim)

local function addLucide(parent, name, size, color)
    local img = new("ImageLabel", {
        Size = UDim2.new(0, size, 0, size),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        ImageTransparency = 1,
        ImageColor3 = color,
    }, parent)
    local fb = new("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Font = FONT_B,
        Text = string.upper(string.sub(name, 1, 1)),
        TextSize = 13,
        TextColor3 = color,
    }, parent)
    lucideSlots[#lucideSlots + 1] = { img = img, fb = fb, name = name, size = size }
    return img, fb
end

local function rowBase(parent, order, h, label, desc, icon, rightPad, titleH)
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, h),
        Position = UDim2.new(0, 0, 0, order or 0),
        LayoutOrder = order or 0,
        BackgroundColor3 = C.item,
        BorderSizePixel = 0,
    }, parent)
    corner(row, UDim.new(0, 12))
    border(row, C.stroke)

    local hasIcon = icon ~= nil and icon ~= ""
    local hasDesc = desc ~= nil and desc ~= ""
    if hasIcon then
        local box = new("Frame", {
            Size = UDim2.new(0, 36, 0, 36),
            Position = UDim2.new(0, 12, 0, 10),
            BackgroundColor3 = Color3.fromRGB(40, 28, 64),
            BorderSizePixel = 0,
        }, row)
        corner(box, UDim.new(0, 10))
        addLucide(box, icon, 20, C.purple2)
    end

    local ty, th
    if hasDesc then
        ty, th = 10, 18
    elseif titleH then
        ty, th = 0, titleH
    elseif hasIcon then
        ty, th = 10, 36
    else
        ty, th = 0, h
    end
    new("TextLabel", {
        Size = UDim2.new(1, -(rightPad or 150), 0, th),
        Position = UDim2.new(0, hasIcon and 58 or 16, 0, ty),
        BackgroundTransparency = 1,
        Font = FONT_B,
        Text = label,
        TextSize = 12,
        TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, row)
    if hasDesc then
        new("TextLabel", {
            Size = UDim2.new(1, -(rightPad or 150), 0, 16),
            Position = UDim2.new(0, hasIcon and 58 or 16, 0, 29),
            BackgroundTransparency = 1,
            Font = FONT,
            Text = desc,
            TextSize = 10,
            TextColor3 = C.muted,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, row)
    end

    registerRow(row, label .. " " .. (desc or ""))
    return row
end

local function sectionLabel(parent, order, text)
    return new("TextLabel", {
        Size = UDim2.new(1, 0, 0, 18),
        LayoutOrder = order,
        BackgroundTransparency = 1,
        Font = FONT_B,
        Text = string.upper(text),
        TextSize = 10,
        TextColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, parent)
end

local function makeToggle(parent, y, label, default, onChange, rowH, desc, tag)
    local row = rowBase(parent, y, rowH or 56, label, desc, tag, 150)

    local track = new("Frame", {
        Size = UDim2.new(0, 42, 0, 22),
        Position = UDim2.new(1, -58, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundColor3 = Color3.fromRGB(40, 31, 58),
        BorderSizePixel = 0,
    }, row)
    corner(track, UDim.new(1, 0))

    local knob = new("Frame", {
        Size = UDim2.new(0, 16, 0, 16),
        Position = UDim2.new(0, 3, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundColor3 = C.muted,
        BorderSizePixel = 0,
    }, track)
    corner(knob, UDim.new(1, 0))

    local state = default and true or false
    local function apply()
        track.BackgroundColor3 = state and C.purple or Color3.fromRGB(40, 31, 58)
        knob.BackgroundColor3 = state and Color3.fromRGB(255, 255, 255) or C.muted
        knob.Position = state and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
        if onChange then onChange(state) end
    end
    apply()

    local btn = new("TextButton", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "",
    }, row)
    onClick(btn, function()
        state = not state
        -- feedback no toque (confirma que o clique chegou)
        row.BackgroundColor3 = Color3.fromRGB(48, 34, 72)
        task.delay(0.12, function()
            if row and row.Parent then
                row.BackgroundColor3 = C.item
            end
        end)
        print("[FUSION] " .. label .. " -> " .. (state and "on" or "off"))
        apply()
    end)
    return row
end

local function makeSlider(parent, y, label, minVal, maxVal, default, onChange, step, desc, tag, unit)
    local row = rowBase(parent, y, 80, label, desc, tag, 150, 52)

    local valueLbl = new("TextLabel", {
        Size = UDim2.new(0, 110, 0, 18),
        Position = UDim2.new(1, -124, 0, 17),
        BackgroundTransparency = 1,
        Font = FONT_B,
        Text = "",
        TextSize = 12,
        TextColor3 = C.purple2,
        TextXAlignment = Enum.TextXAlignment.Right,
    }, row)

    -- area de toque maior que a barrinha (melhor no celular)
    local hitArea = new("TextButton", {
        Size = UDim2.new(1, -28, 0, 24),
        Position = UDim2.new(0, 14, 0, 50),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
    }, row)

    local bar = new("Frame", {
        Size = UDim2.new(1, 0, 0, 6),
        Position = UDim2.new(0, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundColor3 = Color3.fromRGB(40, 31, 58),
        BorderSizePixel = 0,
    }, hitArea)
    corner(bar, UDim.new(1, 0))

    local fill = new("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = C.purple,
        BorderSizePixel = 0,
    }, bar)
    corner(fill, UDim.new(1, 0))
    new("UIGradient", {
        Color = ColorSequence.new(C.purple, C.purple2),
    }, fill)

    local knob = new("Frame", {
        Size = UDim2.new(0, 16, 0, 16),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
    }, bar)
    corner(knob, UDim.new(1, 0))

    local value = default
    local function setValue(v, silent)
        value = math.clamp(v, minVal, maxVal)
        if step and step > 0 then
            value = minVal + math.floor((value - minVal) / step + 0.5) * step
            value = math.clamp(value, minVal, maxVal)
        end
        local a = (value - minVal) / (maxVal - minVal)
        fill.Size = UDim2.new(a, 0, 1, 0)
        knob.Position = UDim2.new(a, 0, 0.5, 0)
        local txt
        if math.abs(value - math.floor(value)) < 0.001 then
            txt = string.format("%d", value)
        else
            txt = string.format("%.2f", value)
        end
        valueLbl.Text = unit and (txt .. " " .. unit) or txt
        if not silent and onChange then onChange(value) end
    end
    setValue(default, true)

    -- acha o ScrollingFrame do painel pra nao rolar junto com o slider
    local hostScroll = nil
    do
        local p = row.Parent
        while p do
            if p:IsA("ScrollingFrame") then
                hostScroll = p
                break
            end
            p = p.Parent
        end
    end

    local dragging = false
    local function fromInput(pos)
        local ap = hitArea.AbsolutePosition
        local as = hitArea.AbsoluteSize
        if as.X <= 0 then return end
        local a = (pos.X - ap.X) / as.X
        setValue(minVal + a * (maxVal - minVal))
    end

    hitArea.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            if hostScroll then hostScroll.ScrollingEnabled = false end
            fromInput(input.Position)
        end
    end)
    bind(UserInputService.InputChanged, function(input)
        if not dragging then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
            fromInput(input.Position)
        end
    end)
    bind(UserInputService.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
            if hostScroll then hostScroll.ScrollingEnabled = true end
        end
    end)

    return row
end

------------------------------------------------------------------------
-- PÁGINAS
------------------------------------------------------------------------
local pages = {}
local function makePage(name)
    local p = new("Frame", {
        Size = UDim2.new(1, -28, 1, -28),
        Position = UDim2.new(0, 14, 0, 14),
        BackgroundTransparency = 1,
        Visible = false,
    }, content)
    pages[name] = p
    return p
end

local function pageHeader(parent, title, sub)
    new("TextLabel", {
        Size = UDim2.new(1, 0, 0, 22),
        BackgroundTransparency = 1,
        Font = FONT_B,
        Text = title,
        TextSize = 15,
        TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, parent)
    new("TextLabel", {
        Size = UDim2.new(1, 0, 0, 16),
        Position = UDim2.new(0, 0, 0, 22),
        BackgroundTransparency = 1,
        Font = FONT,
        Text = sub or "",
        TextSize = 11,
        TextColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, parent)
end

local function card(parent, y, h, title, desc, tag)
    local c = new("Frame", {
        Size = UDim2.new(1, 0, 0, h),
        Position = UDim2.new(0, 0, 0, y),
        BackgroundColor3 = C.item,
        BorderSizePixel = 0,
    }, parent)
    corner(c, UDim.new(0, 10))
    border(c, C.stroke)
    new("TextLabel", {
        Size = UDim2.new(1, -28, 0, 18),
        Position = UDim2.new(0, 14, 0, 12),
        BackgroundTransparency = 1,
        Font = FONT_B,
        Text = title,
        TextSize = 13,
        TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, c)
    new("TextLabel", {
        Size = UDim2.new(1, -28, 0, 16),
        Position = UDim2.new(0, 14, 0, 32),
        BackgroundTransparency = 1,
        Font = FONT,
        Text = desc or "",
        TextSize = 11,
        TextColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, c)
    if tag then
        local pillTag = new("Frame", {
            Size = UDim2.new(0, 74, 0, 20),
            Position = UDim2.new(1, -88, 0, 12),
            BackgroundColor3 = Color3.fromRGB(45, 32, 69),
            BorderSizePixel = 0,
        }, c)
        corner(pillTag, UDim.new(1, 0))
        new("TextLabel", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Font = FONT_M,
            Text = tag,
            TextSize = 10,
            TextColor3 = C.purple2,
        }, pillTag)
    end
    return c
end

-- PAGINAS (vazias por enquanto) --------------------------------------
UIX.alive = true

makePage("main")
local pCombate = makePage("combate")
for _, key in ipairs({ "esp", "spins", "misc", "config" }) do
    makePage(key)
end
F.addLucide, F.lucideSlots, F.makeList, F.makeSlider, F.makeToggle, F.pCombate, F.pages, F.rowBase, F.searchRows = addLucide, lucideSlots, makeList, makeSlider, makeToggle, pCombate, pages, rowBase, searchRows
end

end)()
M["hitbox"] = (function()
-- Fusion Hub · modulo hitbox
return function(F)
local C, FONT_M, LP, Players, RunService, UIX, Workspace, addLucide, bind, border, corner, makeList, makeSlider, makeToggle, new, nowMs, onClick, pCombate, rowBase = F.C, F.FONT_M, F.LP, F.Players, F.RunService, F.UIX, F.Workspace, F.addLucide, F.bind, F.border, F.corner, F.makeList, F.makeSlider, F.makeToggle, F.new, F.nowMs, F.onClick, F.pCombate, F.rowBase
------------------------------------------------------------------------
-- DETECCAO DA BOLA
------------------------------------------------------------------------
local BALL_WORDS = {
    "ball", "volley", "voley", "volei", "bola", "pelota",
    "sphere", "esfera", "vball",
}
local BAD_WORDS = {
    "spawn", "particle", "effect", "trigger", "zone", "marker",
    "goal", "decor", "fusion", "camera", "sound", "beam", "logo",
    "lobby", "interactables", "crowd", "leaderboard",
}

local function hasWord(name, words)
    local n = string.lower(tostring(name or ""))
    for _, word in ipairs(words) do
        if string.find(n, word, 1, true) then return true end
    end
    return false
end

local function inCharacter(part)
    local ok, res = pcall(function()
        local m = part:FindFirstAncestorOfClass("Model")
        while m do
            if Players:GetPlayerFromCharacter(m) then return true end
            -- qualquer rig com Humanoid (jogador, NPC, personagem custom)
            if m:FindFirstChildOfClass("Humanoid") then return true end
            local p = m.Parent
            m = p and p:FindFirstAncestorOfClass("Model") or nil
        end
        return false
    end)
    -- cuidado: "ok and res or true" transformava false em true
    if not ok then return true end
    return res == true
end

local function meshHasBall(part)
    local ok, res = pcall(function()
        if part:IsA("MeshPart") then
            return string.find(string.lower(part.MeshId), "ball", 1, true) ~= nil
        end
        local sm = part:FindFirstChildOfClass("SpecialMesh")
        if sm and sm.MeshId ~= "" then
            return string.find(string.lower(sm.MeshId), "ball", 1, true) ~= nil
        end
        return false
    end)
    return ok and res or false
end

local function parentHasBall(part)
    local ok, res = pcall(function()
        local a = part.Parent
        local depth = 0
        while a and a ~= Workspace and depth < 4 do
            -- nao usa o nome do personagem (jogador pode se chamar "Ball...")
            if Players:GetPlayerFromCharacter(a) or a:FindFirstChildOfClass("Humanoid") then
                return false
            end
            if hasWord(a.Name, BAD_WORDS) then return false end
            if hasWord(a.Name, BALL_WORDS) then return true end
            a = a.Parent
            depth = depth + 1
        end
        return false
    end)
    return ok and res or false
end

-- nome/mesh/pasta indicam bola (sem olhar formato)
local function hasBallName(part)
    return hasWord(part.Name, BALL_WORDS)
        or meshHasBall(part)
        or parentHasBall(part)
end

local function isSphere(part)
    if part.ClassName ~= "Part" then return false end
    local ok, res = pcall(function()
        return part.Shape == Enum.PartType.Ball
    end)
    return ok and res or false
end

local function isSmall(part)
    local s = part.Size
    return s.X <= 12 and s.Y <= 12 and s.Z <= 12
end

local function isBallCandidate(part)
    if not part or not part:IsA("BasePart") then return false end
    if not isSmall(part) then return false end
    if hasWord(part.Name, BAD_WORDS) then return false end

    local named = hasBallName(part)

    if inCharacter(part) then
        -- bola na mao de um jogador: so vale se o nome/mesh diz bola
        return named
    end

    -- no mapa: nome, mesh, pasta pai ou formato esferico
    return named or isSphere(part)
end

local function ballScore(part)
    local score = 0
    local n = string.lower(part.Name)
    if n == "ball" or n == "volleyball" or n == "bola" then score = score + 8 end
    -- bola do jogo: Workspace.CLIENT_BALL_<id> (Model com Cube.001)
    local okc, isClient = pcall(function()
        return part:FindFirstAncestorWhichIsA("Model") ~= nil
            and string.find(string.lower(part:FindFirstAncestorWhichIsA("Model").Name), "client_ball", 1, true) ~= nil
    end)
    if okc and isClient then score = score + 20 end
    if not part.Anchored then
        score = score + 6
    else
        score = score - 3
    end
    if part.AssemblyLinearVelocity.Magnitude > 0.5 then score = score + 4 end
    if part:IsA("MeshPart") then score = score + 1 end
    if isSphere(part) then score = score + 3 end
    if not part.CanCollide then score = score - 2 end
    return score
end

local SKIP_ROOTS = {}
local function refreshSkipRoots()
    SKIP_ROOTS = {}
    for _, n in ipairs({ "Volleyball Lobby", "Map", "Effects", "LightingZones", "Permissions", "Terrain" }) do
        local r = Workspace:FindFirstChild(n)
        if r then SKIP_ROOTS[#SKIP_ROOTS + 1] = r end
    end
end
local function inSkipRoot(d)
    for _, r in ipairs(SKIP_ROOTS) do
        if d:IsDescendantOf(r) then return true end
    end
    return false
end

local function findBall()
    refreshSkipRoots()
    local best, bestScore = nil, -999
    local fast, fastSpeed = nil, 6          -- fallback: parte solta mais rapida
    local parts = Workspace:GetDescendants()

    for _, d in ipairs(parts) do
        if d:IsA("BasePart") and not inSkipRoot(d) then
            if isSmall(d) and not hasWord(d.Name, BAD_WORDS) then
                -- candidata por nome / mesh / formato / pasta pai
                if isBallCandidate(d) then
                    local score = ballScore(d)
                    if score > bestScore then
                        best, bestScore = d, score
                    end
                end

                -- candidata por movimento (bola com nome desconhecido)
                if not d.Anchored and d.CanCollide and d.Transparency < 0.95 then
                    local sp = d.AssemblyLinearVelocity.Magnitude
                    if sp > fastSpeed
                        and (not inCharacter(d) or hasBallName(d)) then
                        fast, fastSpeed = d, sp
                    end
                end
            end
        end
    end

    return best or fast
end

local ballRef = nil
local ballManual = false

-- a bola em cache continua valida mesmo depois da hitbox aumentar ela
local function validBall(p)
    if not (p and p.Parent and p:IsA("BasePart")) then return false end
    if ballManual and p == ballRef then return true end
    if inCharacter(p) and not hasBallName(p) then return false end
    return true
end

local lastScanMs = 0
local scanGap = 900

-- bola do cliente: Workspace.CLIENT_BALL_<id> (a mesma que o auto farm usa); tem prioridade
local lastCB = 0
local function clientBall()
    local ch = LP.Character
    local root = ch and ch:FindFirstChild("HumanoidRootPart")
    local best, bd = nil, 300
    for _, c in ipairs(Workspace:GetChildren()) do
        if string.sub(c.Name, 1, 11) == "CLIENT_BALL" then
            local part
            if c:IsA("BasePart") then
                part = c
            else
                part = c:FindFirstChild("Cube.001", true)
                if not (part and part:IsA("BasePart")) then
                    part = nil
                    for _, d in ipairs(c:GetDescendants()) do
                        if d:IsA("BasePart") then part = d break end
                    end
                end
            end
            if part then
                local d = root and (part.Position - root.Position).Magnitude or 0
                if d < bd then best, bd = part, d end
            end
        end
    end
    return best
end

local function getBall()
    local now0 = os.clock()
    if now0 - lastCB > 0.25 then
        lastCB = now0
        local okc, cb = pcall(clientBall)
        if okc and cb and cb ~= ballRef then
            ballRef = cb
            ballManual = false
            pcall(function() print("[FUSION] bola (CLIENT_BALL): " .. cb:GetFullName()) end)
        end
    end
    if validBall(ballRef) then return ballRef end

    -- bola em cache sumiu (fim de ponto / respawn): procura imediatamente
    if ballRef ~= nil then
        ballRef = nil
        lastScanMs = 0
        scanGap = 900
    end

    if ballManual then
        ballManual = false
    end

    -- nao varre o mapa todo a cada frame
    local now = nowMs()
    if now - lastScanMs < scanGap then
        return nil
    end
    lastScanMs = now

    local found = findBall()
    if found then
        scanGap = 900
        if found ~= ballRef then
            pcall(function()
                print("[FUSION] bola detectada: " .. found:GetFullName())
            end)
        end
    else
        -- se nao achou, espera mais antes de varrer de novo (evita lag)
        scanGap = math.min(scanGap * 1.5, 4000)
    end
    ballRef = found
    return ballRef
end

local function requestScan()
    lastScanMs = 0
    scanGap = 900
end

-- forca nova varredura quando o personagem respawna (inicio de partida)
bind(LP.CharacterAdded, requestScan)

-- e quando algo com nome de bola aparece no mapa
bind(Workspace.DescendantAdded, function(inst)
    if (inst:IsA("BasePart") or inst:IsA("Model")) and hasWord(inst.Name, BALL_WORDS) then
        requestScan()
    end
end)

------------------------------------------------------------------------
-- HITBOX (tamanho + cor + opacidade)
------------------------------------------------------------------------
local hitbox = {
    on = false,
    size = 12,
    opacity = 0.6,
    color = Color3.fromRGB(168, 85, 247),
    saved = {},
}

local function restoreOne(part, rec)
    if not (part and part.Parent and rec) then return end
    pcall(function()
        part.Size = rec.size
        part.Color = rec.color
        part.Transparency = rec.transparency
    end)
end

-- indicador visual: esfera transparente no tamanho da hitbox + miolo no tamanho real da bola
local function makeVisPart(name, shape)
    local p = Instance.new("Part")
    p.Name = name
    p.Shape = shape
    p.Anchored = true
    p.CanCollide = false
    p.CanTouch = false
    p.CanQuery = false
    p.CastShadow = false
    p.Material = Enum.Material.SmoothPlastic
    p.Parent = Workspace
    return p
end

local function updateVis(ball, base, v)
    pcall(function()
        local vis = hitbox.vis
        if not vis then
            vis = {
                bubble = makeVisPart("FusionHitboxVis", Enum.PartType.Ball),
                core = makeVisPart("FusionHitboxCore", Enum.PartType.Ball),
            }
            hitbox.vis = vis
        end
        local pos = ball.Position
        vis.bubble.Size = Vector3.new(v, v, v)
        vis.bubble.Color = hitbox.color
        vis.bubble.Transparency = math.clamp(1 - hitbox.opacity, 0, 1)
        vis.bubble.CFrame = CFrame.new(pos)
        local c = math.max(base.X, base.Y, base.Z)
        vis.core.Size = Vector3.new(c, c, c)
        vis.core.Color = Color3.fromRGB(255, 255, 255)
        vis.core.Transparency = 0.15
        vis.core.CFrame = CFrame.new(pos)
    end)
end

local function destroyVis()
    local vis = hitbox.vis
    hitbox.vis = nil
    if vis then
        pcall(function() vis.bubble:Destroy() end)
        pcall(function() vis.core:Destroy() end)
    end
end

local function applyHitbox()
    local ball = getBall()
    if not ball then return end
    if inCharacter(ball) and not hasBallName(ball) then return end

    -- se a bola mudou (respawn / marcacao manual), devolve a antiga ao normal
    for old, rec in pairs(hitbox.saved) do
        if old ~= ball then
            restoreOne(old, rec)
            hitbox.saved[old] = nil
        elseif not (old and old.Parent) then
            hitbox.saved[old] = nil
        end
    end

    local rec = hitbox.saved[ball]
    if not rec then
        rec = {
            size = ball.Size,
            color = ball.Color,
            transparency = ball.Transparency,
        }
        hitbox.saved[ball] = rec
    end

    local base = rec.size
    local v = math.max(hitbox.size, base.X, base.Y, base.Z)
    pcall(function()
        ball.Size = Vector3.new(v, v, v)
        ball.Transparency = 1          -- a peça real fica invisivel; quem aparece e o indicador
    end)
    updateVis(ball, base, v)
end

local function restoreHitbox()
    destroyVis()
    for part, rec in pairs(hitbox.saved) do
        restoreOne(part, rec)
    end
    hitbox.saved = {}
end

------------------------------------------------------------------------
-- COMBATE: UI DA HITBOX DA BOLA
------------------------------------------------------------------------
local hbList = makeList(pCombate, 0)
local gearBtn, settingsPanel
local PANEL_BTN = Color3.fromRGB(40, 28, 64)

local hbRow = makeToggle(hbList, 0, "Hitbox da bola", false, function(on)
    hitbox.on = on
    if on then
        requestScan()
        applyHitbox()
    else
        restoreHitbox()
    end
    if gearBtn then
        gearBtn.Visible = on
        if not on then gearBtn.BackgroundColor3 = PANEL_BTN end
    end
    if settingsPanel and not on then settingsPanel.Visible = false end
end, 56, "", nil)

-- engrenagem (so aparece com a hitbox ligada)
gearBtn = new("TextButton", {
    Size = UDim2.new(0, 32, 0, 32),
    Position = UDim2.new(1, -106, 0.5, -16),
    BackgroundColor3 = PANEL_BTN,
    BorderSizePixel = 0,
    Text = "",
    AutoButtonColor = false,
    Visible = false,
}, hbRow)
corner(gearBtn, UDim.new(0, 9))
border(gearBtn, C.stroke)
addLucide(gearBtn, "settings", 18, C.purple2)

-- tamanho: slider (mesmo estilo da opacidade)
makeSlider(hbList, 10, "Tamanho", 4, 40, hitbox.size, function(v)
    hitbox.size = v
    if hitbox.on then applyHitbox() end
end, 1, "", nil, "studs")

-- painel da engrenagem: opacidade + cor
settingsPanel = new("Frame", {
    Size = UDim2.new(1, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    LayoutOrder = 20,
    BackgroundTransparency = 1,
    Visible = false,
}, hbList)
new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, settingsPanel)

makeSlider(settingsPanel, 1, "Opacidade", 0, 100, math.floor(hitbox.opacity * 100 + 0.5), function(v)
    hitbox.opacity = v / 100
    if hitbox.on then applyHitbox() end
end, 5, "", nil, "%")

local colorRow = rowBase(settingsPanel, 2, 56, "Cor", "", nil, 240)
local PALETTE = {
    Color3.fromRGB(168, 85, 247),
    Color3.fromRGB(236, 72, 153),
    Color3.fromRGB(34, 211, 238),
    Color3.fromRGB(74, 222, 128),
    Color3.fromRGB(250, 204, 21),
    Color3.fromRGB(248, 113, 113),
}
local swatches = {}
local function setPalette(col)
    hitbox.color = col
    for _, sw in ipairs(swatches) do
        local on = (sw.color == col)
        sw.stroke.Color = on and Color3.fromRGB(255, 255, 255) or C.stroke
        sw.stroke.Thickness = on and 2 or 1
    end
    if hitbox.on then applyHitbox() end
end
for i, col in ipairs(PALETTE) do
    local b = new("TextButton", {
        Size = UDim2.new(0, 26, 0, 26),
        Position = UDim2.new(1, -((#PALETTE - i + 1) * 34) - 6, 0.5, -13),
        BackgroundColor3 = col,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
    }, colorRow)
    corner(b, UDim.new(0, 8))
    local st = new("UIStroke", { Color = C.stroke, Thickness = 1 }, b)
    swatches[#swatches + 1] = { btn = b, color = col, stroke = st }
    onClick(b, function() setPalette(col) end)
end
setPalette(hitbox.color)

onClick(gearBtn, function()
    settingsPanel.Visible = not settingsPanel.Visible
    gearBtn.BackgroundColor3 = settingsPanel.Visible and C.purple or PANEL_BTN
end)

-- mantem o tamanho/cor aplicados (a bola pode trocar a cada ponto)
bind(RunService.RenderStepped, function()
    if hitbox.on then applyHitbox() end
end)

-- status da bola (ajuda a ver se achou e se o jogo desfez o tamanho)
local statusLbl = new("TextLabel", {
    Size = UDim2.new(1, 0, 0, 22),
    LayoutOrder = 100,
    BackgroundTransparency = 1,
    Font = FONT_M,
    Text = "",
    TextSize = 11,
    TextColor3 = C.muted,
    TextXAlignment = Enum.TextXAlignment.Left,
    Visible = false,
}, hbList)
task.spawn(function()
    while UIX.alive do
        if hitbox.on then
            statusLbl.Visible = true
            local b = ballRef
            if b and b.Parent then
                local ok, txt = pcall(function()
                    return string.format("bola: %s  ·  %.0f studs", b.Name, b.Size.X)
                end)
                statusLbl.Text = ok and txt or "bola: ?"
                statusLbl.TextColor3 = C.green
            else
                statusLbl.Text = "bola não encontrada"
                statusLbl.TextColor3 = C.purple2
            end
        else
            statusLbl.Visible = false
        end
        task.wait(0.4)
    end
end)


------------------------------------------------------------------------
-- exporta para os outros modulos
F.ballRef = function() return ballRef end
UIX.hitboxCleanup = restoreHitbox
F.getBall, F.hitbox, F.inCharacter, F.combatList = getBall, hitbox, inCharacter, hbList
end

end)()
M["esp"] = (function()
-- Fusion Hub · modulo esp
return function(F)
local C, FONT_M, LP, Players, RunService, UIX, Workspace, bind, getBall, hitbox, inCharacter, makeList, makeToggle, new, pages = F.C, F.FONT_M, F.LP, F.Players, F.RunService, F.UIX, F.Workspace, F.bind, F.getBall, F.hitbox, F.inCharacter, F.makeList, F.makeToggle, F.new, F.pages
-- ESP: HEADLINE + BALL PREDICTOR  (tudo em do...end: limite de locals)
------------------------------------------------------------------------
do
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local CollectionService = game:GetService("CollectionService")

    -- CONFIG (valores do jogo, lidos de Configuration.Game.Physics no dump de 15/12;
    -- se o require funcionar, usa os valores ao vivo)
    local PHYS = { gravity = 17, radius = 1.2835, bounce = 0.9, friction = 0.7 }
    pcall(function()
        local p = require(ReplicatedStorage.Configuration.Game).Physics
        PHYS.gravity = tonumber(p.Gravity) or PHYS.gravity
        PHYS.radius = tonumber(p.Radius) or PHYS.radius
        PHYS.bounce = tonumber(p.Bounciness) or PHYS.bounce
        PHYS.friction = tonumber(p.Friction) or PHYS.friction
    end)
    local SIM = { step = 0.08, maxT = 3.6, hz = 12, maxBounces = 3, minSpeed = 3 }

    local esp = { head = false, headForce = false, pred = false, force = false, thick = 10, range = 15 }
    local headParts = {}   -- holders (Part) de cada jogador
    local headFx = {}      -- Beam 3D + ponto no impacto: some atras de paredes
    local pad, padFx = nil, nil
    local pred = { pts = {}, land = nil, lastSim = 0, lastPos = nil, lastT = 0, vel = Vector3.new(0, 0, 0), lastBall = nil, state = "", samples = {}, disp = nil, eta = nil, settle = false, frameT = nil }

    local function excludeList()
        local f = {}
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr.Character then f[#f + 1] = plr.Character end
        end
        local fx = Workspace:FindFirstChild("Effects")
        if fx then f[#f + 1] = fx end
        local b = F.ballRef()
        if b and b.Parent then
            f[#f + 1] = (b.Parent ~= Workspace) and b.Parent or b
        end
        return f
    end

    ------------------------------------------------------------------
    -- HEADLINE: linha da cabeca ate onde ela aponta (para na 1a parede)
    ------------------------------------------------------------------
    local headParams = RaycastParams.new()
    headParams.FilterType = Enum.RaycastFilterType.Exclude
    headParams.IgnoreWater = true

    local function hideHead()
        for _, fx in pairs(headFx) do
            pcall(function()
                fx.beam.Enabled = false
                fx.dot.Transparency = 1
            end)
        end
    end

    local function makeHeadFx(plr)
        local holder = new("Part", {
            Name = "FusionHeadline",
            Anchored = true,
            CanCollide = false,
            CanQuery = false,
            CanTouch = false,
            CastShadow = false,
            Transparency = 1,
            Size = Vector3.new(0.2, 0.2, 0.2),
            Parent = Workspace,
        })
        local a0 = new("Attachment", {}, holder)
        local a1 = new("Attachment", {}, holder)
        local beam = new("Beam", {
            Attachment0 = a0,
            Attachment1 = a1,
            FaceCamera = true,
            Segments = 1,
            LightEmission = 1,
            LightInfluence = 0,
            Brightness = 2,
            ZOffset = 0,
            Enabled = false,
            Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), C.purple2),
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.05),
                NumberSequenceKeypoint.new(0.6, 0.25),
                NumberSequenceKeypoint.new(1, 0.7),
            }),
        }, holder)
        local dot = new("Part", {
            Name = "FusionHeadlineDot",
            Shape = Enum.PartType.Ball,
            Anchored = true,
            CanCollide = false,
            CanQuery = false,
            CanTouch = false,
            CastShadow = false,
            Material = Enum.Material.Neon,
            Color = C.purple2,
            Transparency = 1,
            Size = Vector3.new(0.5, 0.5, 0.5),
            Parent = holder,
        })
        headParts[plr] = holder
        headFx[plr] = { a0 = a0, a1 = a1, beam = beam, dot = dot }
        return headFx[plr]
    end

    local function updateHead()
        pcall(function() headParams.FilterDescendantsInstances = excludeList() end)
        local w = esp.thick * 0.04            -- largura em studs
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LP then
                local ch = plr.Character
                local head = ch and ch:FindFirstChild("Head")
                local fx = headFx[plr]
                local shown = false
                if head and head:IsA("BasePart") then
                    local d = head.CFrame.LookVector
                    local o = head.Position + d * 0.8
                    local hit = Workspace:Raycast(o, d * esp.range, headParams)
                    local e = hit and hit.Position or (o + d * esp.range)
                    if (e - o).Magnitude > 0.3 then
                        if not (fx and fx.beam.Parent) then fx = makeHeadFx(plr) end
                        fx.a0.WorldPosition = o
                        fx.a1.WorldPosition = e
                        fx.beam.Width0 = w
                        fx.beam.Width1 = w * 0.55
                        fx.beam.Enabled = true
                        if hit then
                            fx.dot.Size = Vector3.new(w * 2, w * 2, w * 2)
                            fx.dot.Position = e
                            fx.dot.Transparency = 0.15
                        else
                            fx.dot.Transparency = 1
                        end
                        shown = true
                    end
                end
                if fx and not shown then
                    fx.beam.Enabled = false
                    fx.dot.Transparency = 1
                end
            end
        end
    end

    ------------------------------------------------------------------
    -- BALL PREDICTOR: mesma fisica do jogo (gravidade, quique, atrito)
    ------------------------------------------------------------------
    local function simulate(pos, vel)
        local f = excludeList()
        for _, inst in ipairs(CollectionService:GetTagged("BallNoCollide")) do
            f[#f + 1] = inst
        end
        local sp = RaycastParams.new()
        sp.FilterType = Enum.RaycastFilterType.Exclude
        sp.IgnoreWater = true
        pcall(function() sp.FilterDescendantsInstances = f end)

        local pts, land, bounces, t = { pos }, nil, 0, 0
        while t < SIM.maxT and bounces <= SIM.maxBounces do
            vel = vel - Vector3.new(0, PHYS.gravity * SIM.step, 0)
            local stepv = vel * SIM.step
            local okc, hit = pcall(function()
                return Workspace:Spherecast(pos, PHYS.radius, stepv, sp)
            end)
            if not okc then hit = Workspace:Raycast(pos, stepv, sp) end
            if hit then
                local center = pos + stepv.Unit * hit.Distance
                local n = hit.Normal
                pts[#pts + 1] = center
                if n.Y > 0.7 then
                    land = hit.Position
                    break
                end
                bounces = bounces + 1
                vel = (vel - n * (2 * vel:Dot(n))) * (PHYS.bounce * PHYS.friction)
                pos = center + n * 0.05
            else
                pos = pos + stepv
                pts[#pts + 1] = pos
            end
            t = t + SIM.step
        end
        return pts, land, t + SIM.step
    end
    UIX.espSim = simulate   -- usado nos testes

    local PAD_D = 5.6          -- diametro do aro (studs)

    local function destroyPad()
        if pad then
            pcall(function() pad:Destroy() end)
            pad = nil
        end
        padFx = nil
    end

    local function hidePred()
        destroyPad()
        pred.samples = {}
        pred.disp, pred.eta, pred.land, pred.settle = nil, nil, nil, false
    end

    local function padPart(name, mat, color, transp, diam, parent)
        return new("Part", {
            Name = name,
            Shape = Enum.PartType.Cylinder,
            Anchored = true,
            CanCollide = false,
            CanQuery = false,
            CanTouch = false,
            CastShadow = false,
            Material = mat,
            Color = color,
            Transparency = transp,
            Size = Vector3.new(0.05, diam, diam),   -- eixo X = espessura; Y/Z = diametro
            Parent = parent,
        })
    end

    local function buildPad()
        -- aro neon + vidro escuro por dentro + disco que cresce ate a bola chegar
        pad = padPart("FusionPredictPad", Enum.Material.Neon, hitbox.color, 0.2, PAD_D, Workspace)
        local plate = padPart("FusionPredictPlate", Enum.Material.SmoothPlastic, Color3.fromRGB(14, 10, 26), 0.5, PAD_D - 0.55, pad)
        local fill = padPart("FusionPredictFill", Enum.Material.Neon, hitbox.color, 0.5, 1, pad)
        local bb = new("BillboardGui", {
            Size = UDim2.new(0, 120, 0, 24),
            StudsOffset = Vector3.new(0, 1.8, 0),
            AlwaysOnTop = true,
            LightInfluence = 0,
            MaxDistance = 400,
            Adornee = pad,
        }, pad)
        new("TextLabel", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Text = "prediction",
            TextColor3 = Color3.new(1, 1, 1),
            TextSize = 15,
            Font = Enum.Font.GothamBold,
            TextStrokeColor3 = Color3.new(0, 0, 0),
            TextStrokeTransparency = 0.35,
        }, bb)
        padFx = { ring = pad, plate = plate, fill = fill }
    end

    local function renderPad(dt)
        if pred.land then
            if not (pad and pad.Parent and padFx) then
                destroyPad()
                local okb, errb = pcall(buildPad)
                if not okb then
                    destroyPad()
                    pred.state = "erro no circulo: " .. tostring(errb)
                    return
                end
            end
            -- ponto suavizado: so se mexe quando a previsao muda de verdade (sem tremer)
            local target = pred.land
            if not pred.disp then
                pred.disp = target
            else
                local d = target - pred.disp
                local dist = d.Magnitude
                if dist > 10 then
                    pred.disp = target                       -- jogada nova: pula pro lugar
                    pred.settle = false
                else
                    if dist > 0.4 then pred.settle = true end
                    if pred.settle then
                        pred.disp = pred.disp + d * (1 - math.exp(-dt * 8))
                        if dist < 0.08 then pred.settle = false end
                    end
                end
            end
            -- progresso ate a bola cair: o disco de dentro cresce ate encostar no aro
            local prog = pred.eta and (1 - math.clamp(pred.eta / 1.1, 0, 1)) or 0
            local col = hitbox.color
            local base = CFrame.new(pred.disp + Vector3.new(0, 0.1, 0)) * CFrame.Angles(0, 0, math.pi / 2)
            padFx.ring.Color = col
            padFx.ring.CFrame = base
            padFx.plate.CFrame = base + Vector3.new(0, 0.04, 0)
            local fd = (PAD_D - 0.7) * (0.1 + 0.9 * prog)
            padFx.fill.Size = Vector3.new(0.05, fd, fd)
            padFx.fill.Color = col:Lerp(Color3.new(1, 1, 1), 0.55 * prog * prog)
            padFx.fill.Transparency = 0.55 - 0.3 * prog
            padFx.fill.CFrame = base + Vector3.new(0, 0.08, 0)
            if pred.tag then
                pred.state = string.format("ok  %s  %.1fs", pred.tag, pred.eta or 0)
            else
                pred.state = string.format("ok  v=%.0f  %.1fs", pred.vel.Magnitude, pred.eta or 0)
            end
        else
            pred.state = "sem ponto de queda"
            destroyPad()
        end
    end

    ------------------------------------------------------------------
    -- SAQUE / SPIKE: aro na bola quando ela esta na mao; quando o jogador
    -- pula perto da bola, o aro vai pra onde a mira dele cai.
    -- PREMISSA (nao verificada em jogo): o spike sai ~SPIKE.pitch graus para baixo
    -- na direcao que ele mira (camera para voce, direcao do corpo para os outros).
    ------------------------------------------------------------------
    local SPIKE = { pitch = math.rad(15), minD = 14, maxD = 45, nearMe = 12, nearOther = 7 }
    local floorParams = RaycastParams.new()
    floorParams.FilterType = Enum.RaycastFilterType.Exclude
    floorParams.IgnoreWater = true

    local function floorAt(x, y, z)
        pcall(function() floorParams.FilterDescendantsInstances = excludeList() end)
        local r = Workspace:Raycast(Vector3.new(x, y + 2, z), Vector3.new(0, -120, 0), floorParams)
        return r and r.Position.Y or (y - 3)
    end

    local function holderOf(ball)
        for _, plr in ipairs(Players:GetPlayers()) do
            local ch = plr.Character
            if ch and ball:IsDescendantOf(ch) then
                local hrp = ch:FindFirstChild("HumanoidRootPart")
                if hrp then return plr, hrp end
            end
        end
    end

    local function airborne(plr, hrp)
        local ch = plr.Character
        local hum = ch and ch:FindFirstChildOfClass("Humanoid")
        if not hum then return false end
        local st = hum:GetState()
        if st == Enum.HumanoidStateType.Freefall or st == Enum.HumanoidStateType.Jumping then return true end
        return hrp.Position.Y - floorAt(hrp.Position.X, hrp.Position.Y, hrp.Position.Z) > 3.5
    end

    local function aimDir(plr, hrp)
        local look
        if plr == LP then
            local cam = Workspace.CurrentCamera
            look = cam and cam.CFrame.LookVector or hrp.CFrame.LookVector
        else
            look = hrp.CFrame.LookVector
        end
        local f = Vector3.new(look.X, 0, look.Z)
        if f.Magnitude < 1e-3 then f = Vector3.new(0, 0, -1) end
        return f.Unit
    end

    local function aimPredict(ball)
        -- 1) bola na mao de alguem: aro nos pes dele
        local plr, hrp = holderOf(ball)
        if plr then
            local p = hrp.Position
            return { land = Vector3.new(p.X, floorAt(p.X, p.Y, p.Z), p.Z), eta = 0.9, tag = "saque" }
        end
        -- 2) jogador no ar perto da bola (spike): onde a mira dele cai
        local best, bd = nil, 1e9
        for _, pl in ipairs(Players:GetPlayers()) do
            local ch = pl.Character
            local r = ch and ch:FindFirstChild("HumanoidRootPart")
            if r then
                local d = (ball.Position - r.Position).Magnitude
                local lim = (pl == LP) and SPIKE.nearMe or SPIKE.nearOther
                if d < lim and d < bd and airborne(pl, r) then best, bd = pl, d end
            end
        end
        if not best then return nil end
        local r = best.Character.HumanoidRootPart
        local dir = aimDir(best, r)
        local head = r.Position + Vector3.new(0, 1.5, 0)
        local gy = floorAt(head.X, head.Y, head.Z)
        local h = math.max(head.Y - gy, 1)
        local dist = math.clamp(h / math.tan(SPIKE.pitch), SPIKE.minD, SPIKE.maxD)
        local x, z = head.X + dir.X * dist, head.Z + dir.Z * dist
        return { land = Vector3.new(x, floorAt(x, head.Y, z), z), eta = 0.6, tag = "spike" }
    end

    local function updatePred()
        local ball = getBall()
        if not ball or not ball.Parent then
            pred.state = "sem bola"
            pred.tag = nil
            hidePred()
            return
        end
        local now = os.clock()
        local dt = pred.frameT and math.clamp(now - pred.frameT, 0, 0.1) or 0
        pred.frameT = now

        local okA, aim = pcall(aimPredict, ball)
        if okA and aim then
            pred.samples = {}
            pred.lastBall = nil
            pred.land, pred.eta, pred.tag = aim.land, aim.eta, aim.tag
            renderPad(dt)
            return
        end
        pred.tag = nil
        if inCharacter(ball) then
            pred.state = "bola na mao"
            hidePred()
            return
        end
        local pos = ball.Position

        -- velocidade: media das ultimas amostras (~0.2s) corrigida pela gravidade
        local S = pred.samples
        if pred.lastBall ~= ball or (S[#S] and now - S[#S].t > 0.25) then
            S = {}
            pred.samples = S
            pred.lastBall = ball
            pred.disp, pred.eta = nil, nil
        end
        S[#S + 1] = { t = now, p = pos }
        while #S > 3 and now - S[1].t > 0.22 do table.remove(S, 1) end
        if #S >= 6 then
            -- quique ou rebatida no meio da janela: fica so com a parte nova
            local m = math.floor(#S / 2)
            local v1 = (S[m].p - S[1].p) / math.max(S[m].t - S[1].t, 1e-3)
            local v2 = (S[#S].p - S[m].p) / math.max(S[#S].t - S[m].t, 1e-3)
            if (v1 - v2).Magnitude > 10 then
                for _ = 1, m - 1 do table.remove(S, 1) end
            end
        end
        local span = S[#S].t - S[1].t
        if #S < 3 or span < 0.04 then
            pred.state = "calculando..."
            destroyPad()
            return
        end
        pred.vel = (S[#S].p - S[1].p) / span + Vector3.new(0, -PHYS.gravity * span / 2, 0)

        if pred.vel.Magnitude < SIM.minSpeed then
            pred.state = string.format("bola parada (v=%.1f)", pred.vel.Magnitude)
            destroyPad()
            pred.disp, pred.eta = nil, nil
            return
        end

        if pred.eta then pred.eta = math.max(0, pred.eta - dt) end
        if now - pred.lastSim > 1 / SIM.hz then
            pred.lastSim = now
            local pts, land, eta = simulate(pos, pred.vel)
            pred.pts, pred.land = pts, land
            if land then
                pred.eta = pred.eta and (pred.eta + (eta - pred.eta) * 0.3) or eta
            else
                pred.eta = nil
            end
        end

        renderPad(dt)
    end

    ------------------------------------------------------------------
    -- loop + UI + limpeza
    ------------------------------------------------------------------
    local headWasOn = false
    bind(RunService.RenderStepped, function()
        if not UIX.alive then return end
        if esp.head or esp.headForce then
            headWasOn = true
            local ok = pcall(updateHead)
            if not ok then hideHead() end
        elseif headWasOn then
            headWasOn = false
            hideHead()
        end
        if esp.pred or esp.force then
            local ok, err = pcall(updatePred)
            if not ok then
                pred.state = "erro: " .. tostring(err)
                hidePred()
            end
        end
    end)

    bind(Players.PlayerRemoving, function(plr)
        local p = headParts[plr]
        if p then
            pcall(function() p:Destroy() end)
            headParts[plr] = nil
            headFx[plr] = nil
        end
    end)

    local espList = makeList(pages.esp, 0)
    makeToggle(espList, 0, "Headline", false, function(on)
        esp.head = on
        if not on then hideHead() end
    end)
    makeToggle(espList, 1, "Ball predictor", false, function(on)
        esp.pred = on
        if not on then hidePred() end
    end)
    local predLbl = new("TextLabel", {
        Size = UDim2.new(1, 0, 0, 34),
        LayoutOrder = 2,
        BackgroundTransparency = 1,
        Font = FONT_M,
        Text = "",
        TextSize = 11,
        TextWrapped = true,
        TextColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        Visible = false,
    }, espList)
    task.spawn(function()
        while UIX.alive do
            predLbl.Visible = esp.pred
            if esp.pred then
                predLbl.Text = "predictor: " .. tostring(pred.state)
                predLbl.TextColor3 = (string.sub(pred.state, 1, 2) == "ok") and C.green or C.purple2
            end
            task.wait(0.4)
        end
    end)

    F.predGet = function() return pred.disp or pred.land, pred.eta end
    F.predTag = function() return pred.tag end
    F.headForce = function(v)
        esp.headForce = v and true or false
        if not esp.headForce and not esp.head then hideHead() end
    end
    F.predForce = function(v)
        esp.force = v and true or false
        if not esp.force and not esp.pred then hidePred() end
    end

    UIX.espCleanup = function()
        for _, p in pairs(headParts) do pcall(function() p:Destroy() end) end
        headParts = {}
        headFx = {}
        destroyPad()
    end
end

------------------------------------------------------------------------
end

end)()
M["farm"] = (function()
-- Fusion Hub · modulo farm (aba Main: auto farm)
return function(F)
local C, FONT_M, LP, Players, RunService, UIX, Workspace, addLucide, bind, border, corner, getBall, makeList, makeSlider, makeToggle, new, onClick, pages, rowBase = F.C, F.FONT_M, F.LP, F.Players, F.RunService, F.UIX, F.Workspace, F.addLucide, F.bind, F.border, F.corner, F.getBall, F.makeList, F.makeSlider, F.makeToggle, F.new, F.onClick, F.pages, F.rowBase
------------------------------------------------------------------------
-- AUTO FARM
-- Remotes e formatos vindos do probe (VBL, 15/12): ver comentarios.
-- NAO VERIFICADO em jogo: ordem (time, posicao) do RequestJoin, nome do
-- golpe 'Bump', campos escondidos do Interact (o log cortou em "...").
------------------------------------------------------------------------
do
    local ReplicatedStorage = game:GetService("ReplicatedStorage")

    -- CONFIG (valores do jogo; mexer so aqui)
    local CFG = {
        lobbyZ = -500,      -- lobby ~ z -1350, partidas ~ z 0 (probe)
        hitRange = 14,      -- servidor so aceita < 20 studs (Physics.canInteract)
        cooldown = 0.45,    -- tempo entre golpes
        zone = 90,          -- normal: so corre atras da bola dentro dessa distancia da posicao inicial
        mateWait = 2,       -- normal com colegas: segundos esperando um colega tocar antes de tocar de novo
        jumpDelay = 0.07,   -- spike: segundos entre o pulo e o golpe (antes 0.2, batia tarde/fraco)
        opInterval = 0.3,   -- OP: segundos entre cada teleporte na bola
        padRadius = 5,      -- distancia (studs) para considerar que chegou no circulo
        joinRetry = 1.2,      -- segundos ate tentar entrar de novo
        knit = "sleitnick_knit",
        playPath = { "Volleyball Lobby", "Interactables", "PLAY", "Glow" },
    }

    local farm = { on = false, mode = "normal", team = 0, pos = 3 }   -- team 0 = automatico
    local st = { text = "desligado", ok = false, lastJoin = -1e9, lastHit = -1e9, lastPick = -1e9, lastServe = -1e9, lastSb = -1e9, lastNet = -1e9, lastBack = -1e9, lastTp = -1e9, touched = nil, aim = nil, home = nil, last = 0 }

    ------------------------------------------------------------------
    -- remotes do Knit
    ------------------------------------------------------------------
    local cache = {}
    local function knitRoot()
        local idx = ReplicatedStorage:FindFirstChild("Packages")
        idx = idx and idx:FindFirstChild("_Index")
        if not idx then return nil end
        for _, c in ipairs(idx:GetChildren()) do
            if string.sub(c.Name, 1, #CFG.knit) == CFG.knit then
                local k = c:FindFirstChild("knit")
                if k then return k end
            end
        end
    end
    local function remote(service, kind, name)
        local key = service .. kind .. name
        local r = cache[key]
        if r and r.Parent then return r end
        local k = knitRoot()
        local s = k and k:FindFirstChild("Services")
        s = s and s:FindFirstChild(service)
        s = s and s:FindFirstChild(kind)
        r = s and s:FindFirstChild(name)
        cache[key] = r
        return r
    end
    local function call(service, name, ...)
        local r = remote(service, "RF", name)
        if not r then return false, "sem remote " .. service .. "." .. name end
        local args = table.pack(...)
        return pcall(function() return r:InvokeServer(table.unpack(args, 1, args.n)) end)
    end
    local function callAsync(service, name, ...)
        local args = table.pack(...)
        task.spawn(function() call(service, name, table.unpack(args, 1, args.n)) end)
    end

    ------------------------------------------------------------------
    -- util
    ------------------------------------------------------------------
    local function myParts()
        local ch = LP.Character
        if not ch then return nil end
        local hum = ch:FindFirstChildOfClass("Humanoid")
        local hrp = ch:FindFirstChild("HumanoidRootPart")
        if hum and hrp and hum.Health > 0 then return hum, hrp end
    end
    -- bola da partida: CLIENT_BALL_* (nome visto no dump), a mais perto de mim
    local function farmBall(hrp)
        local best, bd = nil, 1e9
        for _, ch in ipairs(Workspace:GetChildren()) do
            if string.sub(ch.Name, 1, 11) == "CLIENT_BALL" then
                local part
                if ch:IsA("BasePart") then
                    part = ch
                else
                    part = ch:FindFirstChild("Cube.001", true)
                    if not (part and part:IsA("BasePart")) then
                        part = nil
                        for _, d in ipairs(ch:GetDescendants()) do
                            if d:IsA("BasePart") then part = d break end
                        end
                    end
                end
                if part then
                    local d = (part.Position - hrp.Position).Magnitude
                    if d < bd then best, bd = part, d end
                end
            end
        end
        if best and bd < 300 then return best end
        return nil
    end
    local function held(ball)
        for _, p in ipairs(Players:GetPlayers()) do
            local ch = p.Character
            if ch and ball:IsDescendantOf(ch) then return true end
        end
        return false
    end
    local function inLobby(hrp) return hrp.Position.Z < CFG.lobbyZ end
    local function flat(v) return Vector3.new(v.X, 0, v.Z) end
    local function unit(v)
        v = flat(v)
        if v.Magnitude < 1e-3 then return Vector3.new(0, 0, -1) end
        return v.Unit
    end
    local function serverId(ball)
        local b = ball
        for _ = 1, 3 do
            if not b then break end
            local a = b:GetAttribute("ServerId")
            if a then return a end
            local n = tonumber(string.match(b.Name, "(%d+)$"))
            if n and n > 1000 then return n end
            b = b.Parent
        end
    end

    -- rede da quadra (parte/modelo chamado "Net"): da centro e orientacao reais
    local function findNet(hrp)
        local n = st.net
        if n and n.Parent then return n end
        st.net = nil
        if os.clock() - st.lastNet < 8 then return nil end
        st.lastNet = os.clock()
        local best, bd = nil, 1e9
        pcall(function()
            for _, d in ipairs(Workspace:GetDescendants()) do
                if (d:IsA("BasePart") or d:IsA("Model")) and string.lower(d.Name) == "net" then
                    local pos = d:IsA("BasePart") and d.Position or d:GetPivot().Position
                    local dist = (pos - hrp.Position).Magnitude
                    if pos.Z > CFG.lobbyZ and dist < 150 and dist < bd then best, bd = d, dist end
                end
            end
        end)
        st.net = best
        if best then print("[FUSION] rede achada: " .. best:GetFullName()) end
        return best
    end
    -- eixo lateral da rede (direcao em que a rede se estende), no plano
    local function netAxis(net)
        local cf, size
        if net:IsA("BasePart") then cf, size = net.CFrame, net.Size
        else cf, size = net:GetBoundingBox() end
        local v, m = cf.RightVector, size.X
        if size.Z > m then v, m = cf.LookVector, size.Z end
        return unit(v)
    end
    -- vetor unitario que aponta do lado inimigo para o MEU lado (home = onde saco/fico)
    local function sideAxis(hrp, center, home)
        local net = findNet(hrp)
        if net then
            local along = netAxis(net)
            local perp = Vector3.new(-along.Z, 0, along.X)
            if flat(home - center):Dot(perp) < 0 then perp = -perp end
            return perp
        end
        return unit(home - center)
    end

    -- centro da quadra = rede (se achada) ou media dos jogadores na partida
    local function courtCenter(hrp)
        local net = findNet(hrp)
        if net then
            local pos = net:IsA("BasePart") and net.Position or net:GetPivot().Position
            return flat(pos)
        end
        local sum, n = flat(hrp.Position), 1
        for _, p in ipairs(Players:GetPlayers()) do
            local r = p ~= LP and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
            if r and r.Position.Z > CFG.lobbyZ then
                sum, n = sum + flat(r.Position), n + 1
            end
        end
        return sum / n
    end
    -- colega aproximado: jogador mais perto do mesmo lado do centro
    local function mate(hrp, center)
        local best, bd = nil, 1e9
        local mine = flat(hrp.Position) - center
        for _, p in ipairs(Players:GetPlayers()) do
            local r = p ~= LP and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
            if r and r.Position.Z > CFG.lobbyZ then
                local rel = flat(r.Position) - center
                local d = (r.Position - hrp.Position).Magnitude
                if rel:Dot(mine) > 0 and d < bd then best, bd = r, d end
            end
        end
        return best
    end

    -- ponto livre na quadra adversaria (o mais longe dos oponentes)
    local function scoreTarget(hrp, center)
        local home = st.home or hrp.Position
        local me = flat(home)
        local ax = -sideAxis(hrp, center, home)
        local lat = Vector3.new(-ax.Z, 0, ax.X)
        local opp = {}
        for _, p in ipairs(Players:GetPlayers()) do
            local r = p ~= LP and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
            if r and r.Position.Z > CFG.lobbyZ and (flat(r.Position) - center):Dot(ax) > 0 then
                opp[#opp + 1] = flat(r.Position)
            end
        end
        local best, bs = center + ax * 16, -1
        for _, depth in ipairs({ 10, 18, 26 }) do
            for _, l in ipairs({ -14, -7, 0, 7, 14 }) do
                local pt = center + ax * depth + lat * l
                local sc = 100
                for _, o in ipairs(opp) do
                    local d = (o - pt).Magnitude
                    if d < sc then sc = d end
                end
                if sc > bs then best, bs = pt, sc end
            end
        end
        return best
    end
    ------------------------------------------------------------------
    -- golpe: CreateHitbox + Interact (formato do probe)
    ------------------------------------------------------------------
    -- pula pelo proprio controlador do jogo (com a animacao); false se nao achar
    local function doJump()
        local ok = pcall(function()
            local Knit = require(ReplicatedStorage.Packages.Knit)
            Knit.GetController("GameController"):PerformJump(nil, nil, nil, nil)
        end)
        if ok then callAsync("GameService", "RegisterMoved", "Jump") end
        return ok
    end

    local function hit(move, ball, look, moveDir, jumping)
        local sid = serverId(ball)
        if not sid then st.text = "bola sem ServerId" return false end
        local key = move .. tostring(math.floor(os.clock() * 1000) % 1000000)
        local viaGame = false
        if jumping then viaGame = doJump() end
        if jumping and not viaGame then
            callAsync("BallService", "Jump", true)
            callAsync("GameService", "RegisterMoved", "Jump")
            callAsync("BallService", "UpdateTilt", 0, 1, 0)
            task.delay(0.35, function() callAsync("BallService", "Jump", false) end)
        end
        st.aim = { look = look, untilT = os.clock() + 0.5 }   -- camera vira pro alvo
        local function send()
            callAsync("BallService", "CreateHitbox", {
                BallId = sid, Charge = 1, Key = key,
                ClientTimestamp = Workspace:GetServerTimeNow(), Move = move,
            })
            callAsync("BallService", "Interact", {
                Charge = 1, Move = move, SpecialCharge = 0,
                TiltDirection = Vector3.new(0, 1, 0), BallId = sid,
                MoveDirection = (moveDir and moveDir.Magnitude > 0) and moveDir or (move == "Spike" and look or Vector3.new(0, 0, 0)), Key = key,
                From = "Client", LookVector = look,
                Timestamp = Workspace:GetServerTimeNow(), ClientCanRunSpecial = false,
            })
        end
        if jumping then task.delay(CFG.jumpDelay, send) else send() end
        st.lastHit = os.clock()
        st.text = move .. " ->bola " .. tostring(sid)
        return true
    end

    ------------------------------------------------------------------
    -- tela "Escolha a Equipe e a Posicao": acha e clica nas camisas
    ------------------------------------------------------------------
    local GuiService = game:GetService("GuiService")
    local function pgui() return LP:FindFirstChildOfClass("PlayerGui") or LP:FindFirstChild("PlayerGui") end
    local function shown(g, root)
        local cur = g
        while cur and cur ~= root.Parent do
            if cur:IsA("GuiObject") and not cur.Visible then return false end
            if cur:IsA("ScreenGui") and not cur.Enabled then return false end
            cur = cur.Parent
        end
        return true
    end
    local function numberOf(b)
        local n = tonumber(string.match(b.Text or "", "^%s*(%d)%s*$"))
        if n then return n end
        for _, d in ipairs(b:GetDescendants()) do
            if d:IsA("TextLabel") then
                n = tonumber(string.match(d.Text or "", "^%s*(%d)%s*$"))
                if n then return n end
            end
        end
    end
    local function findPicker()
        local pg = pgui()
        if not pg then return nil end
        for _, sg in ipairs(pg:GetChildren()) do
            if sg:IsA("ScreenGui") and sg.Enabled and sg ~= UIX.screen and sg.Name ~= "FusionProbe" then
                for _, d in ipairs(sg:GetDescendants()) do
                    if d:IsA("TextLabel") and d.Text ~= "" then
                        local t = string.lower(d.Text)
                        if (string.find(t, "equipe", 1, true) and string.find(t, "posi", 1, true))
                            or (string.find(t, "team", 1, true) and string.find(t, "position", 1, true)) then
                            if shown(d, sg) then return sg end
                        end
                    end
                end
            end
        end
        -- plano B: ScreenGui com 2+ botoes numerados visiveis (camisas)
        for _, sg in ipairs(pg:GetChildren()) do
            if sg:IsA("ScreenGui") and sg.Enabled and sg ~= UIX.screen and sg.Name ~= "FusionProbe" and sg.Name ~= "FusionLoader" then
                local n = 0
                for _, d in ipairs(sg:GetDescendants()) do
                    if d:IsA("GuiButton") and shown(d, sg) and d.AbsoluteSize.X > 8 and numberOf(d) then
                        n = n + 1
                        if n >= 2 then return sg end
                    end
                end
            end
        end
    end
    -- slot = ancestral do botao que ainda tem so 1 botao numerado; ocupado se tem nome/avatar
    local function slotRoot(btn, sg)
        local cur = btn
        while cur.Parent and cur.Parent ~= sg do
            local n = 0
            for _, d in ipairs(cur.Parent:GetDescendants()) do
                if d:IsA("GuiButton") and numberOf(d) then n = n + 1 if n > 1 then break end end
            end
            if n > 1 then break end
            cur = cur.Parent
        end
        return cur
    end
    local function isTaken(root)
        for _, d in ipairs(root:GetDescendants()) do
            if d:IsA("TextLabel") and shown(d, root) then
                local t = d.Text or ""
                if t ~= "" and not string.match(t, "^%s*%d%s*$") then return true end
            elseif (d:IsA("ImageLabel") or d:IsA("ViewportFrame")) and shown(d, root) then
                local img = d:IsA("ImageLabel") and d.Image or ""
                if string.find(img, "rbxthumb", 1, true) or string.find(img, "headshot", 1, true)
                    or string.find(img, "Avatar", 1, true) then return true end
            end
        end
        return false
    end
    -- slots numerados: livres primeiro, no time com vaga (automatico) ou no time escolhido
    local function candidates(sg)
        local mid = (sg.AbsoluteSize.X or 0) / 2
        local all, free = {}, { [1] = 0, [2] = 0 }
        for _, d in ipairs(sg:GetDescendants()) do
            if d:IsA("GuiButton") and shown(d, sg) and d.AbsoluteSize.X > 8 then
                local n = numberOf(d)
                if n then
                    local cx = d.AbsolutePosition.X + d.AbsoluteSize.X / 2
                    local side = (cx < mid) and 1 or 2
                    local taken = isTaken(slotRoot(d, sg))
                    all[#all + 1] = { b = d, n = n, side = side, taken = taken }
                    if not taken then free[side] = free[side] + 1 end
                end
            end
        end
        local want = farm.team
        if want == 0 then want = (free[1] >= free[2]) and 1 or 2 end
        table.sort(all, function(a, c)
            if a.taken ~= c.taken then return not a.taken end
            local am, cm = (a.side == want) and 0 or 1, (c.side == want) and 0 or 1
            if am ~= cm then return am < cm end
            return a.n < c.n
        end)
        return all, free
    end
    -- diagnostico: lista o que esta visivel na tela (botoes e textos curtos) e copia
    local function dumpGui()
        local pg = pgui()
        if not pg then return end
        local out = {}
        for _, sg in ipairs(pg:GetChildren()) do
            if sg:IsA("ScreenGui") and sg.Enabled and sg ~= UIX.screen and sg.Name ~= "FusionLoader" then
                for _, d in ipairs(sg:GetDescendants()) do
                    local isBtn = d:IsA("GuiButton")
                    local isTxt = d:IsA("TextLabel") and d.Text ~= "" and #d.Text <= 40
                    if (isBtn or isTxt) and shown(d, sg) and d.AbsoluteSize.X > 4 then
                        local path = d:GetFullName():gsub("^Players%.[^.]+%.PlayerGui%.", "")
                        out[#out + 1] = string.format("%s %s '%s' %dx%d", d.ClassName, path, isTxt and d.Text or (d:IsA("TextButton") and d.Text or ""), d.AbsoluteSize.X, d.AbsoluteSize.Y)
                    end
                end
            end
        end
        local txt = "FUSION GUI DUMP\n" .. table.concat(out, "\n")
        if #txt > 19000 then txt = string.sub(txt, 1, 19000) end
        pcall(function() if setclipboard then setclipboard(txt) end end)
        return #out
    end
    local function clickBtn(b, sg)
        pcall(function() if firesignal then firesignal(b.MouseButton1Click) end end)
        pcall(function() if firesignal then firesignal(b.Activated) end end)
        pcall(function()
            local vim = game:GetService("VirtualInputManager")
            local p = b.AbsolutePosition + b.AbsoluteSize / 2
            local inset = sg.IgnoreGuiInset and 0 or GuiService:GetGuiInset().Y
            vim:SendMouseButtonEvent(p.X, p.Y + inset, 0, true, game, 1)
            vim:SendMouseButtonEvent(p.X, p.Y + inset, 0, false, game, 1)
        end)
        pcall(function()
            local vim = game:GetService("VirtualInputManager")
            local p = b.AbsolutePosition + b.AbsoluteSize / 2
            local inset = sg.IgnoreGuiInset and 0 or GuiService:GetGuiInset().Y
            vim:SendTouchEvent(7, 0, p.X, p.Y + inset)
            vim:SendTouchEvent(7, 2, p.X, p.Y + inset)
        end)
    end

    -- botao de acao do jogo (BUMP/SET/DIVE): Interface.Game.InGameActionsBar.{Mobile,Actions}.<nome>
    local function gameBtn(name)
        local pg = pgui()
        local itf = pg and pg:FindFirstChild("Interface")
        local g = itf and itf:FindFirstChild("Game")
        local bar = g and g:FindFirstChild("InGameActionsBar")
        if not bar then return nil end
        for _, grp in ipairs({ "Mobile", "Actions" }) do
            local f = bar:FindFirstChild(grp)
            local b = f and f:FindFirstChild(name)
            if b and b:IsA("GuiButton") and shown(b, itf) and b.AbsoluteSize.X > 4 then return b, itf end
        end
    end

    -- botao visivel (de qualquer ScreenGui do jogo) cujo texto bate com algum padrao
    local function findByText(pats)
        local pg = pgui()
        if not pg then return nil end
        for _, sg in ipairs(pg:GetChildren()) do
            if sg:IsA("ScreenGui") and sg.Enabled and sg ~= UIX.screen and sg.Name ~= "FusionProbe" and sg.Name ~= "FusionLoader" then
                for _, d in ipairs(sg:GetDescendants()) do
                    if d:IsA("TextLabel") or d:IsA("TextButton") then
                        local t = string.lower(d.Text or "")
                        if t ~= "" then
                            for _, p in ipairs(pats) do
                                if string.find(t, p, 1, true) and shown(d, sg) then
                                    local b = d
                                    while b and not b:IsA("GuiButton") do b = b.Parent end
                                    if b and b:IsA("GuiButton") and b.AbsoluteSize.X > 4 then return b, sg end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    -- botao LANCAR visivel = e a minha vez de sacar (some quando a bola sai da mao)
    local SERVE_NAMES = { serve = true, launch = true, toss = true, throw = true, lancar = true }
    local SERVE_TEXT = { ["lan\195\167ar"] = true, ["lan\195\135ar"] = true, lancar = true, launch = true, serve = true, saque = true }
    local function serveButton()
        -- botao ja conhecido: so olha se esta visivel (barato, todo passo)
        local k = st.sbAny
        if k and k.Parent then
            if st.sbsg and shown(k, st.sbsg) and k.AbsoluteSize.X > 4 then return k, st.sbsg end
            return nil
        end
        st.sbAny = nil
        -- ainda nao achado: varre a interface de vez em quando (caro)
        if os.clock() - st.lastSb < 1 then return nil end
        st.lastSb = os.clock()
        local pg = pgui()
        local itf = pg and pg:FindFirstChild("Interface")
        if not itf then return nil end
        for _, d in ipairs(itf:GetDescendants()) do
            if d:IsA("GuiObject") then
                local hit_ = SERVE_NAMES[string.lower(d.Name)]
                if not hit_ and (d:IsA("TextLabel") or d:IsA("TextButton")) then
                    hit_ = SERVE_TEXT[string.lower((d.Text or ""):match("^%s*(.-)%s*$"))]
                end
                if hit_ and shown(d, itf) then
                    local g = d
                    while g and not g:IsA("GuiButton") do g = g.Parent end
                    if g and g:IsA("GuiButton") and g.AbsoluteSize.X > 4 and shown(g, itf) then
                        st.sbAny, st.sbsg = g, itf
                        return g, itf
                    end
                end
            end
        end
        return nil
    end
    -- Saque real (decompile Registry.Toss): 1o toque no Toss mostra a bola de forca
    -- (IsPowerBallVisible); 2o toque, 0.5s+ depois, chama GameService.RF.Serve(direcao, carga).
    -- Entao: clica, espera 0.65s, clica de novo. Os argumentos reais de Serve sao aprendidos
    -- quando voce sacar uma vez na mao (hook) e reaproveitados; nada e inventado.
    local function learnServe()
        if st.serveHook then return end
        st.serveHook = true
        pcall(function()
            if not (hookmetamethod and getnamecallmethod) then return end
            local old
            old = hookmetamethod(game, "__namecall", function(self, ...)
                local m = getnamecallmethod()
                if m == "InvokeServer" and typeof(self) == "Instance" and self.Name == "Serve" and not st.serveBusy then
                    st.serveArgs = table.pack(...)
                    st.serveLearned = os.clock()
                end
                return old(self, ...)
            end)
        end)
    end
    local function doServe(b, sg)
        learnServe()
        local now = os.clock()
        if now - st.lastServe < 0.65 then return end
        st.lastServe = now
        if not b then return end
        -- ciclo: fase 0 = mostrar bola de forca, fase 1 = lancar
        if now - (st.serveAt or -1e9) > 4 then st.servePh = 0 end
        st.serveAt = now
        clickBtn(b, sg)
        if st.servePh == 0 then
            st.servePh = 1
            st.text = "saque: mostrando forca"
        else
            st.servePh = 0
            st.text = "saque: lancando"
            -- reforco: reenvia o Serve real com os argumentos aprendidos
            if st.serveArgs then
                local r = remote("GameService", "RF", "Serve")
                if r then
                    task.spawn(function()
                        st.serveBusy = true
                        pcall(function() r:InvokeServer(table.unpack(st.serveArgs, 1, st.serveArgs.n)) end)
                        st.serveBusy = false
                    end)
                end
            end
        end
    end
    -- tela real do jogo: Interface.TeamSelection.{1,2}.TeamHolder.<slot> (ImageButton);
    -- o numero da posicao esta em PlayerPosition; slot ocupado tem Username/Headshot
    local function teamSlots()
        local pg = pgui()
        local itf = pg and pg:FindFirstChild("Interface")
        local ts = itf and itf:FindFirstChild("TeamSelection")
        if not (ts and ts:IsA("GuiObject") and shown(ts, itf)) then return nil end
        local list, free, mine = {}, { [1] = 0, [2] = 0 }, nil
        for t = 1, 2 do
            local tf = ts:FindFirstChild(tostring(t))
            local th = tf and tf:FindFirstChild("TeamHolder")
            if th then
                for _, b in ipairs(th:GetChildren()) do
                    if b:IsA("GuiButton") then
                        local pl = b:FindFirstChild("PlayerPosition")
                        local pos = pl and tonumber(pl.Text)
                        local un, hs = b:FindFirstChild("Username"), b:FindFirstChild("Headshot")
                        local taken = (un and un.Text ~= "") or (hs and hs.Visible) or false
                        if pos and un and un.Text == "@" .. LP.Name then mine = { team = t, pos = pos } end
                        if pos then
                            list[#list + 1] = { team = t, pos = pos, btn = b, taken = taken }
                            if not taken then free[t] = free[t] + 1 end
                        end
                    end
                end
            end
        end
        local want = (free[1] >= free[2]) and 1 or 2   -- time com mais vagas
        local out = {}
        for _, e in ipairs(list) do if not e.taken then out[#out + 1] = e end end
        table.sort(out, function(a, c)
            local am, cm = (a.team == want) and 0 or 1, (c.team == want) and 0 or 1
            if am ~= cm then return am < cm end
            return a.pos < c.pos
        end)
        return out, free, itf, mine
    end

    ------------------------------------------------------------------
    -- entrar na partida (circulo PLAY do lobby + RequestJoin)
    ------------------------------------------------------------------
    local function playPad()
        local o = Workspace
        for _, n in ipairs(CFG.playPath) do
            o = o and o:FindFirstChild(n)
        end
        return o
    end
    local function tryJoin()
        st.lastJoin = os.clock()
        task.spawn(function()
            task.wait(0.5)
            -- sem a tela: tenta todos os (time, posicao) em sequencia ate entrar
            st.joinIdx = (st.joinIdx or -1) + 1
            local team, pos = st.joinIdx % 2 + 1, math.floor(st.joinIdx / 2) % 6 + 1
            local ok, res = call("GameService", "RequestJoin", team, pos)
            st.text = string.format("entrando (time %d, pos %d): %s", team, pos,
                ok and tostring(res) or ("erro " .. tostring(res)))
        end)
    end

    ------------------------------------------------------------------
    -- loop
    ------------------------------------------------------------------
    ------------------------------------------------------------------
    -- NORMAL: busca da bola (intercepta a trajetoria), posicao de espera e toques
    ------------------------------------------------------------------
    local GRAV = 17
    -- velocidade da bola por amostragem (o CLIENT_BALL nem sempre tem velocidade fisica)
    local function ballVel(ball)
        local now = os.clock()
        local b = st.bs
        if not b or b.ball ~= ball then
            b = { ball = ball, p = ball.Position, t = now, v = Vector3.new(0, 0, 0) }
            st.bs = b
            return b.v
        end
        local dt = now - b.t
        if dt >= 0.05 then
            local nv = (ball.Position - b.p) / dt
            if nv.Magnitude > 120 then b.v = Vector3.new(0, 0, 0)       -- teleporte/rebatida: recomeca
            else b.v = b.v * 0.4 + nv * 0.6 end
            b.p, b.t = ball.Position, now
        end
        local ok, av = pcall(function() return ball.AssemblyLinearVelocity end)
        if ok and av and av.Magnitude > 1 and b.v.Magnitude < 1 then return av end
        return b.v
    end

    -- primeiro ponto da trajetoria que da pra alcancar (altura de toque + andando); senao a queda
    local function intercept(hrp, hum, ball, v, floorY)
        local p0 = ball.Position
        local sp = hum.WalkSpeed or 16
        local me = flat(hrp.Position)
        local last = p0
        for i = 0, 40 do
            local t = i * 0.1
            local p = p0 + v * t + Vector3.new(0, -0.5 * GRAV * t * t, 0)
            if p.Y < floorY + 1.2 then
                return Vector3.new(last.X, floorY, last.Z), t
            end
            last = p
            if p.Y <= floorY + 6 and (flat(p) - me).Magnitude <= sp * t + 5 then
                return Vector3.new(p.X, floorY, p.Z), t
            end
        end
        return Vector3.new(last.X, floorY, last.Z), 4
    end

    -- posicao de espera quando a bola esta do outro lado: pouco atras da rede, seguindo a bola
    local function readyPos(hrp, center, ax, ball)
        local home = st.home or hrp.Position
        local net = st.net
        if not (net and net.Parent) then return home end
        local along = netAxis(net)
        local depthHome = flat(home - center):Dot(ax)
        local depth = math.clamp(depthHome * 0.6, 6, 16)
        local lat = math.clamp(flat(ball.Position - center):Dot(along), -14, 14)
        local q = center + ax * depth + along * lat
        return Vector3.new(q.X, hrp.Position.Y, q.Z)
    end

    F.farmDebug = { intercept = intercept, ballVel = ballVel }
    local function stepNormal(hum, hrp, ball)
        if held(ball) then
            hum:MoveTo(hrp.Position)
            st.text = "bola na mao, esperando soltar"
            return
        end
        local center = courtCenter(hrp)
        st.home = st.home or hrp.Position
        local bp = ball.Position
        local v = ballVel(ball)
        local ax = sideAxis(hrp, center, st.home)
        local floorY = hrp.Position.Y - ((hum.HipHeight or 2) + ((hrp.Size and hrp.Size.Y or 2) / 2))
        local d = (bp - hrp.Position).Magnitude
        local bdepth = flat(bp - center):Dot(ax)

        -- posse: bola passou pro outro lado = zera a contagem dos meus toques
        if bdepth < -1.5 then
            st.chain = 0
            st.touched = nil
        end

        -- alvo: ponto de queda do spike detectado, ou ponto de interceptacao da trajetoria
        local land = F.predGet and F.predGet()
        local spike = F.predTag and F.predTag() == "spike" and land
        local target
        if spike then
            target = land
            st.text = "spike detectado, indo pro ponto de queda"
        else
            target = intercept(hrp, hum, ball, v, floorY)
        end

        -- nao atravessa a rede: o que estiver do outro lado vira o ponto mais perto da rede, no meu lado
        local tdepth = flat(target - center):Dot(ax)
        local dest
        if tdepth < 2 then
            local atNet = target + ax * (2 - tdepth)
            local comingToMe = v:Dot(ax) > 2
            if comingToMe or spike or flat(bp - atNet).Magnitude <= CFG.hitRange - 2 then
                dest = atNet
                if not spike then st.text = "bola do outro lado, colando na rede" end
            else
                dest = readyPos(hrp, center, ax, ball)
                local nowd = os.clock()
                if nowd > (st.driftT or 0) then
                    st.driftT = nowd + 2 + math.random() * 2.5
                    st.drift = Vector3.new((math.random() - 0.5) * 4, 0, (math.random() - 0.5) * 4)
                end
                dest = dest + (st.drift or Vector3.new(0, 0, 0))
                st.text = "bola longe, esperando na posicao"
            end
        else
            dest = target
            if not spike then st.text = string.format("indo na bola (%.0f)", d) end
        end

        -- jogador de verdade: erra um pouco o ponto, demora pra reagir e nao muda de ideia a cada frame
        local now = os.clock()
        local sid = serverId(ball)
        if st.noiseId ~= sid then
            st.noiseId = sid
            st.noise = Vector3.new((math.random() - 0.5) * 3, 0, (math.random() - 0.5) * 3)
            st.react = now + 0.12 + math.random() * 0.2          -- bola nova: tempo de reacao
        end
        if v.Magnitude > 4 then
            local vd = unit(v)
            if st.vdir and vd:Dot(st.vdir) < 0.5 then              -- alguem bateu: muda de direcao
                st.react = now + (spike and 0.05 or 0.1 + math.random() * 0.2)
            end
            st.vdir = vd
        end
        if flat(dest - hrp.Position).Magnitude > 6 then dest = dest + (st.noise or Vector3.new(0, 0, 0)) end
        if now < (st.react or 0) then
            dest = st.dest or hrp.Position
        elseif not st.dest or flat(dest - st.dest).Magnitude > 2.5 or now - (st.destT or 0) > 0.4 then
            st.dest, st.destT = dest, now
        else
            dest = st.dest
        end

        local dd = flat(dest - hrp.Position).Magnitude
        if dd <= 1.5 then
            hum:MoveTo(hrp.Position)
        elseif flat(dest - st.home).Magnitude <= CFG.zone then
            hum:MoveTo(Vector3.new(dest.X, hrp.Position.Y, dest.Z))
        else
            hum:MoveTo(Vector3.new(st.home.X, hrp.Position.Y, st.home.Z))
        end

        -- colegas no meu lado (sem contar eu)
        local chain = st.chain or 0
        local mates = 0
        for _, p in ipairs(Players:GetPlayers()) do
            local r = p ~= LP and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
            if r and r.Position.Z > CFG.lobbyZ and flat(r.Position - center):Dot(ax) > 0 then
                mates = mates + 1
            end
        end
        local alone = (mates == 0)

        -- com colegas: depois do meu toque espera alguem tocar (bola sair do alcance) ou CFG.mateWait s
        local t = st.touched
        if t then
            if alone or serverId(ball) ~= t.id or os.clock() - t.t > CFG.mateWait then
                st.touched = nil
            else
                if d > CFG.hitRange + 6 then t.far = true end
                if t.far then st.touched = nil end
            end
        end

        -- so bate quando alcanca e a bola nao esta subindo rapido (espera descer)
        local h = bp.Y - hrp.Position.Y
        local rising = v.Y > 3 and h > 1
        local gap = alone and 0.6 or CFG.cooldown
        if d > CFG.hitRange or os.clock() - st.lastHit < gap then st.hitAt = nil return end
        if rising then st.text = "bola subindo, esperando descer" return end
        if alone and chain >= 3 then
            st.text = "3 toques feitos, esperando a bola voltar"
            return
        end
        if st.touched then
            st.text = "ja toquei, esperando um colega tocar"
            return
        end

        -- nao bate no frame exato em que alcanca: pequeno atraso de gente
        if not st.hitAt then st.hitAt = os.clock() + 0.04 + math.random() * 0.18 end
        if os.clock() < st.hitAt then return end
        st.hitAt = nil

        local m = mate(hrp, center)
        local aim = scoreTarget(hrp, center)
        local toTarget = unit(aim - hrp.Position)
        local move, look, jumping = "Bump", m and unit(m.Position - hrp.Position) or toTarget, false
        if alone then
            -- sozinho: 3 toques = recebe, levanta, ataca no espaco livre (spike sem pular)
            if chain >= 2 or h > 6.5 then
                move, look = "Spike", toTarget
            elseif chain == 1 or h > 3 then
                move, look = "Set", toTarget
            else
                look = toTarget
            end
        elseif spike then
            move, look = "Spike", toTarget                    -- alguem pulou na bola: bate junto
        elseif chain >= 1 and h > 3 then
            move, look = "Spike", toTarget                    -- ja toquei e um colega levantou: ataque
        elseif h > 6.5 then
            move, look = "Spike", toTarget
        elseif h > 3 then
            move = "Set"
        end
        pcall(function() hrp.CFrame = CFrame.new(hrp.Position, hrp.Position + look) end)
        if hit(move, ball, look, Vector3.new(0, 0, 0), jumping) then
            st.chain = chain + 1
            st.touched = { t = os.clock(), id = serverId(ball), far = false }
            st.text = string.format("%s (toque %d%s)", move, st.chain, alone and "/3, sozinho" or "")
        end
    end

    local function stepOP(hum, hrp, ball)
        if held(ball) then
            hum:MoveTo(hrp.Position)
            st.opBall = nil
            st.text = "bola na mao, esperando soltar"
            return
        end
        local center = courtCenter(hrp)
        local look = unit(scoreTarget(hrp, center) - ball.Position)
        -- a cada frame (bind abaixo) o personagem gruda na bola e olha pro alvo
        st.opBall, st.opLook = ball, look
        if os.clock() - st.lastTp < CFG.opInterval then return end
        st.lastTp = os.clock()
        st.text = "OP: seguindo e batendo na bola"
        -- bate 2x por ciclo: botao BUMP do jogo + remote
        for _, d in ipairs({ 0.02, 0.12 }) do
            task.delay(d, function()
                if not (farm.on and ball.Parent) then return end
                local okb, b, itf = pcall(gameBtn, "Bump")
                if okb and b then pcall(clickBtn, b, itf) end
                hit("Bump", ball, look, Vector3.new(0, 0, 0), false)
            end)
        end
    end

    -- vira a camera para o alvo durante o golpe (o jogo usa a camera para mirar)
    bind(RunService.RenderStepped, function()
        local a = st.aim
        if not (a and farm.on) then return end
        if os.clock() > a.untilT then st.aim = nil return end
        pcall(function()
            local cam = Workspace.CurrentCamera
            local pos = cam.CFrame.Position
            local pitch = cam.CFrame.LookVector.Y
            local dir = Vector3.new(a.look.X, 0, a.look.Z).Unit
            local flatMag = math.sqrt(math.max(0, 1 - pitch * pitch))
            cam.CFrame = CFrame.new(pos, pos + Vector3.new(dir.X * flatMag, pitch, dir.Z * flatMag))
        end)
    end)

    -- OP: segue a bola a CADA frame (nao so a cada 0,08 s)
    bind(RunService.Heartbeat, function()
        local b = st.opBall
        if not (b and farm.on and farm.mode == "op" and b.Parent and UIX.alive) then return end
        local _, hrp = myParts()
        if not hrp then return end
        local pos = b.Position + Vector3.new(0, 0.5, 0)
        local look = st.opLook or Vector3.new(0, 0, -1)
        pcall(function() hrp.CFrame = CFrame.new(pos, pos + look) end)
        pcall(function() hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0) end)
    end)

    local acc = 0
    bind(RunService.Heartbeat, function(dt)
        if not UIX.alive or not farm.on then return end
        acc = acc + dt
        if acc < 0.08 then return end
        acc = 0
        local ok, err = pcall(function()
            local hum, hrp = myParts()
            if not hum then st.text = "sem personagem" st.ok = false return end
            -- tela de escolha de time aberta (lobby OU entre partidas): resolve antes de tudo
            local oks, slots, free, itf, mine = pcall(teamSlots)
            if oks and slots then
                if mine then
                    st.ok = true
                    if inLobby(hrp) then
                        st.text = string.format("na vaga (time %d, pos %d), esperando a partida", mine.team, mine.pos)
                        return
                    end
                    -- ja esta na quadra: joga mesmo com a tela de espera aberta
                    local b0 = farmBall(hrp)
                    if not b0 then
                        st.text = string.format("na vaga (time %d, pos %d), esperando a partida", mine.team, mine.pos)
                        return
                    end
                    slots = nil
                end
            end
            if oks and slots then
                if os.clock() - st.lastPick >= 1.2 then
                    st.lastPick = os.clock()
                    if #slots == 0 then
                        st.text = "equipes cheias, esperando vaga"
                    else
                        st.pickIdx = (st.pickIdx or 0) % #slots + 1
                        local c = slots[st.pickIdx]
                        clickBtn(c.btn, itf)
                        callAsync("GameService", "RequestJoin", c.team, c.pos)
                        st.text = string.format("vagas E:%d D:%d | tentando time %d pos %d", free[1], free[2], c.team, c.pos)
                    end
                end
                return
            end
            if inLobby(hrp) then
                st.home = nil
                st.ok = false
                st.joinIdx = st.joinIdx
                local pad = playPad()
                if pad then
                    local dist = flat(pad.Position - hrp.Position).Magnitude
                    if dist > CFG.padRadius then
                        st.arrived = nil
                        hum:MoveTo(Vector3.new(pad.Position.X, hrp.Position.Y, pad.Position.Z))
                        st.text = string.format("andando ate o circulo (%.0f studs)", dist)
                        return
                    end
                end
                st.arrived = st.arrived or os.clock()
                local waited = os.clock() - st.arrived
                if waited < 1 then return end
                local okp, sg = pcall(findPicker)
                if okp and sg then
                    if os.clock() - st.lastPick >= 1.2 then
                        st.lastPick = os.clock()
                        local list, free = candidates(sg)
                        if #list > 0 then
                            -- so os livres (se a deteccao achou algum); senao tenta todos
                            local nfree = free[1] + free[2]
                            local lim = (nfree > 0) and nfree or #list
                            st.pickIdx = (st.pickIdx or 0) % lim + 1
                            local c = list[st.pickIdx]
                            clickBtn(c.b, sg)
                            st.text = string.format("vagas E:%d D:%d | clicando slot %d (lado %d)", free[1], free[2], c.n, c.side)
                        else
                            st.text = "tela de escolha aberta, sem botoes numerados"
                        end
                    end
                elseif waited >= 3 and os.clock() - st.lastJoin >= CFG.joinRetry then
                    if not st.dumped then
                        st.dumped = true
                        local okd, n = pcall(dumpGui)
                        print("[FUSION] tela de escolha nao detectada; dump da GUI copiado (" .. tostring(n) .. " itens)")
                    end
                    tryJoin()
                elseif string.sub(st.text, 1, 7) ~= "entrand" then
                    st.text = "no circulo, esperando a tela abrir..."
                end
                return
            end
            -- minha vez de sacar: botao LANCAR na tela
            local sb, sbsg = serveButton()
            if sb then
                st.opBall = nil
                st.home = hrp.Position            -- lado de casa deste ponto
                st.touched = nil
                st.chain = 0
                hum:MoveTo(hrp.Position)
                st.ok = true
                doServe(sb, sbsg)
                return
            end
            local ball = farmBall(hrp) or getBall()
            if ball and (ball.Position - hrp.Position).Magnitude > 300 then ball = nil end
            if not ball or not ball.Parent then
                st.opBall = nil
                st.ok = true
                st.text = "na partida, esperando bola"
                return
            end
            st.ok = true
            st.home = st.home or hrp.Position
            if farm.mode == "op" then stepOP(hum, hrp, ball) else stepNormal(hum, hrp, ball) end
        end)
        if not ok then st.text = "erro: " .. tostring(err) st.ok = false end
    end)

    ------------------------------------------------------------------
    -- UI: aba Main
    ------------------------------------------------------------------
    local PANEL_BTN = Color3.fromRGB(40, 28, 64)
    local list = makeList(pages.main, 0)
    local panel

    local row = makeToggle(list, 0, "Auto farm", false, function(on)
        farm.on = on
        if F.predForce then F.predForce(on) end
        if F.headForce then F.headForce(on) end
        st.home, st.lastJoin, st.lastHit, st.lastPick, st.pickIdx, st.arrived, st.lastTp, st.dumped = nil, -1e9, -1e9, -1e9, nil, nil, -1e9, nil
        st.chain, st.bs, st.dest, st.react, st.hitAt = 0, nil, nil, nil, nil
        st.touched, st.opBall, st.sbAny, st.net, st.lastSb, st.lastServe, st.serveRem = nil, nil, nil, nil, -1e9, -1e9, nil
        st.text = on and "ligado" or "desligado"
        if not on then
            local hum = myParts()
            if hum then pcall(function() hum:Move(Vector3.new(0, 0, 0)) end) end
        end
    end, 56, "Entra na partida e joga sozinho", nil)

    panel = list

    -- seletor com botoes (modo / time)
    local function segRow(order, label, opts, get, set)
        local r = rowBase(panel, order, 56, label, "", nil, 240)
        local btns = {}
        local function paint()
            for _, b in ipairs(btns) do
                local on = (get() == b.value)
                b.btn.BackgroundColor3 = on and C.purple or PANEL_BTN
                b.btn.TextColor3 = on and Color3.fromRGB(255, 255, 255) or C.muted
            end
        end
        for i, o in ipairs(opts) do
            local b = new("TextButton", {
                Size = UDim2.new(0, 64, 0, 28),
                Position = UDim2.new(1, -((#opts - i + 1) * 72) - 6, 0.5, -14),
                BackgroundColor3 = PANEL_BTN,
                BorderSizePixel = 0,
                AutoButtonColor = false,
                Font = FONT_M,
                Text = o.text,
                TextSize = 12,
                TextColor3 = C.muted,
            }, r)
            corner(b, UDim.new(0, 8))
            btns[#btns + 1] = { btn = b, value = o.value }
            onClick(b, function() set(o.value); paint() end)
        end
        paint()
    end
    segRow(1, "Modo", { { text = "Normal", value = "normal" }, { text = "OP", value = "op" } },
        function() return farm.mode end, function(v) farm.mode = v end)

    local lbl = new("TextLabel", {
        Size = UDim2.new(1, 0, 0, 34),
        LayoutOrder = 100,
        BackgroundTransparency = 1,
        Font = FONT_M,
        Text = "",
        TextSize = 11,
        TextWrapped = true,
        TextColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        Visible = false,
    }, list)
    task.spawn(function()
        while UIX.alive do
            lbl.Visible = farm.on
            if farm.on then
                lbl.Text = "auto farm (" .. farm.mode .. "): " .. tostring(st.text)
                lbl.TextColor3 = st.ok and C.green or C.purple2
            end
            task.wait(0.3)
        end
    end)

    ------------------------------------------------------------------
    -- Combate: Silent Spike (botao na tela; clicou = spike, mesmo no chao)
    ------------------------------------------------------------------
    local UIS = game:GetService("UserInputService")
    local silent = { on = false, btn = nil, dragging = false, moved = false, locked = false }
    local function silentFlash(t)
        local b, l = silent.btn, silent.label
        if not (b and l) then return end
        l.Text = t
        task.delay(0.7, function() if silent.btn == b and l.Parent then l.Text = "SPIKE" end end)
    end
    local function silentSpike()
        local _, hrp = myParts()
        if not hrp then silentFlash("SEM CHAR") return end
        local ball = farmBall(hrp) or getBall()
        if not ball then silentFlash("SEM BOLA") return end
        local d = (ball.Position - hrp.Position).Magnitude
        if d > 18 then silentFlash("LONGE") return end
        if os.clock() - (silent.last or -1e9) < 0.25 then return end   -- anti duplo-clique

        -- lado e colegas (mesma regra do auto farm)
        local center = courtCenter(hrp)
        local ax = sideAxis(hrp, center, st.home or hrp.Position)
        if flat(ball.Position - center):Dot(ax) < -1.5 then      -- bola foi pro outro lado: nova posse
            st.chain, st.touched = 0, nil
        end
        local mates = 0
        for _, p in ipairs(Players:GetPlayers()) do
            local r = p ~= LP and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
            if r and r.Position.Z > CFG.lobbyZ and flat(r.Position - center):Dot(ax) > 0 then mates = mates + 1 end
        end
        local alone = (mates == 0)
        local chain = st.chain or 0
        local t = st.touched
        if t then   -- libera de novo quando alguem tocou (bola saiu do alcance), a bola mudou ou passou o tempo
            if alone or serverId(ball) ~= t.id or os.clock() - t.t > CFG.mateWait or d > CFG.hitRange + 6 then
                st.touched = nil
            end
        end
        if st.touched then silentFlash("JA TOCOU") return end
        if alone and chain >= 3 then silentFlash("3 TOQUES") return end

        local cam = Workspace.CurrentCamera
        local l = cam and cam.CFrame.LookVector or hrp.CFrame.LookVector
        local look = unit(flat(l))
        if look.Magnitude < 0.5 then look = hrp.CFrame.LookVector end
        if hit("Spike", ball, look, look, false) then
            silent.last = os.clock()
            st.chain = chain + 1
            st.touched = { t = os.clock(), id = serverId(ball), far = false }
            silentFlash(alone and ("OK " .. st.chain .. "/3") or "OK")
        else
            silentFlash("ERRO")
        end
    end
    F.silentSpike = silentSpike
    local FONT_B = F.FONT_B or FONT_M
    local function silentLockUI()
        local c = silent.chip
        if c then
            c.Text = silent.locked and "LOCK" or "FREE"
            c.BackgroundColor3 = silent.locked and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(30, 30, 34)
            c.TextColor3 = silent.locked and Color3.fromRGB(0, 0, 0) or Color3.fromRGB(200, 200, 205)
        end
        if silent.stroke then
            silent.stroke.Color = silent.locked and Color3.fromRGB(255, 255, 255) or C.purple
        end
    end
    local function silentShow(on)
        if silent.btn then pcall(function() silent.btn:Destroy() end) silent.btn = nil end
        silent.chip, silent.stroke = nil, nil
        if not on then return end
        local b = new("TextButton", {
            Size = UDim2.new(0, 76, 0, 76),
            Position = silent.pos or UDim2.new(1, -160, 0.5, -38),
            BackgroundColor3 = Color3.fromRGB(10, 10, 14),
            BackgroundTransparency = 0.08,
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Text = "",
            ZIndex = 50,
        }, F.screen)
        corner(b, UDim.new(0, 4))
        silent.stroke = new("UIStroke", { Color = C.purple, Thickness = 2, Transparency = 0.05 }, b)
        new("UIGradient", {
            Rotation = 90,
            Color = ColorSequence.new(Color3.fromRGB(70, 40, 120), Color3.fromRGB(8, 8, 12)),
            Transparency = NumberSequence.new(0.55, 0),
        }, b)
        -- barra de destaque no topo e linha divisoria
        new("Frame", { Size = UDim2.new(1, -16, 0, 2), Position = UDim2.new(0, 8, 0, 22),
            BackgroundColor3 = C.purple, BorderSizePixel = 0, ZIndex = 51 }, b)
        silent.label = new("TextLabel", {
            Size = UDim2.new(1, 0, 0, 30), Position = UDim2.new(0, 0, 0, 30),
            BackgroundTransparency = 1, Font = FONT_B, Text = "SPIKE", TextSize = 19,
            TextColor3 = Color3.fromRGB(255, 255, 255), ZIndex = 52,
        }, b)
        silent.sub = new("TextLabel", {
            Size = UDim2.new(1, 0, 0, 12), Position = UDim2.new(0, 0, 1, -17),
            BackgroundTransparency = 1, Font = FONT_M, Text = "SILENT", TextSize = 9,
            TextColor3 = Color3.fromRGB(170, 170, 180), ZIndex = 52,
        }, b)
        -- chip de trava: toque nele = trava/destrava a posicao do botao
        local chip = new("TextButton", {
            Size = UDim2.new(0, 34, 0, 15), Position = UDim2.new(0, 6, 0, 4),
            BackgroundColor3 = Color3.fromRGB(30, 30, 34), BorderSizePixel = 0,
            AutoButtonColor = false, Font = FONT_B, Text = "FREE", TextSize = 9,
            TextColor3 = Color3.fromRGB(200, 200, 205), ZIndex = 53,
        }, b)
        corner(chip, UDim.new(0, 2))
        silent.btn, silent.chip = b, chip
        silentLockUI()
        chip.MouseButton1Click:Connect(function()
            silent.locked = not silent.locked
            silentLockUI()
        end)
        b.Activated:Connect(function()
            if silent.moved then return end          -- foi arrasto, nao toque
            task.spawn(silentSpike)
        end)
        local startIn, startPos
        local function inChip(pos)
            local cp, cs = chip.AbsolutePosition, chip.AbsoluteSize
            return pos.X >= cp.X and pos.X <= cp.X + cs.X and pos.Y >= cp.Y and pos.Y <= cp.Y + cs.Y
        end
        b.InputBegan:Connect(function(i)
            if inChip(i.Position) then return end   -- toque no chip so trava/destrava
            if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
                silent.dragging, silent.moved = true, false
                startIn, startPos = i.Position, b.Position
            end
        end)
        bind(UIS.InputChanged, function(i)
            if silent.dragging and startIn and not silent.locked
                and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
                local d = i.Position - startIn
                if d.Magnitude > 8 then silent.moved = true end
                if silent.moved and silent.btn == b then
                    b.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
                    silent.pos = b.Position
                end
            end
        end)
        bind(UIS.InputEnded, function(i)
            if silent.dragging and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1) then
                silent.dragging = false
            end
        end)
    end
    if F.combatList then
        makeToggle(F.combatList, 50, "Silent Spike", false, function(on)
            silent.on = on
            silentShow(on)
        end, nil, "botao na tela: toca = spike na bola, mesmo no chao")
        makeToggle(F.combatList, 51, "Travar botao Silent Spike", false, function(on)
            silent.locked = on
            silentLockUI()
        end, nil, "trava a posicao: nao move mais ao arrastar")
    end

    UIX.farmCleanup = function()
        farm.on = false
        silentShow(false)
        if F.predForce then pcall(F.predForce, false) end
        if F.headForce then pcall(F.headForce, false) end
    end
end
end

end)()
M["misc"] = (function()
-- Fusion Hub · modulo misc
return function(F)
local UIX, Workspace, makeList, makeToggle, pages = F.UIX, F.Workspace, F.makeList, F.makeToggle, F.pages
-- MISC: MODO LEVE (forte): apaga texturas, deixa o chao liso, limpa o ceu
------------------------------------------------------------------------
do
    local Lighting = game:GetService("Lighting")
    local lite = { on = false, undo = {}, rec = {}, madeSky = nil, conn = nil, conn2 = nil, token = 0 }
    local FACES = { "SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp" }

    -- muda a propriedade e guarda como desfazer
    local function setp(inst, prop, val)
        local ok, old = pcall(function() return inst[prop] end)
        if not ok then return end
        if pcall(function() inst[prop] = val end) then
            lite.undo[#lite.undo + 1] = function()
                pcall(function() inst[prop] = old end)
            end
        end
    end

    local function liteInst(o)
        if o:IsA("Sky") then
            for _, f in ipairs(FACES) do setp(o, f, "") end
            setp(o, "StarCount", 0)
            setp(o, "CelestialBodiesShown", false)
        elseif o:IsA("Atmosphere") then
            setp(o, "Density", 0)
            setp(o, "Haze", 0)
            setp(o, "Glare", 0)
        elseif o:IsA("PostEffect") or o:IsA("Clouds") then
            setp(o, "Enabled", false)
        end
    end

    -- guarda o valor original no 1o toque
    local function save(o, prop)
        local r = lite.rec[o]
        if not r then
            r = {}
            lite.rec[o] = r
        end
        if r[prop] == nil then
            local ok, v = pcall(function() return o[prop] end)
            if ok then r[prop] = v end
        end
    end

    local function isMine(o)
        if string.sub(o.Name, 1, 6) == "Fusion" then return true end
        local p = o.Parent
        return p ~= nil and string.sub(p.Name, 1, 6) == "Fusion"
    end

    -- apaga a textura/efeito de um objeto do mapa (jogadores e bola ficam intactos)
    local function wipe(o)
        if isMine(o) or o:IsA("Terrain") then return end
        if o:IsA("BasePart") then
            local m = o:FindFirstAncestorOfClass("Model")
            if m and (m:FindFirstChildOfClass("Humanoid")
                or string.find(string.lower(m.Name), "ball", 1, true)) then return end
            if string.find(string.lower(o.Name), "ball", 1, true) then return end
            save(o, "Material"); save(o, "Reflectance"); save(o, "CastShadow")
            o.Material = Enum.Material.SmoothPlastic
            o.Reflectance = 0
            o.CastShadow = false
            if o:IsA("MeshPart") then
                save(o, "TextureID")
                o.TextureID = ""
            end
        elseif o:IsA("Decal") or o:IsA("Texture") then
            save(o, "Transparency")
            o.Transparency = 1
        elseif o:IsA("SurfaceAppearance") then
            save(o, "Parent")
            o.Parent = nil
        elseif o:IsA("ParticleEmitter") or o:IsA("Trail") or o:IsA("Beam") or o:IsA("Smoke")
            or o:IsA("Fire") or o:IsA("Sparkles") or o:IsA("Light") then
            save(o, "Enabled")
            o.Enabled = false
        end
    end

    local function sweep()
        lite.token = lite.token + 1
        local tk = lite.token
        task.spawn(function()
            local n = 0
            for _, o in ipairs(Workspace:GetDescendants()) do
                if not (lite.on and lite.token == tk) then return end
                pcall(wipe, o)
                n = n + 1
                if n % 300 == 0 then task.wait() end
            end
        end)
    end

    local function liteOn()
        lite.undo = {}
        lite.rec = {}
        -- iluminacao e ceu
        setp(Lighting, "GlobalShadows", false)
        setp(Lighting, "EnvironmentDiffuseScale", 0)
        setp(Lighting, "EnvironmentSpecularScale", 0)
        for _, o in ipairs(Lighting:GetChildren()) do liteInst(o) end
        if not Lighting:FindFirstChildOfClass("Sky") then
            local ok, sk = pcall(function()
                local x = Instance.new("Sky")
                for _, f in ipairs(FACES) do x[f] = "" end
                x.StarCount = 0
                x.CelestialBodiesShown = false
                x.Parent = Lighting
                return x
            end)
            if ok then lite.madeSky = sk end
        end
        -- terreno: sem decoracao nem agua
        local terrain = Workspace:FindFirstChildOfClass("Terrain")
        if terrain then
            setp(terrain, "Decoration", false)
            setp(terrain, "WaterWaveSize", 0)
            setp(terrain, "WaterWaveSpeed", 0)
            setp(terrain, "WaterReflectance", 0)
            for _, o in ipairs(terrain:GetChildren()) do liteInst(o) end
        end
        -- qualidade grafica no minimo (+ motor de luz mais leve, se o executor deixar)
        pcall(function()
            local r = settings().Rendering
            local old = r.QualityLevel
            r.QualityLevel = Enum.QualityLevel.Level01
            lite.undo[#lite.undo + 1] = function()
                pcall(function() r.QualityLevel = old end)
            end
        end)
        pcall(function()
            local r = settings().Rendering
            local old = r.MeshPartDetailLevel
            r.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level04
            lite.undo[#lite.undo + 1] = function()
                pcall(function() r.MeshPartDetailLevel = old end)
            end
        end)
        pcall(function()
            if sethiddenproperty and gethiddenproperty then
                local old = gethiddenproperty(Lighting, "Technology")
                sethiddenproperty(Lighting, "Technology", Enum.Technology.Compatibility)
                lite.undo[#lite.undo + 1] = function()
                    pcall(function() sethiddenproperty(Lighting, "Technology", old) end)
                end
            end
        end)
        lite.conn = Lighting.DescendantAdded:Connect(function(o)
            task.defer(function()
                if lite.on then pcall(liteInst, o) end
            end)
        end)
        -- mapa: tudo que aparecer novo tambem e limpo
        sweep()
        lite.conn2 = Workspace.DescendantAdded:Connect(function(o)
            if lite.on then pcall(wipe, o) end
        end)
    end

    local function liteOff()
        lite.token = lite.token + 1
        if lite.conn then lite.conn:Disconnect() lite.conn = nil end
        if lite.conn2 then lite.conn2:Disconnect() lite.conn2 = nil end
        for i = #lite.undo, 1, -1 do pcall(lite.undo[i]) end
        lite.undo = {}
        for o, r in pairs(lite.rec) do
            pcall(function()
                for k, v in pairs(r) do o[k] = v end
            end)
        end
        lite.rec = {}
        if lite.madeSky then
            pcall(function() lite.madeSky:Destroy() end)
            lite.madeSky = nil
        end
    end

    local miscList = makeList(pages.misc, 0)
    makeToggle(miscList, 0, "Modo leve", false, function(on)
        if on == lite.on then return end
        lite.on = on
        if on then liteOn() else liteOff() end
    end)

    UIX.miscCleanup = function()
        if lite.on then
            lite.on = false
            liteOff()
        end
    end
end

------------------------------------------------------------------------
end

end)()
M["tools"] = (function()
-- Fusion Hub · modulo tools (aba Configuracoes: leitores de diagnostico)
return function(F)
local C, FONT_M, GENV, LP, UIX, border, corner, makeList, new, onClick, pages, rowBase = F.C, F.FONT_M, F.GENV, F.LP, F.UIX, F.border, F.corner, F.makeList, F.new, F.onClick, F.pages, F.rowBase
do
    local list = makeList(pages.config, 0)
    local msg = new("TextLabel", {
        Size = UDim2.new(1, 0, 0, 34), LayoutOrder = 100, BackgroundTransparency = 1, Font = FONT_M,
        Text = "", TextSize = 11, TextWrapped = true, TextColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
    }, list)
    local function say(t, good) msg.Text = t msg.TextColor3 = good and C.green or C.muted end

    local function actionRow(order, label, desc, btnText, fn)
        local row = rowBase(list, order, 56, label, desc, nil, 150)
        local b = new("TextButton", {
            Size = UDim2.new(0, 112, 0, 30), Position = UDim2.new(1, -126, 0.5, -15),
            BackgroundColor3 = C.purple, BorderSizePixel = 0, AutoButtonColor = false,
            Font = FONT_M, Text = btnText, TextSize = 12, TextColor3 = Color3.fromRGB(255, 255, 255),
        }, row)
        corner(b, UDim.new(0, 9))
        local busy = false
        onClick(b, function()
            if busy then return end
            busy = true
            task.spawn(function()
                pcall(fn, b)
                b.Text = btnText
                busy = false
            end)
        end)
    end

    -- le a GUI visivel (botoes, textos curtos, imagens) e copia
    local function shown(d, root)
        local cur = d
        while cur and cur ~= root.Parent do
            if cur:IsA("GuiObject") and not cur.Visible then return false end
            if cur:IsA("ScreenGui") and not cur.Enabled then return false end
            cur = cur.Parent
        end
        return true
    end
    local function readGui()
        local pg = LP:FindFirstChildOfClass("PlayerGui") or LP:FindFirstChild("PlayerGui")
        local out = { "FUSION GUI | jogador=" .. LP.Name }
        for _, sg in ipairs(pg:GetChildren()) do
            if sg:IsA("ScreenGui") and sg.Enabled and sg ~= UIX.screen and sg.Name ~= "FusionLoader" then
                out[#out + 1] = "## " .. sg.Name
                for _, d in ipairs(sg:GetDescendants()) do
                    local isBtn = d:IsA("GuiButton")
                    local isTxt = d:IsA("TextLabel") and d.Text ~= "" and #d.Text <= 40
                    local isImg = d:IsA("ImageLabel") and d.Image ~= ""
                    if (isBtn or isTxt or isImg) and shown(d, sg) and d.AbsoluteSize.X > 4 then
                        local path = string.gsub(d:GetFullName(), "^Players%.[^.]+%.PlayerGui%.", "")
                        local t = ""
                        if isTxt or d:IsA("TextButton") then t = d.Text end
                        if isImg then t = string.sub(d.Image, 1, 40) end
                        out[#out + 1] = string.format("%s %s '%s' %dx%d@%d,%d", d.ClassName, path, t,
                            d.AbsoluteSize.X, d.AbsoluteSize.Y, d.AbsolutePosition.X, d.AbsolutePosition.Y)
                    end
                end
            end
        end
        local txt = table.concat(out, "\n")
        pcall(function() if writefile then writefile("fusion_gui.txt", txt) end end)
        local copied = false
        pcall(function() if setclipboard then setclipboard(string.sub(txt, 1, 19000)) copied = true end end)
        return #out, #txt, copied
    end

    actionRow(0, "Ler tela", "Copia botoes e textos visiveis (abra a tela antes)", "Ler em 5s", function(b)
        for i = 5, 1, -1 do
            b.Text = "Lendo em " .. i
            task.wait(1)
        end
        local ok, n, len, copied = pcall(readGui)
        if ok then
            say(string.format("tela lida: %d itens, %d chars%s (fusion_gui.txt)", n, len, copied and ", copiado" or ""), true)
        else
            say("erro ao ler a tela: " .. tostring(n), false)
        end
    end)

    actionRow(1, "Probe 2 min", "Grava chamadas ao servidor, toques e telas", "Iniciar", function(b)
        local ref = GENV.FUSION_REF or "main"
        local ok, err = pcall(function()
            loadstring(game:HttpGet("https://raw.githubusercontent.com/mszingg/mshub/" .. ref .. "/probe.lua"))()
        end)
        say(ok and "probe iniciado: siga o contador na tela; ao fim copia o resumo" or ("erro no probe: " .. tostring(err)), ok)
    end)
end
end

end)()
M["spins"] = (function()
-- Fusion Hub · modulo spins (aba Spins: data rollback)
-- O cliente NAO consegue desfazer dados salvos no servidor. O que da pra fazer:
--   1) salvar um instantaneo dos seus valores (leaderstats, atributos, valores do jogador)
--   2) voltar pra um servidor novo (rejoin) - so "desfaz" se o jogo ainda nao tinha salvo
--   3) comparar o instantaneo com os valores atuais pra ver se voltou
return function(F)
local C, FONT_M, LP, UIX, border, corner, makeList, new, onClick, pages, rowBase = F.C, F.FONT_M, F.LP, F.UIX, F.border, F.corner, F.makeList, F.new, F.onClick, F.pages, F.rowBase
do
    local list = makeList(pages.spins, 0)
    local FILE = "fusion_snapshot.txt"
    local msg = new("TextLabel", {
        Size = UDim2.new(1, 0, 0, 90), LayoutOrder = 100, BackgroundTransparency = 1, Font = FONT_M,
        Text = "", TextSize = 11, TextWrapped = true, TextColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
    }, list)
    local function say(t, good) msg.Text = t msg.TextColor3 = good and C.green or C.muted end

    local function actionRow(order, label, desc, btnText, fn)
        local row = rowBase(list, order, 56, label, desc, nil, 150)
        local b = new("TextButton", {
            Size = UDim2.new(0, 112, 0, 30), Position = UDim2.new(1, -126, 0.5, -15),
            BackgroundColor3 = C.purple, BorderSizePixel = 0, AutoButtonColor = false,
            Font = FONT_M, Text = btnText, TextSize = 12, TextColor3 = Color3.fromRGB(255, 255, 255),
        }, row)
        corner(b, UDim.new(0, 9))
        local busy = false
        onClick(b, function()
            if busy then return end
            busy = true
            task.spawn(function()
                pcall(fn, b)
                b.Text = btnText
                busy = false
            end)
        end)
    end

    -- valores atuais do jogador: path -> texto
    local function collect()
        local vals = {}
        for _, c in ipairs(LP:GetChildren()) do
            if c.Name ~= "PlayerGui" and c.Name ~= "PlayerScripts" then   -- evita varrer a GUI inteira
                if c:IsA("ValueBase") then vals[c:GetFullName()] = tostring(c.Value) end
                for _, d in ipairs(c:GetDescendants()) do
                    if d:IsA("ValueBase") then vals[d:GetFullName()] = tostring(d.Value) end
                end
            end
        end
        for k, v in pairs(LP:GetAttributes()) do vals["@" .. tostring(k)] = tostring(v) end
        local ch = LP.Character
        if ch then
            for k, v in pairs(ch:GetAttributes()) do vals["@char." .. tostring(k)] = tostring(v) end
        end
        return vals
    end

    local function readSaved()
        local txt = readfile and isfile and isfile(FILE) and readfile(FILE)
        if not txt then return nil end
        local saved = {}
        for line in string.gmatch(txt, "[^\n]+") do
            local k, v = string.match(line, "^(.-)\t(.*)$")
            if k then saved[k] = v end
        end
        return saved
    end

    local function diff()
        local saved = readSaved()
        if not saved then return nil end
        local now = collect()
        local out, n = {}, 0
        for k, v in pairs(saved) do
            if now[k] ~= v then
                n = n + 1
                if n <= 6 then out[#out + 1] = string.format("%s: %s -> %s", string.match(k, "[^%.]+$") or k, v, tostring(now[k])) end
            end
        end
        for k, v in pairs(now) do
            if saved[k] == nil then n = n + 1 end
        end
        return n, out
    end

    -- salvamento automatico: guarda um instantaneo a cada 2 s; quando um valor com "spin" no nome
    -- muda (girou), o instantaneo de ANTES do giro fica guardado ate o rollback
    local ring, pre, spinAt = {}, nil, nil
    local function persist(snap)
        if not writefile then return false end
        local lines = {}
        for k, v in pairs(snap.vals) do lines[#lines + 1] = k .. "\t" .. v end
        table.sort(lines)
        writefile(FILE, table.concat(lines, "\n"))
        return true
    end
    task.spawn(function()
        while UIX.alive do
            local ok = pcall(function()
                local now = os.clock()
                local cur = collect()
                local last = ring[#ring]
                if spinAt and now - spinAt > 120 then pre, spinAt = nil, nil end   -- giro antigo: libera pro proximo
                if last and not spinAt then
                    for k, v in pairs(cur) do
                        if string.find(string.lower(k), "spin", 1, true) and last.vals[k] ~= nil and last.vals[k] ~= v then
                            spinAt = now
                            pre = last                       -- estado de antes do giro
                            break
                        end
                    end
                end
                ring[#ring + 1] = { t = now, vals = cur }
                while #ring > 15 do table.remove(ring, 1) end
            end)
            task.wait(2)
        end
    end)
    -- instantaneo a usar no rollback: o de antes do giro; sem giro detectado, o de uns 10 s atras
    local function chooseSnap()
        if pre then return pre, "antes do giro" end
        local now, pick = os.clock(), ring[1]
        for _, sn in ipairs(ring) do
            if now - sn.t >= 10 then pick = sn end
        end
        return pick, pick and string.format("de %.0fs atras", now - pick.t) or nil
    end

    actionRow(0, "Salvar estado", "Opcional: fixa seus valores agora (o salvamento ja e automatico)", "Salvar", function()
        if not writefile then say("este executor nao tem writefile", false) return end
        local snap = { t = os.clock(), vals = collect() }
        pre, spinAt = snap, os.clock()
        persist(snap)
        local n = 0
        for _ in pairs(snap.vals) do n = n + 1 end
        say("estado fixado: " .. n .. " valores. Gire e use Rollback para voltar a ele.", true)
    end)

    actionRow(1, "Comparar", "Mostra o que mudou desde o estado salvo", "Comparar", function()
        local n, out = diff()
        if not n then say("nenhum estado salvo ainda", false) return end
        if n == 0 then
            say("tudo igual ao estado salvo (voltou ao estado antes do spin)", true)
        else
            say(n .. " valores diferentes:\n" .. table.concat(out, "\n"), false)
        end
    end)

    actionRow(2, "Rollback", "Reentra no jogo na hora (devolve os spins so se o servidor ainda nao salvou)", "Rollback", function(b)
        local snap, what = chooseSnap()
        if snap and writefile then
            persist(snap)
            say("estado salvo (" .. tostring(what) .. "). Reentrando...", true)
        end
        b.Text = "Saindo..."
        local ok, err = pcall(function()
            game:GetService("TeleportService"):Teleport(game.PlaceId, LP)
        end)
        if not ok then say("nao foi possivel reentrar: " .. tostring(err), false) end
    end)

    say("Automatico: o script guarda seus valores sozinho. Gire e clique Rollback (usa o estado de antes do giro). Depois de reentrar, rode o script e clique Comparar. O servidor decide se os spins voltam.", false)
end
end

end)()
M["tabs"] = (function()
-- Fusion Hub · modulo tabs
return function(F)
local C, FONT_B, ICON_SIZE, MAX_SIZE, NORMAL_SIZE, UIX, UserInputService, bind, corner, fitScale, float, guardButton, hdrIcons, header, lucideSlots, main, new, onClick, pages, rail, screen, searchRows, sqBtn, xBtn = F.C, F.FONT_B, F.ICON_SIZE, F.MAX_SIZE, F.NORMAL_SIZE, F.UIX, F.UserInputService, F.bind, F.corner, F.fitScale, F.float, F.guardButton, F.hdrIcons, F.header, F.lucideSlots, F.main, F.new, F.onClick, F.pages, F.rail, F.screen, F.searchRows, F.sqBtn, F.xBtn
-- ABAS
------------------------------------------------------------------------
local TABS = {
    { key = "main",    icon = "house",       glyph = "P" },
    { key = "combate", icon = "swords",      glyph = "C" },
    { key = "esp",     icon = "eye",         glyph = "E" },
    { key = "spins",   icon = "rotate-cw",   glyph = "S" },
    { key = "misc",    icon = "layout-grid", glyph = "M" },
    { key = "config",  icon = "settings",    glyph = "B" },
}

local tabButtons = {}
local function selectTab(key)
    for _, p in pairs(pages) do
        p.Visible = false
    end
    if pages[key] then pages[key].Visible = true end
    for _, tb in ipairs(tabButtons) do
        local on = (tb.key == key)
        tb.btn.BackgroundColor3 = on and Color3.fromRGB(38, 26, 64) or C.rail
        if tb.stroke then tb.stroke.Transparency = on and 0.1 or 1 end
        local col = on and C.text or C.muted
        tb.slot.img.ImageColor3 = col
        tb.slot.txt.TextColor3 = col
        tb.bar.Visible = on
    end
end

local iconSlots = {}
local function makeIcon(parent, name, glyph, color)
    local img = new("ImageLabel", {
        Size = UDim2.new(0, 22, 0, 22),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        ImageTransparency = 1,
        ImageColor3 = color,
    }, parent)
    local txt = new("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Font = FONT_B,
        Text = glyph,
        TextSize = 15,
        TextColor3 = color,
    }, parent)
    local slot = { img = img, txt = txt, name = name }
    iconSlots[#iconSlots + 1] = slot
    return slot
end

for i, t in ipairs(TABS) do
    local btn = new("TextButton", {
        Size = UDim2.new(0, 42, 0, 42),
        Position = UDim2.new(0, 7, 0, 10 + (i - 1) * 50),
        BackgroundColor3 = C.rail,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
    }, rail)
    corner(btn, UDim.new(0, 12))
    local tabStroke = new("UIStroke", {
        Color = C.purple, Thickness = 1.5, Transparency = 1,
    }, btn)

    local bar = new("Frame", {
        Size = UDim2.new(0, 2, 0, 16),
        Position = UDim2.new(0, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundColor3 = C.purple2,
        BorderSizePixel = 0,
        Visible = false,
    }, btn)

    local slot = makeIcon(btn, t.icon, t.glyph, C.muted)
    tabButtons[#tabButtons + 1] = { btn = btn, slot = slot, bar = bar, key = t.key, stroke = tabStroke }

    onClick(btn, function() selectTab(t.key) end)
end
selectTab("main")

-- busca: filtra as linhas e pula pra aba que tiver resultado
local function pageOf(obj)
    local p = obj.Parent
    while p do
        for k, v in pairs(pages) do
            if v == p then return k end
        end
        p = p.Parent
    end
    return nil
end

local function applySearch()
    local q = string.lower(UIX.search.Text or "")
    local firstKey, currentHit = nil, false
    for _, r in ipairs(searchRows) do
        if r.row and r.row.Parent then
            local hit = (q == "") or (string.find(r.label, q, 1, true) ~= nil)
            r.row.Visible = hit
            if hit and q ~= "" then
                local k = pageOf(r.row)
                if k then
                    if not firstKey then firstKey = k end
                    if pages[k].Visible then currentHit = true end
                end
            end
        end
    end
    if q ~= "" and firstKey and not currentHit then
        selectTab(firstKey)
    end
end
bind(UIX.search:GetPropertyChangedSignal("Text"), applySearch)

-- relogio do cabecalho
task.spawn(function()
    while UIX.alive do
        local ok, t = pcall(function() return os.date("%H:%M") end)
        if ok and UIX.clock and UIX.clock.Parent then UIX.clock.Text = t end
        task.wait(15)
    end
end)

-- tenta carregar os ícones Lucide (mesmo estilo da referência)
task.spawn(function()
    local ok, Lucide = pcall(function()
        return loadstring(game:HttpGet("https://github.com/latte-soft/lucide-roblox/releases/download/0.1.3/lucide-roblox.luau"))()
    end)
    if ok and Lucide then
        for _, slot in ipairs(iconSlots) do
            local ok2, asset = pcall(Lucide.GetAsset, slot.name, 22)
            if ok2 and asset then
                slot.img.Image = asset.Url
                slot.img.ImageRectOffset = asset.ImageRectOffset
                slot.img.ImageRectSize = asset.ImageRectSize
                slot.img.ImageTransparency = 0
                slot.txt.Visible = false
            end
        end
        for _, h in ipairs(hdrIcons) do
            local ok2, asset = pcall(Lucide.GetAsset, h.name, ICON_SIZE * 2)
            if ok2 and asset then
                h.img.Image = asset.Url
                h.img.ImageRectOffset = asset.ImageRectOffset
                h.img.ImageRectSize = asset.ImageRectSize
                h.img.ImageTransparency = 0
                h.fb.Visible = false
                h.loaded = true
            end
        end
        for _, s in ipairs(lucideSlots) do
            local ok2, asset = pcall(Lucide.GetAsset, s.name, s.size)
            if ok2 and asset then
                s.img.Image = asset.Url
                s.img.ImageRectOffset = asset.ImageRectOffset
                s.img.ImageRectSize = asset.ImageRectSize
                s.img.ImageTransparency = 0
                s.fb.Visible = false
            end
        end
    end
    -- sem asset? mostra o glifo como último recurso
    for _, h in ipairs(hdrIcons) do
        if not h.loaded then
            h.img.Visible = false
            h.fb.Visible = true
        end
    end
end)

------------------------------------------------------------------------
-- DRAG
------------------------------------------------------------------------
local function overButton(pos)
    for _, b in ipairs({ xBtn, sqBtn }) do
        local ap, as = b.AbsolutePosition, b.AbsoluteSize
        if pos.X >= ap.X and pos.X <= ap.X + as.X
        and pos.Y >= ap.Y and pos.Y <= ap.Y + as.Y then
            return true
        end
    end
    return false
end

-- mantem a janela/botao dentro da tela (evita "sumir" arrastada pra fora)
local function clampPos(frame, pos, margin)
    local sz = screen.AbsoluteSize
    local fs = frame.AbsoluteSize
    if sz.X <= 0 or sz.Y <= 0 then return pos end
    local ap = frame.AnchorPoint
    local x = sz.X * pos.X.Scale + pos.X.Offset - ap.X * fs.X
    local y = sz.Y * pos.Y.Scale + pos.Y.Offset - ap.Y * fs.Y
    local cx = math.clamp(x, math.min(0, margin - fs.X), math.max(0, sz.X - margin))
    local cy = math.clamp(y, 0, math.max(0, sz.Y - margin))
    return UDim2.new(pos.X.Scale, pos.X.Offset + (cx - x), pos.Y.Scale, pos.Y.Offset + (cy - y))
end

local dragging, dragInput, startInput, startPos = false, nil, nil, nil
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        if UIX.pressed or overButton(input.Position) then return end
        dragging = true
        dragInput = input
        startInput = input.Position
        startPos = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End and dragInput == input then
                dragging = false
            end
        end)
    end
end)
bind(UserInputService.InputEnded, function(input)
    if input == dragInput then dragging = false end
end)
bind(UserInputService.InputChanged, function(input)
    if not dragging or not dragInput then return end
    if dragInput.UserInputType == Enum.UserInputType.Touch then
        if input ~= dragInput then return end          -- so o dedo que comecou o arraste
    else
        if input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
        if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
            dragging = false
            return
        end
    end
    local d = input.Position - startInput
    main.Position = clampPos(main, UDim2.new(
        startPos.X.Scale, startPos.X.Offset + d.X,
        startPos.Y.Scale, startPos.Y.Offset + d.Y
    ), 90)
end)

------------------------------------------------------------------------
-- AÇÕES
------------------------------------------------------------------------
local maxed = false
local function toggleMax()
    maxed = not maxed
    main.Size = maxed and MAX_SIZE or NORMAL_SIZE
    fitScale()
end
onClick(sqBtn, toggleMax)

guardButton(xBtn)
guardButton(sqBtn)

-- ✕ fecha a janela e deixa o botão flutuante
local function closeToFloat()
    UIX.pressed = false
    main.Visible = false
    float.Visible = true
end
onClick(xBtn, closeToFloat)

------------------------------------------------------------------------
-- BOTÃO FLUTUANTE: arrastar e reabrir
------------------------------------------------------------------------
local floatDrag, floatMoved, floatInput = false, false, nil
local floatStartPos, floatStartInput = nil, nil

float.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        floatDrag = true
        floatMoved = false
        floatInput = input
        floatStartInput = input.Position
        floatStartPos = float.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End and floatInput == input then
                floatDrag = false
            end
        end)
    end
end)
bind(UserInputService.InputEnded, function(input)
    if input == floatInput then floatDrag = false end
end)

bind(UserInputService.InputChanged, function(input)
    if not floatDrag or not floatInput then return end
    if floatInput.UserInputType == Enum.UserInputType.Touch then
        if input ~= floatInput then return end
    else
        if input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
        if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
            floatDrag = false
            return
        end
    end
    local d = input.Position - floatStartInput
    if d.Magnitude > 6 then floatMoved = true end
    float.Position = clampPos(float, UDim2.new(
        floatStartPos.X.Scale, floatStartPos.X.Offset + d.X,
        floatStartPos.Y.Scale, floatStartPos.Y.Offset + d.Y
    ), 30)
end)

local function reopen()
    if floatMoved then return end
    UIX.pressed = false
    main.Visible = not main.Visible
    if main.Visible then
        pcall(function() main.Position = clampPos(main, main.Position, 90) end)
    end
end
onClick(float, reopen)

------------------------------------------------------------------------
end

end)()
M["unload"] = (function()
-- Fusion Hub · modulo unload
return function(F)
local GENV, LOGO_B64, UIX, b64decode, clearAvatar, conns, float, logoSlots, main, screen = F.GENV, F.LOGO_B64, F.UIX, F.b64decode, F.clearAvatar, F.conns, F.float, F.logoSlots, F.main, F.screen
-- UNLOAD
------------------------------------------------------------------------
local function Unload()
    UIX.alive = false
    if UIX.hitboxCleanup then pcall(UIX.hitboxCleanup) end
    if UIX.espCleanup then pcall(UIX.espCleanup) end
    if UIX.farmCleanup then pcall(UIX.farmCleanup) end
    if UIX.miscCleanup then pcall(UIX.miscCleanup) end
    for _, c in ipairs(conns) do
        pcall(function() c:Disconnect() end)
    end
    for i = #conns, 1, -1 do conns[i] = nil end
    if UIX.camConn then
        pcall(function() UIX.camConn:Disconnect() end)
        UIX.camConn = nil
    end
    clearAvatar()
    pcall(function() screen:Destroy() end)
    GENV.FusionHub = nil
end

GENV.FusionHub = { Unload = Unload, Show = function()
    main.Visible = true
    float.Visible = true
end }

-- carrega o logo: escreve o PNG, vira asset; sem suporte, fica a letra "F"
task.spawn(function()
    local ok = pcall(function()
        assert(writefile and getcustomasset, "sem writefile/getcustomasset")
        local name = "fusion_logo.png"
        writefile(name, b64decode(LOGO_B64))
        local asset = getcustomasset(name)
        assert(asset and asset ~= "", "asset vazio")
        for _, s in ipairs(logoSlots) do
            s.img.Image = asset
            s.img.ImageTransparency = 0
            s.fb.Visible = false
        end
    end)
    if not ok then
        print("[FUSION] logo em imagem indisponivel neste executor, usando letra F")
    end
end)

print("[FUSION HUB] interface carregada")
end

end)()
local ORDER = {"core", "interface", "components", "hitbox", "esp", "farm", "misc", "tools", "spins", "tabs", "unload"}
for i, n in ipairs(ORDER) do Splash.step(i, #ORDER, n) M[n](F) if n == "interface" then pcall(Splash.logo, F) pcall(function() F.float.Visible = false end) end end
Splash.done()
pcall(function() F.float.Visible = true end)
