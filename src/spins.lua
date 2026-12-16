-- Fusion Hub · modulo spins (aba Spins: data rollback)
-- O cliente NAO consegue desfazer dados salvos no servidor. O que da pra fazer:
--   1) salvar um instantaneo dos seus valores (leaderstats, atributos, valores do jogador)
--   2) voltar pra um servidor novo (rejoin) - so "desfaz" se o jogo ainda nao tinha salvo
--   3) comparar o instantaneo com os valores atuais pra ver se voltou
return function(F)
local C, FONT_M, LP, border, corner, makeList, new, onClick, pages, rowBase = F.C, F.FONT_M, F.LP, F.border, F.corner, F.makeList, F.new, F.onClick, F.pages, F.rowBase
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
        for _, d in ipairs(LP:GetDescendants()) do
            if d:IsA("ValueBase") and not d:IsDescendantOf(LP:FindFirstChildOfClass("PlayerGui") or LP) then
                vals[d:GetFullName()] = tostring(d.Value)
            elseif d:IsA("ValueBase") then
                local pg = LP:FindFirstChildOfClass("PlayerGui")
                if not (pg and d:IsDescendantOf(pg)) then vals[d:GetFullName()] = tostring(d.Value) end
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

    actionRow(0, "Salvar estado", "Guarda seus valores agora (faca antes de girar)", "Salvar", function()
        if not writefile then say("este executor nao tem writefile", false) return end
        local vals = collect()
        local lines, n = {}, 0
        for k, v in pairs(vals) do
            lines[#lines + 1] = k .. "\t" .. v
            n = n + 1
        end
        table.sort(lines)
        writefile(FILE, table.concat(lines, "\n"))
        say("estado salvo: " .. n .. " valores (" .. FILE .. "). Agora gire; se quiser desfazer, use Rollback.", true)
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
        b.Text = "Saindo..."
        local ok, err = pcall(function()
            game:GetService("TeleportService"):Teleport(game.PlaceId, LP)
        end)
        if not ok then say("nao foi possivel reentrar: " .. tostring(err), false) end
    end)

    say("Fluxo: Salvar estado -> girar -> Rollback (reentra) -> rodar o script de novo -> Comparar. O servidor decide se os spins voltam.", false)
end
end
