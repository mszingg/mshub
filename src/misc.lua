-- Fusion Hub · modulo misc
return function(F)
local UIX, Workspace, makeList, makeToggle, pages = F.UIX, F.Workspace, F.makeList, F.makeToggle, F.pages
-- MISC: MODO LEVE (forte): apaga texturas, deixa o chao liso, limpa o ceu
------------------------------------------------------------------------
do
    local Lighting = game:GetService("Lighting")
    local lite = { on = false, undo = {}, rec = {}, madeSky = nil, conn = nil, conn2 = nil, token = 0 }
    local FACES = { "SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp" }

    -- muda a propriedade e guarda como desfazer
    local function setp(inst, prop, val)
        local ok, old = pcall(function() return inst[prop] end)
        if not ok then return end
        if pcall(function() inst[prop] = val end) then
            lite.undo[#lite.undo + 1] = function()
                pcall(function() inst[prop] = old end)
            end
        end
    end

    local function liteInst(o)
        if o:IsA("Sky") then
            for _, f in ipairs(FACES) do setp(o, f, "") end
            setp(o, "StarCount", 0)
            setp(o, "CelestialBodiesShown", false)
        elseif o:IsA("Atmosphere") then
            setp(o, "Density", 0)
            setp(o, "Haze", 0)
            setp(o, "Glare", 0)
        elseif o:IsA("PostEffect") or o:IsA("Clouds") then
            setp(o, "Enabled", false)
        end
    end

    -- guarda o valor original no 1o toque
    local function save(o, prop)
        local r = lite.rec[o]
        if not r then
            r = {}
            lite.rec[o] = r
        end
        if r[prop] == nil then
            local ok, v = pcall(function() return o[prop] end)
            if ok then r[prop] = v end
        end
    end

    local function isMine(o)
        if string.sub(o.Name, 1, 6) == "Fusion" then return true end
        local p = o.Parent
        return p ~= nil and string.sub(p.Name, 1, 6) == "Fusion"
    end

    -- apaga a textura/efeito de um objeto do mapa (jogadores e bola ficam intactos)
    local function wipe(o)
        if isMine(o) or o:IsA("Terrain") then return end
        if o:IsA("BasePart") then
            local m = o:FindFirstAncestorOfClass("Model")
            if m and (m:FindFirstChildOfClass("Humanoid")
                or string.find(string.lower(m.Name), "ball", 1, true)) then return end
            if string.find(string.lower(o.Name), "ball", 1, true) then return end
            save(o, "Material"); save(o, "Reflectance"); save(o, "CastShadow")
            o.Material = Enum.Material.SmoothPlastic
            o.Reflectance = 0
            o.CastShadow = false
            if o:IsA("MeshPart") then
                save(o, "TextureID")
                o.TextureID = ""
            end
        elseif o:IsA("Decal") or o:IsA("Texture") then
            save(o, "Transparency")
            o.Transparency = 1
        elseif o:IsA("SurfaceAppearance") then
            save(o, "Parent")
            o.Parent = nil
        elseif o:IsA("ParticleEmitter") or o:IsA("Trail") or o:IsA("Beam") or o:IsA("Smoke")
            or o:IsA("Fire") or o:IsA("Sparkles") or o:IsA("Light") then
            save(o, "Enabled")
            o.Enabled = false
        end
    end

    local function sweep()
        lite.token = lite.token + 1
        local tk = lite.token
        task.spawn(function()
            local n = 0
            for _, o in ipairs(Workspace:GetDescendants()) do
                if not (lite.on and lite.token == tk) then return end
                pcall(wipe, o)
                n = n + 1
                if n % 300 == 0 then task.wait() end
            end
        end)
    end

    local function liteOn()
        lite.undo = {}
        lite.rec = {}
        -- iluminacao e ceu
        setp(Lighting, "GlobalShadows", false)
        setp(Lighting, "EnvironmentDiffuseScale", 0)
        setp(Lighting, "EnvironmentSpecularScale", 0)
        for _, o in ipairs(Lighting:GetChildren()) do liteInst(o) end
        if not Lighting:FindFirstChildOfClass("Sky") then
            local ok, sk = pcall(function()
                local x = Instance.new("Sky")
                for _, f in ipairs(FACES) do x[f] = "" end
                x.StarCount = 0
                x.CelestialBodiesShown = false
                x.Parent = Lighting
                return x
            end)
            if ok then lite.madeSky = sk end
        end
        -- terreno: sem decoracao nem agua
        local terrain = Workspace:FindFirstChildOfClass("Terrain")
        if terrain then
            setp(terrain, "Decoration", false)
            setp(terrain, "WaterWaveSize", 0)
            setp(terrain, "WaterWaveSpeed", 0)
            setp(terrain, "WaterReflectance", 0)
            for _, o in ipairs(terrain:GetChildren()) do liteInst(o) end
        end
        -- qualidade grafica no minimo (+ motor de luz mais leve, se o executor deixar)
        pcall(function()
            local r = settings().Rendering
            local old = r.QualityLevel
            r.QualityLevel = Enum.QualityLevel.Level01
            lite.undo[#lite.undo + 1] = function()
                pcall(function() r.QualityLevel = old end)
            end
        end)
        pcall(function()
            local r = settings().Rendering
            local old = r.MeshPartDetailLevel
            r.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level04
            lite.undo[#lite.undo + 1] = function()
                pcall(function() r.MeshPartDetailLevel = old end)
            end
        end)
        pcall(function()
            if sethiddenproperty and gethiddenproperty then
                local old = gethiddenproperty(Lighting, "Technology")
                sethiddenproperty(Lighting, "Technology", Enum.Technology.Compatibility)
                lite.undo[#lite.undo + 1] = function()
                    pcall(function() sethiddenproperty(Lighting, "Technology", old) end)
                end
            end
        end)
        lite.conn = Lighting.DescendantAdded:Connect(function(o)
            task.defer(function()
                if lite.on then pcall(liteInst, o) end
            end)
        end)
        -- mapa: tudo que aparecer novo tambem e limpo
        sweep()
        lite.conn2 = Workspace.DescendantAdded:Connect(function(o)
            if lite.on then pcall(wipe, o) end
        end)
    end

    local function liteOff()
        lite.token = lite.token + 1
        if lite.conn then lite.conn:Disconnect() lite.conn = nil end
        if lite.conn2 then lite.conn2:Disconnect() lite.conn2 = nil end
        for i = #lite.undo, 1, -1 do pcall(lite.undo[i]) end
        lite.undo = {}
        for o, r in pairs(lite.rec) do
            pcall(function()
                for k, v in pairs(r) do o[k] = v end
            end)
        end
        lite.rec = {}
        if lite.madeSky then
            pcall(function() lite.madeSky:Destroy() end)
            lite.madeSky = nil
        end
    end

    local miscList = makeList(pages.misc, 0)
    makeToggle(miscList, 0, "Modo leve", false, function(on)
        if on == lite.on then return end
        lite.on = on
        if on then liteOn() else liteOff() end
    end)

    UIX.miscCleanup = function()
        if lite.on then
            lite.on = false
            liteOff()
        end
    end
end

------------------------------------------------------------------------
end
