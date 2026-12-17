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
