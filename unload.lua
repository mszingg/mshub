-- Fusion Hub · modulo unload
return function(F)
local GENV, LOGO_B64, UIX, b64decode, clearAvatar, conns, float, logoSlots, main, screen = F.GENV, F.LOGO_B64, F.UIX, F.b64decode, F.clearAvatar, F.conns, F.float, F.logoSlots, F.main, F.screen
-- UNLOAD
------------------------------------------------------------------------
local function Unload()
    UIX.alive = false
    if UIX.hitboxCleanup then pcall(UIX.hitboxCleanup) end
    if UIX.espCleanup then pcall(UIX.espCleanup) end
    if UIX.farmCleanup then pcall(UIX.farmCleanup) end
    if UIX.spinsCleanup then pcall(UIX.spinsCleanup) end
    if UIX.miscCleanup then pcall(UIX.miscCleanup) end
    for _, c in ipairs(conns) do
        pcall(function() c:Disconnect() end)
    end
    for i = #conns, 1, -1 do conns[i] = nil end
    if UIX.camConn then
        pcall(function() UIX.camConn:Disconnect() end)
        UIX.camConn = nil
    end
    clearAvatar()
    pcall(function() screen:Destroy() end)
    GENV.FusionHub = nil
end

GENV.FusionHub = { Unload = Unload, Show = function()
    main.Visible = true
    float.Visible = true
end }

-- carrega o logo: escreve o PNG, vira asset; sem suporte, fica a letra "F"
task.spawn(function()
    local ok = pcall(function()
        assert(writefile and getcustomasset, "sem writefile/getcustomasset")
        local name = "fusion_logo.png"
        writefile(name, b64decode(LOGO_B64))
        local asset = getcustomasset(name)
        assert(asset and asset ~= "", "asset vazio")
        for _, s in ipairs(logoSlots) do
            s.img.Image = asset
            s.img.ImageTransparency = 0
            s.fb.Visible = false
        end
    end)
    if not ok then
        print("[FUSION] logo em imagem indisponivel neste executor, usando letra F")
    end
end)

print("[FUSION HUB] interface carregada")
end
