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

    local esp = { head = false, pred = false, thick = 10, range = 15 }
    local headParts = {}   -- holders (Part) de cada jogador
    local headFx = {}      -- Beam 3D + ponto no impacto: some atras de paredes
    local pad, padFx = nil, nil
    local pred = { pts = {}, land = nil, lastSim = 0, lastPos = nil, lastT = 0, vel = Vector3.new(0, 0, 0), lastBall = nil, state = "" }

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
        return pts, land
    end
    UIX.espSim = simulate   -- usado nos testes

    local function hidePred()
        if pad then
            pcall(function() pad:Destroy() end)
            pad = nil
        end
    end

    local function buildPad()
        -- disco 3D no chao (Part cilindro, nao depende de SurfaceGui) + texto "prediction"
        pad = new("Part", {
            Name = "FusionPredictPad",
            Shape = Enum.PartType.Cylinder,
            Anchored = true,
            CanCollide = false,
            CanQuery = false,
            CanTouch = false,
            CastShadow = false,
            Material = Enum.Material.Neon,
            Color = hitbox.color,
            Transparency = 0.45,
            Size = Vector3.new(0.12, 6, 6),   -- eixo X = espessura; Y/Z = diametro
            Parent = Workspace,
        })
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
        padFx = { disc = pad }
    end

    local function updatePred()
        local ball = getBall()
        if not ball or not ball.Parent then
            pred.state = "sem bola"
            hidePred()
            return
        end
        if inCharacter(ball) then
            pred.state = "bola na mao"
            hidePred()
            return
        end
        local now = os.clock()
        local pos = ball.Position
        if pred.lastBall ~= ball or not pred.lastPos or now - pred.lastT > 0.25 then
            pred.vel = ball.AssemblyLinearVelocity
            pred.lastBall = ball
        else
            local dt = now - pred.lastT
            if dt > 0 then
                pred.vel = pred.vel:Lerp((pos - pred.lastPos) / dt, 0.35)
            end
        end
        pred.lastPos, pred.lastT = pos, now

        if pred.vel.Magnitude < SIM.minSpeed then
            pred.state = string.format("bola parada (v=%.1f)", pred.vel.Magnitude)
            hidePred()
            return
        end

        if now - pred.lastSim > 1 / SIM.hz then
            pred.lastSim = now
            pred.pts, pred.land = simulate(pos, pred.vel)
        end

        if pred.land then
            if not (pad and pad.Parent and padFx) then
                hidePred()
                local okb, errb = pcall(buildPad)
                if not okb then
                    hidePred()
                    pred.state = "erro no circulo: " .. tostring(errb)
                    return
                end
            end
            pad.Color = hitbox.color
            pad.CFrame = CFrame.new(pred.land + Vector3.new(0, 0.1, 0)) * CFrame.Angles(0, 0, math.pi / 2)
            pred.state = string.format("ok  v=%.0f", pred.vel.Magnitude)
        else
            pred.state = "sem ponto de queda"
            hidePred()
        end
    end

    ------------------------------------------------------------------
    -- loop + UI + limpeza
    ------------------------------------------------------------------
    local headWasOn = false
    bind(RunService.RenderStepped, function()
        if not UIX.alive then return end
        if esp.head then
            headWasOn = true
            local ok = pcall(updateHead)
            if not ok then hideHead() end
        elseif headWasOn then
            headWasOn = false
            hideHead()
        end
        if esp.pred then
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

    UIX.espCleanup = function()
        for _, p in pairs(headParts) do pcall(function() p:Destroy() end) end
        headParts = {}
        headFx = {}
        if pad then
            pcall(function() pad:Destroy() end)
            pad = nil
        end
    end
end

------------------------------------------------------------------------
end
