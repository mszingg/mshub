-- lua, spin module, client, target: Volleyball Legends (Fusion Hub)
-- Auto rollback = segura o save enquanto gira; quando os spins acabam, rejoin
-- pro servidor recarregar o perfil (spins voltam). Se o alvo sair antes, solta o
-- save pra ele persistir.
return function(state, callbacks, tabs, set_status, force_toggle_off)
    local Players = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local TeleportService = game:GetService("TeleportService")
    local LocalPlayer = Players.LocalPlayer

    local PINNED = { lucky_style = nil, lucky_ability = nil, style = nil, ability = nil }

    local SAVE_PATTERNS = {
        "save", "sync", "profile", "datastore", "persist",
        "checkpoint", "autosave", "updatedata", "setdata", "commit", "store",
    }
    local LUCKY_ARG = true

    local remotes = {}
    for _, inst in ipairs(ReplicatedStorage:GetDescendants()) do
        if inst:IsA("RemoteFunction") or inst:IsA("RemoteEvent") then
            remotes[#remotes + 1] = inst
        end
    end

    local function find_by_fullname(name)
        if not name then return nil end
        for _, inst in ipairs(remotes) do
            if inst:GetFullName() == name then return inst end
        end
        return nil
    end

    local function find_remote(service_key, name_keys)
        for _, inst in ipairs(remotes) do
            local parent = inst.Parent
            local service = parent and parent.Parent
            local sname = service and service.Name:lower() or ""
            local rname = inst.Name:lower()
            if sname:find(service_key, 1, true) then
                for _, nk in ipairs(name_keys) do
                    if rname:find(nk, 1, true) then return inst end
                end
            end
        end
        return nil
    end

    local function resolve_pool(pool)
        pool = pool or state.spin_pool
        local is_ability = pool:find("Ability") ~= nil
        local is_lucky = pool:find("Lucky") ~= nil
        local service_key = is_ability and "ability" or "style"

        local remote
        if is_ability then
            remote = find_by_fullname(PINNED.lucky_ability)
        else
            remote = find_by_fullname(PINNED.lucky_style)
        end
        if not remote then
            remote = find_by_fullname(is_ability and PINNED.ability or PINNED.style)
        end

        if not remote then
            if is_lucky then
                remote = find_remote(service_key, { "lucky" })
            end
            if not remote then
                remote = find_remote(service_key, { "spin", "roll" })
            end
        end

        if not remote and not is_ability then
            remote = find_remote("idle", { "spin", "wheel" })
        end

        if not remote then return nil, false end

        local lucky = is_lucky and not remote.Name:lower():find("lucky", 1, true)
        return remote, lucky
    end

    local function has_lucky_remote()
        return find_remote("style", { "lucky" }) or find_remote("ability", { "lucky" })
    end

    local function read_spins(pool)
        local want_lucky = (pool or state.spin_pool):find("Lucky") ~= nil

        local function score(name)
            name = name:lower()
            if not name:find("spin", 1, true) then return -1 end
            if want_lucky then
                return name:find("lucky", 1, true) and 3 or -1
            end
            return name:find("lucky", 1, true) and -1 or 2
        end

        local best, best_score = nil, -1
        local function consider(inst, name)
            local s = score(name)
            if s > best_score and (inst:IsA("IntValue") or inst:IsA("NumberValue")) then
                best, best_score = inst, s
            end
        end

        for name, val in pairs(LocalPlayer:GetAttributes()) do
            if type(val) == "number" then
                local s = score(name)
                if s > best_score then best, best_score = val, s end
            end
        end

        for _, inst in ipairs(LocalPlayer:GetDescendants()) do
            if inst:IsA("IntValue") or inst:IsA("NumberValue") then
                consider(inst, inst.Name)
            end
        end

        if best == nil then return nil end
        if type(best) == "number" then return best end
        return best.Value
    end

    local lock = false
    local hooked = false

    local function is_save_remote(inst)
        local n = inst.Name:lower()
        for _, p in ipairs(SAVE_PATTERNS) do
            if n:find(p, 1, true) then return true end
        end
        return false
    end

    local function install_hook()
        if hooked then return end
        if not (getrawmetatable and hookmetamethod and setreadonly and newcclosure) then return end
        local mt = getrawmetatable(game)
        local old = mt.__namecall
        setreadonly(mt, false)
        mt.__namecall = newcclosure(function(self, ...)
            local method = getnamecallmethod()
            if lock and (method == "InvokeServer" or method == "FireServer") then
                if typeof(self) == "Instance" and is_save_remote(self) then
                    return nil
                end
            end
            return old(self, ...)
        end)
        setreadonly(mt, true)
        hooked = true
    end

    install_hook()

    local rolling_back = false

    local function do_rollback(reason)
        if rolling_back then return end
        rolling_back = true
        lock = true
        set_status("rollback: " .. tostring(reason or "manual"))
        task.wait(0.4)
        pcall(function()
            TeleportService:Teleport(game.PlaceId, LocalPlayer)
        end)
        task.delay(4, function()
            pcall(function() LocalPlayer:Kick("rollback") end)
        end)
    end

    callbacks.rollback_now = function()
        do_rollback("botão")
    end

    local function normalize(s)
        return tostring(s):lower():gsub("%s+", ""):gsub("[%p]", "")
    end

    local function matches_target(value, target)
        if not value then return false end
        local t = normalize(target)
        if type(value) == "string" then
            return normalize(value):find(t, 1, true) ~= nil
        elseif type(value) == "table" then
            for _, v in pairs(value) do
                if matches_target(v, target) then return true end
            end
        end
        return false
    end

    local function check_attributes(target)
        for name, val in pairs(LocalPlayer:GetAttributes()) do
            if type(val) == "string" and matches_target(val, target) then
                return true
            end
        end
        return false
    end

    local spins_done = 0
    local spin_busy = false
    local last_spin = 0

    local function do_spin()
        if spin_busy then return end
        local remote, lucky = resolve_pool(state.spin_pool)
        if not remote then
            set_status("remote de spin não achado")
            force_toggle_off("auto_spin")
            return
        end

        spin_busy = true
        local args = lucky and { LUCKY_ARG } or {}
        local ok, res = pcall(function() return remote:InvokeServer(table.unpack(args)) end)
        spin_busy = false
        spins_done = spins_done + 1

        if ok and matches_target(res, state.spin_target) then
            lock = false
            set_status("ALVO: " .. state.spin_target .. " — salvando")
            force_toggle_off("auto_spin")
            task.wait(2)
            pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
            return
        end

        if check_attributes(state.spin_target) then
            lock = false
            set_status("alvo confirmado nos atributos")
            force_toggle_off("auto_spin")
        end
    end

    task.spawn(function()
        while true do
            task.wait(0.15)

            if state.auto_rollback then
                local count = read_spins(state.spin_pool)
                if count == nil then count = -spins_done end
                if count <= state.rollback_at then
                    do_rollback("spins acabaram")
                    break
                end
            end

            if state.auto_spin then
                local now = os.clock()
                if now - last_spin >= state.spin_delay then
                    if state.max_spins > 0 and spins_done >= state.max_spins then
                        set_status("limite de spins atingido")
                        force_toggle_off("auto_spin")
                    else
                        last_spin = now
                        do_spin()
                    end
                end
            end
        end
    end)

    callbacks.auto_spin = function(v)
        if v then
            lock = true
            spins_done = 0
            set_status("auto spin ativo")
            local remote = resolve_pool(state.spin_pool)
            if not remote then set_status("remote não achado") force_toggle_off("auto_spin") end
        else
            if not state.auto_rollback then lock = false end
        end
    end

    callbacks.auto_rollback = function(v)
        if v then
            lock = true
            set_status("auto rollback armado")
            if not has_lucky_remote() then
                set_status("aviso: remote lucky não achado")
            end
        else
            if not state.auto_spin then lock = false end
        end
    end

    callbacks.spin_delay = function() end
    callbacks.max_spins = function() end
    callbacks.rollback_at = function() end
    callbacks.spin_target = function() end
end
