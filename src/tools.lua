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
