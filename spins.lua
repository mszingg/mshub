-- lua, spins module, client, target: Volleyball Legends (Fusion Hub)
-- dump achou IdleService.RF.SpinWheel (roleta de recompensa idle). se "spins" for os rolls
-- de estilo/cosmético em vez disso, troca os dois argumentos de find_knit_remote abaixo por
-- ("StyleService", "Roll") ou ("AbilityService", "Roll").
return function(state, callbacks, tabs)
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local RunService = game:GetService("RunService")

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

    local acc = 0
    local spinning = false

    RunService.Heartbeat:Connect(function(dt)
        if not state.auto_spin or spinning then return end
        acc = acc + dt
        local interval = 1 / math.max(state.spin_speed, 0.1)
        if acc < interval then return end
        acc = 0

        local remote = find_knit_remote("IdleService", "SpinWheel")
        if not remote then return end

        spinning = true
        task.spawn(function()
            pcall(function() remote:InvokeServer() end)
            spinning = false
        end)
    end)

    callbacks.auto_spin = function(v) end
    callbacks.spin_speed = function(v) end
end
