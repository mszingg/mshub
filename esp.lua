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
    local SIM = { step = 0.05, maxT = 3.6, hz = 16, maxBounces = 3, minSpeed = 3 }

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
            local gravity = Vector3.new(0, -PHYS.gravity, 0)
            local stepv = vel * SIM.step + gravity * (0.5 * SIM.step * SIM.step)
            vel = vel + gravity * SIM.step
            if stepv.Magnitude < 1e-5 then break end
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
                    t = t + SIM.step * math.clamp(hit.Distance / stepv.Magnitude, 0, 1)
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
        return pts, land, t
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

        -- Uma bola ja lancada usa sua trajetoria real, nao a mira estimada.
        local observedSpeed = 0
        if pred.observedBall == ball and pred.observedPos and pred.observedT then
            local elapsed = now - pred.observedT
            if elapsed > 0 and elapsed < 0.25 then
                observedSpeed = (ball.Position - pred.observedPos).Magnitude / elapsed
            end
        end
        pred.observedBall, pred.observedPos, pred.observedT = ball, ball.Position, now
        local okA, aim = pcall(aimPredict, ball)
        if okA and aim and (aim.tag == "saque" or observedSpeed < 8) then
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
