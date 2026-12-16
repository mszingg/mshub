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
