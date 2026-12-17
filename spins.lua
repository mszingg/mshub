-- Fusion Hub · modulo spins (aba Spins: auto spin + rollback)
return function(F)
local C, FONT_M, LP, UIX, border, corner, new, onClick, pages, rowBase = F.C, F.FONT_M, F.LP, F.UIX, F.border, F.corner, F.new, F.onClick, F.pages, F.rowBase
local makeList, makeSlider, makeToggle = F.makeList, F.makeSlider, F.makeToggle
--[[
    AUTO SPIN + ROLLBACK
    1) acha o remote de giro no Knit/ReplicatedStorage (caminho limpo) ou
       clica no botao do menu de spins do jogo (caminho GUI)
    2) gira em loop ate o nome do campo aparecer no resultado
    3) contador de spins chega em 0 → rollback: remote de rollback se o jogo
       tiver, senao rejoin (toggle), e o loop continua
    Sem remote e sem botao visivel: pede pra abrir o menu na mão.
]]
do
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local TeleportService    = game:GetService("TeleportService")

    local st = { on = false, text = "desligado", ok = false, tries = 0, fails = 0, spins = nil, rollbacks = 0, clicked = {} }
    local cfg = { interval = 1.2, teto = 300, autoRoll = true, rejoin = false }
    local targetBox = nil
    local spinRF, rollRF, discAt = nil, nil, -1e9
    local hist, rolling = {}, false   -- anel de 60s do contador / trava do botao manual

    ------------------------------------------------------------------
    -- GUI do jogo (PlayerGui + CoreGui, fora da nossa tela Fusion)
    ------------------------------------------------------------------
    local function isOurs(o)
        local n = o
        while n and n ~= game do
            if n == F.screen or string.sub(n.Name, 1, 6) == "Fusion" then return true end
            n = n.Parent
        end
        return false
    end

    local function vis(o)
        local n = o
        while n and n:IsA("GuiObject") do
            if not n.Visible then return false end
            n = n.Parent
        end
        return true
    end

    local function roots()
        local r = {}
        local pg = LP:FindFirstChild("PlayerGui")
        if pg then r[#r + 1] = pg end
        local ok, cg = pcall(function() return game:GetService("CoreGui") end)
        if ok and cg then r[#r + 1] = cg end
        return r
    end

    local function guiTexts()
        local out = {}
        for _, root in ipairs(roots()) do
            for _, d in ipairs(root:GetDescendants()) do
                if (d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox"))
                    and not isOurs(d) then
                    out[#out + 1] = d
                end
            end
        end
        return out
    end

    -- "Spins: 5" / "5 spins" / "spin restante: 5"
    local function readCount()
        local best = nil
        for _, d in ipairs(guiTexts()) do
            if vis(d) then
                local t = string.lower(d.Text or "")
                local n = tonumber(
                    string.match(t, "spins?%s*[:%-%.]?%s*(%d+)")
                    or string.match(t, "(%d+)%s*spins?"))
                if n and (best == nil or n < best) then best = n end
            end
        end
        return best
    end

    -- anel: guarda o contador a cada mudanca, janela de 60s (fica sempre
    -- com a amostra mais velha, mesmo parada — estado parado = estado de 60s)
    local function pushHist(n, t)
        t = t or os.clock()
        local last = hist[#hist]
        if last and last.n == n and t - last.t < 2 then return end
        hist[#hist + 1] = { t = t, n = n }
        while #hist > 1 and t - hist[1].t > 60 do table.remove(hist, 1) end
        while #hist > 64 do table.remove(hist, 1) end
    end

    local function target()
        if not targetBox then return "" end
        local t = string.lower(targetBox.Text or "")
        t = string.gsub(t, "^%s+", "")
        t = string.gsub(t, "%s+$", "")
        return t
    end

    local function hitIn(s)
        local tgt = target()
        if #tgt < 2 or type(s) ~= "string" then return false end
        return string.find(string.lower(s), tgt, 1, true) ~= nil
    end

    local function snap()
        local s = {}
        for _, d in ipairs(guiTexts()) do
            local t = d.Text
            if t and t ~= "" then s[d] = t end
        end
        return s
    end

    local function changedHit(pre)
        for _, d in ipairs(guiTexts()) do
            local t = d.Text
            if t and t ~= "" and pre[d] ~= t and hitIn(t) then return true end
        end
        return false
    end

    local function anyChanged(pre)
        for _, d in ipairs(guiTexts()) do
            local t = d.Text
            if t and t ~= "" and pre[d] ~= t then return true end
        end
        return false
    end

    local function spinButtons()
        local out = {}
        for _, d in ipairs(guiTexts()) do
            if d:IsA("TextButton") and vis(d) then
                if string.find(string.lower(d.Text or ""), "spin", 1, true) then
                    out[#out + 1] = d
                end
            end
        end
        return out
    end

    local function click(btn)
        if not btn then return false end
        if fireclick then
            if pcall(fireclick, btn) then return true end
        end
        return pcall(function()
            local VIM = game:GetService("VirtualInputManager")
            local p = btn.AbsolutePosition + btn.AbsoluteSize / 2
            VIM:SendMouseButtonEvent(p.X, p.Y, 0, true, game, 1)
            task.wait(0.05)
            VIM:SendMouseButtonEvent(p.X, p.Y, 0, false, game, 1)
        end)
    end

    ------------------------------------------------------------------
    -- remotes: Knit Services.<svc>.RF.<nome> + soltos na ReplicatedStorage
    ------------------------------------------------------------------
    -- so nomes inequivocos de devolucao: "return"/"reset" casariam com
    -- ReturnToLobby / ResetCharacter e teleportariam o cara no meio do giro
    local ROLL_PAT = { "rollback", "roll back", "refund", "restore", "giveback", "give back", "revert" }
    local SPIN_SKIP = { "get", "read", "check", "info", "count", "amount", "update", "open", "menu" }

    local function hasPat(n, pats)
        for _, p in ipairs(pats) do
            if string.find(n, p, 1, true) then return true end
        end
        return false
    end

    local function knitRoot()
        local idx = ReplicatedStorage:FindFirstChild("Packages")
        idx = idx and idx:FindFirstChild("_Index")
        if not idx then return nil end
        for _, c in ipairs(idx:GetChildren()) do
            if string.find(string.lower(c.Name), "knit", 1, true) then
                local k = c:FindFirstChild("knit")
                if k then return k end
            end
        end
        return nil
    end

    local function discover(force)
        local now = os.clock()
        if not force and now - discAt < 5 then return end
        discAt = now
        spinRF, rollRF = nil, nil

        local k = knitRoot()
        local svcRoot = k and k:FindFirstChild("Services")
        if svcRoot then
            for _, svc in ipairs(svcRoot:GetChildren()) do
                local rf = svc:FindFirstChild("RF")
                if rf then
                    for _, r in ipairs(rf:GetChildren()) do
                        local n = string.lower(r.Name)
                        if not rollRF and hasPat(n, ROLL_PAT) then
                            rollRF = r
                        elseif not spinRF and string.find(n, "spin", 1, true)
                            and not hasPat(n, SPIN_SKIP) then
                            spinRF = r
                        end
                    end
                end
            end
        end

        if not spinRF or not rollRF then
            for _, d in ipairs(ReplicatedStorage:GetDescendants()) do
                if d:IsA("RemoteFunction") then
                    local n = string.lower(d.Name)
                    if not spinRF and string.find(n, "spin", 1, true)
                        and not hasPat(n, SPIN_SKIP) then
                        spinRF = d
                    end
                    if not rollRF and hasPat(n, ROLL_PAT) then
                        rollRF = d
                    end
                end
            end
        end
    end

    local function invoke(rf, ...)
        local args = table.pack(...)
        local ok, ret = pcall(function()
            return rf:InvokeServer(table.unpack(args, 1, args.n))
        end)
        return ok, ret
    end

    local function retStr(ret)
        if type(ret) == "string" then return ret end
        if type(ret) == "table" then
            local parts = {}
            for _, v in pairs(ret) do parts[#parts + 1] = tostring(v) end
            return table.concat(parts, " ")
        end
        return tostring(ret or "")
    end

    ------------------------------------------------------------------
    -- rollback
    ------------------------------------------------------------------
    local function doRollback()
        discover(true)
        if rollRF then
            st.text = "rollback: remote " .. rollRF.Name
            local ok = invoke(rollRF)
            if ok then
                st.rollbacks = st.rollbacks + 1
                task.wait(1.5)
                local n = readCount()
                if n and n > 0 then
                    st.spins = n
                    st.text = "rollback ok · restantes " .. n
                    return true
                end
            else
                st.text = "rollback remoto falhou"
            end
        end
        if cfg.rejoin then
            st.text = "rollback: rejoin"
            local ok = pcall(function()
                TeleportService:Teleport(game.PlaceId, LP)
            end)
            if ok then
                st.on = false
                return true
            end
            st.text = "rollback: rejoin falhou"
            return false
        end
        if not rollRF then st.text = "sem remote de rollback (liga o rejoin)" end
        return false
    end

    ------------------------------------------------------------------
    -- BOTAO MANUAL: devolve o contador ao valor observado ha 60s
    ------------------------------------------------------------------
    local function manualRollback()
        if rolling then return end
        rolling = true
        local ok, err = pcall(function()
            local now = readCount()
            if now == nil then
                st.text = "rollback manual: contador do jogo não achado"
                return
            end
            if #hist == 0 then
                st.text = "rollback manual: sem histórico — deixa o contador visível um pouco"
                return
            end
            local alvo = hist[1].n            -- amostra mais velha da janela
            local delta = alvo - now
            if delta <= 0 then
                st.text = "rollback manual: já está no estado de 60s (" .. now .. ")"
                return
            end
            discover(true)
            if not rollRF then
                if cfg.rejoin then
                    st.text = "rollback manual: sem remote → rejoin"
                    pcall(function() TeleportService:Teleport(game.PlaceId, LP) end)
                    st.on = false
                else
                    st.text = "rollback manual: sem remote de rollback"
                end
                return
            end
            st.text = "rollback manual: devolvendo " .. delta .. " spins"
            local lastC, stalls = nil, 0
            for _ = 1, delta + 3 do
                local c = readCount()
                if c ~= nil and c >= alvo then break end
                if c == lastC then stalls = stalls + 1 else stalls = 0 end
                lastC = c
                if stalls >= 3 then break end       -- remote nao move o contador
                if not invoke(rollRF) then
                    st.text = "rollback manual: remote falhou"
                    return
                end
                task.wait(0.8)
            end
            local c = readCount()
            st.text = (c ~= nil and c >= alvo)
                and ("rollback manual: ok · contador " .. c)
                or "rollback manual: remote não devolveu o bastante"
        end)
        rolling = false
        if not ok then st.text = "rollback manual: erro " .. tostring(err) end
    end

    ------------------------------------------------------------------
    -- um giro
    ------------------------------------------------------------------
    local function win()
        st.ok = true
        st.on = false
        st.text = "ALVO ACHADO: " .. target()
        print("[FUSION SPINS] alvo atingido: " .. target())
    end

    local function rfSpin()
        local pre = snap()
        local c0 = readCount()
        local ok, ret = invoke(spinRF)
        st.tries = st.tries + 1
        if not ok then return "fail" end
        if hitIn(retStr(ret)) then return "hit" end
        local t0 = os.clock()
        while os.clock() - t0 < 4 do
            task.wait(0.15)
            if changedHit(pre) then return "hit" end
            local c = readCount()
            if (c ~= nil and c0 ~= nil and c < c0) or anyChanged(pre) then return "ok" end
        end
        if changedHit(pre) then return "hit" end
        return "ok"
    end

    local function guiSpin(pick)
        local pre = snap()
        local c0 = readCount()
        if not click(pick) then return "fail" end
        st.tries = st.tries + 1
        local t0 = os.clock()
        while os.clock() - t0 < 6 do
            task.wait(0.15)
            if changedHit(pre) then return "hit" end
            local c = readCount()
            if (c ~= nil and c0 ~= nil and c < c0) or anyChanged(pre) then return "ok" end
        end
        if changedHit(pre) then return "hit" end
        return "fail"
    end

    ------------------------------------------------------------------
    -- passo do loop
    ------------------------------------------------------------------
    local function step()
        local tgt = target()
        if #tgt < 2 then
            st.ok = false
            st.text = "escreve o personagem alvo no campo"
            task.wait(1)
            return
        end

        discover(false)

        local c = readCount()
        if c ~= nil then st.spins = c end

        -- ACABOU OS SPINS → rollback
        if c == 0 then
            if cfg.autoRoll then
                if doRollback() then return end
            end
            st.on = false
            st.text = "sem spins · " .. (cfg.autoRoll and "rollback falhou" or "rollback desligado")
            return
        end

        local r
        if spinRF then
            st.text = "girando (remoto) · " .. st.tries
            r = rfSpin()
        else
            local btns = spinButtons()
            if #btns == 0 then
                st.fails = st.fails + 1
                st.text = st.fails >= 20
                    and "menu de spins não achado — abre na mão"
                    or ("procurando o menu de spins… (" .. st.fails .. ")")
                if st.fails >= 20 then st.on = false end
                task.wait(1.5)
                return
            end
            local pick = nil
            for _, b in ipairs(btns) do
                if not st.clicked[b] then pick = b break end
            end
            if not pick then pick = btns[#btns] end
            st.clicked[pick] = true
            if #st.clicked > 64 then st.clicked = { [pick] = true } end
            st.text = "girando · " .. st.tries
            r = guiSpin(pick)
        end

        if r == "hit" then win() return end
        if r == "ok" then
            st.fails = 0
        else
            st.fails = st.fails + 1
            if st.fails >= 2 and spinRF then
                -- remoto morrendo: cai pro clique no botao por 1 minuto
                spinRF = nil
                discAt = os.clock() + 55
            end
            if st.fails >= 5 then
                st.on = false
                st.text = "5 tentativas sem resposta — parou"
                return
            end
        end

        if st.tries >= cfg.teto then
            st.on = false
            st.text = "teto de giros (" .. cfg.teto .. ") atingido"
            return
        end
        task.wait(cfg.interval)
    end

    ------------------------------------------------------------------
    -- UI: aba Spins
    ------------------------------------------------------------------
    local list = makeList(pages.spins, 0)

    makeToggle(list, 0, "Auto spin", false, function(on)
        st.on = on
        st.ok = false
        st.fails = 0
        st.clicked = {}
        if on then
            st.tries = 0
            st.spins = nil
            st.text = "procurando menu de spins"
            discover(true)
        else
            st.text = "desligado"
        end
    end, 56, "Abre o menu e gira até o alvo do campo", nil)

    local function fieldRow(order, label, desc, ph)
        local r = rowBase(list, order, 64, label, desc, nil, 250)
        local box = new("TextBox", {
            Size = UDim2.new(0, 180, 0, 30),
            Position = UDim2.new(1, -196, 0.5, -15),
            BackgroundColor3 = Color3.fromRGB(40, 31, 58),
            BorderSizePixel = 0,
            Font = FONT_M,
            Text = "",
            PlaceholderText = ph,
            PlaceholderColor3 = C.muted,
            TextSize = 12,
            TextColor3 = C.text,
            ClearTextOnFocus = false,
            ClipsDescendants = true,
        }, r)
        corner(box, UDim.new(0, 8))
        border(box, C.stroke)
        return box
    end

    targetBox = fieldRow(1, "Personagem alvo", "nome do secreto (minúsculo tanto faz)", "ex: Tanjiro")

    makeSlider(list, 2, "Intervalo entre giros", 0.5, 4, 1.2, function(v)
        cfg.interval = v
    end, 0.1, "espera entre um giro e outro", nil, "s")

    makeSlider(list, 3, "Teto de giros", 10, 1000, 300, function(v)
        cfg.teto = math.floor(v)
    end, 10, "para antes de estourar a sessao", nil, "giros")

    makeToggle(list, 4, "Rollback automático", true, function(on)
        cfg.autoRoll = on
    end, 56, "Acabou os spins → devolve e continua girando", nil)

    makeToggle(list, 5, "Rejoin no rollback", false, function(on)
        cfg.rejoin = on
    end, 56, "Sem remote de rollback → entra de novo no jogo", nil)

    -- BOTAO MANUAL (ordem 6): volta o contador pro estado de 60s atras
    local rollRow = rowBase(list, 6, 56, "Rollback manual", "restaura o contador ao valor de 60s atrás", nil, 170)
    local rollBtn = new("TextButton", {
        Size = UDim2.new(0, 96, 0, 30),
        Position = UDim2.new(1, -112, 0.5, -15),
        BackgroundColor3 = Color3.fromRGB(40, 31, 58),
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Font = FONT_M,
        Text = "ROLLBACK",
        TextSize = 12,
        TextColor3 = C.purple2,
    }, rollRow)
    corner(rollBtn, UDim.new(0, 8))
    border(rollBtn, C.stroke)
    onClick(rollBtn, function()
        rollBtn.BackgroundColor3 = Color3.fromRGB(48, 34, 72)
        task.delay(0.12, function()
            if rollBtn and rollBtn.Parent then
                rollBtn.BackgroundColor3 = Color3.fromRGB(40, 31, 58)
            end
        end)
        print("[FUSION SPINS] rollback manual")
        task.spawn(manualRollback)
    end)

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
    }, list)
    task.spawn(function()
        while UIX.alive do
            local cNow = readCount()
            if cNow ~= nil then
                st.spins = cNow
                pushHist(cNow)
            end
            local extra = (type(st.spins) == "number") and (" · restantes " .. st.spins) or ""
            lbl.Text = "spins: " .. tostring(st.text) .. extra
            lbl.TextColor3 = st.ok and C.green or (st.on and C.purple2 or C.muted)
            task.wait(0.3)
        end
    end)

    ------------------------------------------------------------------
    -- loop
    ------------------------------------------------------------------
    task.spawn(function()
        while UIX.alive do
            if st.on then
                local ok, err = pcall(step)
                if not ok then
                    st.fails = st.fails + 1
                    st.text = "erro: " .. tostring(err)
                    print("[FUSION SPINS] " .. tostring(err))
                    if st.fails >= 5 then st.on = false end
                    task.wait(1)
                end
            else
                task.wait(0.3)
            end
        end
    end)

    UIX.spinsCleanup = function()
        st.on = false
        st.text = "desligado"
    end
end
end
