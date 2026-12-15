-- Fusion Hub · tela de carregamento (opcional: se falhar, o loader segue sem ela)
local Splash = {}
do
    local TweenService = game:GetService("TweenService")
    local PAL = {
        bg = Color3.fromRGB(16, 11, 26), item = Color3.fromRGB(27, 19, 44), stroke = Color3.fromRGB(46, 33, 72),
        text = Color3.fromRGB(246, 246, 250), muted = Color3.fromRGB(150, 142, 168),
        purple = Color3.fromRGB(124, 58, 237), purple2 = Color3.fromRGB(168, 85, 247),
        red = Color3.fromRGB(248, 113, 113),
    }
    local gui, card, scale, bar, barGrad, status, pct, sub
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
    local function round(o, r) mk("UICorner", { CornerRadius = UDim.new(0, r) }, o) end

    function Splash.show()
        pcall(function()
            gui = mk("ScreenGui", { Name = "FusionLoader", IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = 2000000 }, nil)
            gui.Parent = guiParent()

            mk("Frame", { Name = "Dim", Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(6, 4, 12),
                BackgroundTransparency = 0.35, BorderSizePixel = 0 }, gui)

            local ok, c = pcall(function() return Instance.new("CanvasGroup") end)
            card = ok and c or Instance.new("Frame")
            card.Name = "Card"
            card.Size = UDim2.new(0, 320, 0, 188)
            card.Position = UDim2.new(0.5, 0, 0.5, 0)
            card.AnchorPoint = Vector2.new(0.5, 0.5)
            card.BackgroundColor3 = PAL.bg
            card.BorderSizePixel = 0
            card.Parent = gui
            round(card, 16)
            mk("UIStroke", { Color = PAL.stroke, Thickness = 1.5 }, card)
            mk("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(24, 16, 40), PAL.bg) }, card)
            scale = mk("UIScale", { Scale = 0.9 }, card)

            local logo = mk("TextLabel", { Size = UDim2.new(0, 54, 0, 54), Position = UDim2.new(0.5, 0, 0, 20),
                AnchorPoint = Vector2.new(0.5, 0), BackgroundColor3 = PAL.purple, BorderSizePixel = 0,
                Font = Enum.Font.GothamBlack, Text = "F", TextSize = 32, TextColor3 = Color3.fromRGB(255, 255, 255) }, card)
            round(logo, 14)
            mk("UIGradient", { Rotation = 45, Color = ColorSequence.new(PAL.purple2, PAL.purple) }, logo)
            mk("UIStroke", { Color = PAL.purple2, Thickness = 1, Transparency = 0.4 }, logo)

            mk("TextLabel", { Size = UDim2.new(1, 0, 0, 22), Position = UDim2.new(0, 0, 0, 84), BackgroundTransparency = 1,
                Font = Enum.Font.GothamBold, Text = "Fusion Hub", TextSize = 18, TextColor3 = PAL.text }, card)
            sub = mk("TextLabel", { Size = UDim2.new(1, 0, 0, 14), Position = UDim2.new(0, 0, 0, 106), BackgroundTransparency = 1,
                Font = Enum.Font.GothamMedium, Text = "Volleyball Legends", TextSize = 11, TextColor3 = PAL.purple2 }, card)

            status = mk("TextLabel", { Size = UDim2.new(1, -24, 0, 14), Position = UDim2.new(0, 12, 0, 130), BackgroundTransparency = 1,
                Font = Enum.Font.Gotham, Text = "Iniciando...", TextSize = 11, TextColor3 = PAL.muted }, card)

            local track = mk("Frame", { Size = UDim2.new(1, -48, 0, 8), Position = UDim2.new(0, 24, 0, 152),
                BackgroundColor3 = PAL.item, BorderSizePixel = 0 }, card)
            round(track, 8)
            mk("UIStroke", { Color = PAL.stroke, Thickness = 1 }, track)
            bar = mk("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = PAL.purple2, BorderSizePixel = 0 }, track)
            round(bar, 8)
            barGrad = mk("UIGradient", { Color = ColorSequence.new(PAL.purple, Color3.fromRGB(216, 180, 254)) }, bar)

            pct = mk("TextLabel", { Size = UDim2.new(0, 40, 0, 12), Position = UDim2.new(1, -24, 0, 166), AnchorPoint = Vector2.new(1, 0),
                BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, Text = "0%", TextSize = 10,
                TextColor3 = PAL.muted, TextXAlignment = Enum.TextXAlignment.Right }, card)

            TweenService:Create(scale, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1 }):Play()
        end)
    end

    function Splash.step(i, n, name)
        pcall(function()
            if not gui then return end
            local a = i / n
            status.Text = "Carregando " .. name .. "..."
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
                pcall(function() TweenService:Create(scale, info, { Scale = 0.92 }):Play() end)
                pcall(function() TweenService:Create(g.Dim, info, { BackgroundTransparency = 1 }):Play() end)
                task.wait(0.35)
                g:Destroy()
            end)
        end)
    end

    function Splash.done()
        pcall(function()
            if not gui then return end
            status.Text = "Pronto!"
            status.TextColor3 = Color3.fromRGB(74, 222, 128)
            pct.Text = "100%"
            bar.Size = UDim2.new(1, 0, 1, 0)
        end)
        close(0.5)
    end

    function Splash.fail(name)
        pcall(function()
            if not gui then return end
            status.Text = "Falha no modulo " .. tostring(name)
            status.TextColor3 = PAL.red
            barGrad.Color = ColorSequence.new(PAL.red, PAL.red)
        end)
        close(4)
    end
end
return Splash
