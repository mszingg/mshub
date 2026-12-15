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
        zone = 55,          -- normal: so corre atras da bola dentro dessa distancia da posicao inicial
        padRadius = 5,      -- distancia (studs) para considerar que chegou no circulo
        joinRetry = 7,      -- segundos ate tentar entrar de novo
        knit = "sleitnick_knit",
        playPath = { "Volleyball Lobby", "Interactables", "PLAY", "Glow" },
    }

    local farm = { on = false, mode = "normal", team = 1, pos = 3 }
    local st = { text = "desligado", ok = false, lastJoin = -1e9, lastHit = -1e9, lastPick = -1e9, home = nil, last = 0 }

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

    -- centro da quadra = media dos jogadores na partida
    local function courtCenter(hrp)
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

    ------------------------------------------------------------------
    -- golpe: CreateHitbox + Interact (formato do probe)
    ------------------------------------------------------------------
    local function hit(move, ball, look, moveDir, jumping)
        local sid = serverId(ball)
        if not sid then st.text = "bola sem ServerId" return false end
        local key = move .. tostring(math.floor(os.clock() * 1000) % 1000000)
        if jumping then
            callAsync("BallService", "Jump", true)
            callAsync("GameService", "RegisterMoved", "Jump")
            callAsync("BallService", "UpdateTilt", 0, 1, 0)
        end
        callAsync("BallService", "CreateHitbox", {
            BallId = sid, Charge = 1, Key = key,
            ClientTimestamp = Workspace:GetServerTimeNow(), Move = move,
        })
        callAsync("BallService", "Interact", {
            Charge = 1, Move = move, SpecialCharge = 0,
            TiltDirection = Vector3.new(0, 1, 0), BallId = sid,
            MoveDirection = moveDir or Vector3.new(0, 0, 0), Key = key,
            From = "Client", LookVector = look,
            Timestamp = Workspace:GetServerTimeNow(), ClientCanRunSpecial = false,
        })
        if jumping then
            task.delay(0.35, function() callAsync("BallService", "Jump", false) end)
        end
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
    -- botoes numerados da tela, preferindo a posicao/time pedidos
    local function candidates(sg)
        local list = {}
        for _, d in ipairs(sg:GetDescendants()) do
            if d:IsA("GuiButton") and shown(d, sg) and d.AbsoluteSize.X > 8 then
                local n = numberOf(d)
                if n then list[#list + 1] = { b = d, n = n, x = d.AbsolutePosition.X } end
            end
        end
        local sign = (farm.team == 1) and 1 or -1
        table.sort(list, function(a, c)
            local am, cm = (a.n == farm.pos) and 0 or 1, (c.n == farm.pos) and 0 or 1
            if am ~= cm then return am < cm end
            return a.x * sign < c.x * sign
        end)
        return list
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
            local ok, res = call("GameService", "RequestJoin", farm.team, farm.pos)
            st.text = string.format("entrando (time %d, pos %d): %s", farm.team, farm.pos,
                ok and tostring(res) or ("erro " .. tostring(res)))
        end)
    end

    ------------------------------------------------------------------
    -- loop
    ------------------------------------------------------------------
    local function stepNormal(hum, hrp, ball)
        local center = courtCenter(hrp)
        st.home = st.home or hrp.Position
        local bp = ball.Position
        local land = F.predGet and F.predGet()
        local target = land or bp
        local dz = flat(target - st.home).Magnitude
        if dz <= CFG.zone then
            hum:MoveTo(Vector3.new(target.X, hrp.Position.Y, target.Z))
        else
            hum:MoveTo(Vector3.new(st.home.X, hrp.Position.Y, st.home.Z))
        end
        local d = (bp - hrp.Position).Magnitude
        if d > CFG.hitRange or os.clock() - st.lastHit < CFG.cooldown then
            if d > CFG.hitRange then st.text = string.format("indo na bola (%.0f)", d) end
            return
        end
        local h = bp.Y - hrp.Position.Y
        local m = mate(hrp, center)
        local dir = m and unit(m.Position - hrp.Position) or unit(center - hrp.Position)
        local move, look, jumping = "Bump", dir, false
        if h > 6.5 then
            move, look, jumping = "Spike", unit(center - hrp.Position), true   -- por cima da rede
            pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end)
        elseif h > 3 then
            move = "Set"
        end
        pcall(function() hrp.CFrame = CFrame.new(hrp.Position, hrp.Position + look) end)
        hit(move, ball, look, Vector3.new(0, 0, 0), jumping)
    end

    local function stepOP(hum, hrp, ball)
        local center = courtCenter(hrp)
        local bp = ball.Position
        local look = unit(center - hrp.Position)
        -- fica em cima da bola e bate
        pcall(function() hrp.CFrame = CFrame.new(bp + Vector3.new(0, 3, 0), bp + Vector3.new(0, 3, 0) + look) end)
        pcall(function() hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0) end)
        if os.clock() - st.lastHit >= CFG.cooldown * 0.7 then
            hit("Bump", ball, look, Vector3.new(0, 0, 0), false)
        end
    end

    local acc = 0
    bind(RunService.Heartbeat, function(dt)
        if not UIX.alive or not farm.on then return end
        acc = acc + dt
        if acc < 0.08 then return end
        acc = 0
        local ok, err = pcall(function()
            local hum, hrp = myParts()
            if not hum then st.text = "sem personagem" st.ok = false return end
            if inLobby(hrp) then
                st.home = nil
                st.ok = false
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
                        local list = candidates(sg)
                        if #list > 0 then
                            st.pickIdx = (st.pickIdx or 0) % #list + 1
                            local c = list[st.pickIdx]
                            clickBtn(c.b, sg)
                            st.text = string.format("clicando na posicao %d (%d/%d)", c.n, st.pickIdx, #list)
                        else
                            st.text = "tela de escolha aberta, sem botoes numerados"
                        end
                    end
                elseif waited >= 3 and os.clock() - st.lastJoin >= CFG.joinRetry then
                    tryJoin()
                elseif string.sub(st.text, 1, 7) ~= "entrand" then
                    st.text = "no circulo, esperando a tela abrir..."
                end
                return
            end
            local ball = getBall()
            if not ball or not ball.Parent then
                st.ok = true
                st.text = "na partida, esperando bola"
                return
            end
            st.ok = true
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
        st.home, st.lastJoin, st.lastHit, st.lastPick, st.pickIdx, st.arrived = nil, -1e9, -1e9, -1e9, nil, nil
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
    segRow(2, "Time", { { text = "1", value = 1 }, { text = "2", value = 2 } },
        function() return farm.team end, function(v) farm.team = v end)
    makeSlider(panel, 3, "Posição", 1, 6, farm.pos, function(v) farm.pos = math.floor(v + 0.5) end, 1, "", nil, "")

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

    UIX.farmCleanup = function()
        farm.on = false
        if F.predForce then pcall(F.predForce, false) end
    end
end
end
