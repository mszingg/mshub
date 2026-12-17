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
    -- tela de time ficou aberta com a camera presa enquanto o farm joga:
    -- esconde a tela e devolve a camera ao personagem (NAO VERIFICADO em jogo)
    local function camInfo(cam)
        return string.format("tipo=%s subject=%s fov=%.0f pitch=%.2f dist=%.0f", tostring(cam.CameraType),
            cam.CameraSubject and cam.CameraSubject.ClassName or "nil", cam.FieldOfView, cam.CFrame.LookVector.Y,
            (cam.CFrame.Position - (st.hrpPos or cam.CFrame.Position)).Magnitude)
    end
    local function restoreView(itf, hum, hrp)
        if os.clock() - (st.lastView or -1e9) < 0.5 then return end
        st.lastView = os.clock()
        pcall(function()
            local ts = itf and itf:FindFirstChild("TeamSelection")
            if ts and ts:IsA("GuiObject") and ts.Visible then ts.Visible = false end
        end)
        pcall(function()
            local cam = Workspace.CurrentCamera
            st.hrpPos = hrp and hrp.Position
            local snap = st.camSnap
            if not st.viewLogged then
                st.viewLogged = true
                print("[FUSION] camera na quadra: " .. camInfo(cam))
                if snap then print("[FUSION] camera salva ao ligar: tipo=" .. tostring(snap.type) .. " fov=" .. tostring(snap.fov)) end
                local ps = LP:FindFirstChild("PlayerScripts")
                if ps then
                    for _, d in ipairs(ps:GetDescendants()) do
                        if string.find(string.lower(d.Name), "camera", 1, true) then print("[FUSION] script de camera: " .. d:GetFullName() .. " (" .. d.ClassName .. ")") end
                    end
                end
            end
            cam.CameraType = (snap and snap.type) or Enum.CameraType.Custom
            if cam.CameraType == Enum.CameraType.Scriptable then cam.CameraType = Enum.CameraType.Custom end
            cam.CameraSubject = hum
            if snap and snap.fov then cam.FieldOfView = snap.fov end
            LP.CameraMode = Enum.CameraMode.Classic
        end)
    end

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

    -- camera presa de cima (o jogo a trava depois da tela de time): quando o farm
    -- esta na quadra e a camera olha quase reto pra baixo, assume uma camera
    -- por tras do personagem virada pro centro da quadra. Nao mexe durante o golpe
    -- (st.aim). NAO VERIFICADO em jogo.
    local function followCamStep()
        if not (farm.on and UIX.alive) or st.aim then
            if st.followCam then
                st.followCam = false
                pcall(function() Workspace.CurrentCamera.CameraType = Enum.CameraType.Custom end)
            end
            return
        end
        pcall(function()
            local hum, hrp = myParts()
            local cam = Workspace.CurrentCamera
            if not (hum and hrp and cam) or inLobby(hrp) then st.followCam = false return end
            local stuck = cam.CFrame.LookVector.Y < -0.85
            if not (stuck or st.followCam) then return end
            local center = courtCenter(hrp)
            local dir = flat((center or (hrp.Position + hrp.CFrame.LookVector)) - hrp.Position)
            if dir.Magnitude < 1 then dir = flat(hrp.CFrame.LookVector) end
            dir = dir.Unit
            st.followCam = true
            cam.CameraType = Enum.CameraType.Scriptable
            local eye = hrp.Position - dir * 14 + Vector3.new(0, 9, 0)
            cam.CFrame = CFrame.new(eye, hrp.Position + dir * 8)
            cam.FieldOfView = 70
        end)
    end
    pcall(function() RunService:UnbindFromRenderStep("FusionFollowCam") end)
    RunService:BindToRenderStep("FusionFollowCam", 2000, followCamStep)   -- depois do script de camera do jogo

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
                local onCourt = not inLobby(hrp) and farmBall(hrp)
                if mine or onCourt then
                    st.ok = true
                    if inLobby(hrp) then
                        st.text = string.format("na vaga (time %d, pos %d), esperando a partida", mine.team, mine.pos)
                        return
                    end
                    -- ja esta na quadra: joga mesmo com a tela de espera aberta
                    local b0 = farmBall(hrp)
                    if not b0 then
                        st.text = mine and string.format("na vaga (time %d, pos %d), esperando a partida", mine.team, mine.pos) or "na quadra, esperando bola"
                        return
                    end
                    restoreView(itf, hum, hrp)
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
        st.viewLogged, st.camSnap = nil, nil
        if on then
            pcall(function()
                local cam = Workspace.CurrentCamera
                st.camSnap = { type = cam.CameraType, fov = cam.FieldOfView }
            end)
        end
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
        pcall(function() RunService:UnbindFromRenderStep("FusionFollowCam") end)
        pcall(function() Workspace.CurrentCamera.CameraType = Enum.CameraType.Custom end)
        silentShow(false)
        if F.predForce then pcall(F.predForce, false) end
        if F.headForce then pcall(F.headForce, false) end
    end
end
end
