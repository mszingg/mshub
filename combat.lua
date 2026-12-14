-- lua, combat module, client, target: Volleyball Legends (Fusion Hub)
-- dump achou BallService.RF.CreateHitbox de verdade — isso é o hit detection server-side da
-- bola, não HumanoidRootPart. Assinatura (args) ainda não confirmada: intercepto os args que
-- o jogo manda (número ou Vector3) e escalo pelo multiplicador do slider. Roda o remote dump
-- all + mergulha/rebate pra ver a linha [SPY] CreateHitbox e eu travo o multiplicador certo
-- em vez de aplicar em qualquer número/Vector3 que passar.
return function(state, callbacks, tabs)
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local Players = game:GetService("Players")
    local local_player = Players.LocalPlayer

    local function find_knit_remote(service_name, remote_name)
        for _, inst in ipairs(ReplicatedStorage:GetDescendants()) do
            if inst:IsA("RemoteFunction") and inst.Name == remote_name then
                local parent = inst.Parent
                local service = parent and parent.Parent
                if service and service.Name == service_name then return inst end
            end
        end
        return nil
    end

    local create_hitbox_remote = find_knit_remote("BallService", "CreateHitbox")
    local has_hook = (hookmetamethod ~= nil) and (getrawmetatable ~= nil) and (setreadonly ~= nil)

    if create_hitbox_remote and has_hook then
        local mt = getrawmetatable(game)
        local old_namecall = mt.__namecall
        setreadonly(mt, false)

        mt.__namecall = newcclosure(function(self, ...)
            local method = getnamecallmethod()
            local args = { ... }

            if self == create_hitbox_remote and method == "InvokeServer" and state.hitbox_enabled then
                local mult = state.hitbox_size / 6 -- 6 = valor base do slider (make_slider min=5)
                for i, a in ipairs(args) do
                    if typeof(a) == "number" then
                        args[i] = a * mult
                    elseif typeof(a) == "Vector3" then
                        args[i] = a * mult
                    end
                end
                return old_namecall(self, table.unpack(args))
            end

            return old_namecall(self, ...)
        end)

        setreadonly(mt, true)
    end

    -- fallback visual (client-side, não muda hit detection do servidor, só estética local caso
    -- o hook acima não funcione nesse executor)
    local original_size = nil
    local current_part = nil

    local function apply_visual(char)
        local part = char:FindFirstChild("HumanoidRootPart")
        if not part then return end
        current_part = part
        if original_size == nil then original_size = part.Size end
        if state.hitbox_enabled then
            local s = state.hitbox_size
            part.Size = Vector3.new(s, s, s)
        else
            part.Size = original_size
        end
    end

    if local_player.Character then apply_visual(local_player.Character) end
    local_player.CharacterAdded:Connect(function(char)
        original_size = nil
        char:WaitForChild("HumanoidRootPart", 5)
        apply_visual(char)
    end)

    callbacks.hitbox_enabled = function(v)
        if current_part then apply_visual(current_part.Parent) end
    end
    callbacks.hitbox_size = function(v)
        if state.hitbox_enabled and current_part then
            current_part.Size = Vector3.new(v, v, v)
        end
    end
end
