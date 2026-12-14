-- lua, combat module, client, target: Volleyball Legends (Fusion Hub)
return function(state, callbacks, tabs, set_status, force_toggle_off)
    local Players = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local Workspace = game:GetService("Workspace")
    local RunService = game:GetService("RunService")
    local LocalPlayer = Players.LocalPlayer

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

    local function find_remote_by_keywords(keywords)
        for _, inst in ipairs(ReplicatedStorage:GetDescendants()) do
            if inst:IsA("RemoteEvent") or inst:IsA("RemoteFunction") then
                local n = inst.Name:lower()
                for _, kw in ipairs(keywords) do
                    if n:find(kw, 1, true) then return inst end
                end
            end
        end
        return nil
    end

    local create_hitbox_remote = find_knit_remote("BallService", "CreateHitbox")
    local has_hook = (hookmetamethod ~= nil) and (getrawmetatable ~= nil) and (setreadonly ~= nil)

    if create_hitbox_remote then
        set_status("CreateHitbox encontrado")
    else
        set_status("CreateHitbox não achado — hitbox só visual")
    end

    if create_hitbox_remote and has_hook then
        local mt = getrawmetatable(game)
        local old_namecall = mt.__namecall
        setreadonly(mt, false)

        mt.__namecall = newcclosure(function(self, ...)
            local method = getnamecallmethod()
            local args = { ... }

            if self == create_hitbox_remote and method == "InvokeServer" and state.hitbox_enabled then
                local mult = state.hitbox_size / 6
                for i, a in ipairs(args) do
                    if typeof(a) == "number" then
                        if a >= 0.5 and a <= 50 then
                            args[i] = a * mult
                        end
                    elseif typeof(a) == "Vector3" then
                        local m = a.Magnitude
                        if m >= 0.5 and m <= 50 then
                            args[i] = a * mult
                        end
                    end
                end
                return old_namecall(self, table.unpack(args))
            end

            return old_namecall(self, ...)
        end)

        setreadonly(mt, true)
    end

    local visual_part = nil

    local function destroy_visual()
        if visual_part then visual_part:Destroy() visual_part = nil end
    end

    local function rebuild_visual()
        destroy_visual()
        if not state.hitbox_enabled then return end

        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end

        local p = Instance.new("Part")
        p.Name = "P_HitboxVisual"
        p.Size = Vector3.new(state.hitbox_size, state.hitbox_size, state.hitbox_size)
        p.Transparency = 0.75
        p.Color = Color3.fromRGB(150, 60, 225)
        p.Material = Enum.Material.ForceField
        p.CanCollide = false
        p.CanQuery = false
        p.CanTouch = false
        p.Massless = true
        p.Anchored = false
        p.Parent = char

        p.CFrame = hrp.CFrame
        local weld = Instance.new("WeldConstraint")
        weld.Part0 = hrp
        weld.Part1 = p
        weld.Parent = p

        visual_part = p
    end

    callbacks.hitbox_enabled = function() rebuild_visual() end
    callbacks.hitbox_size = function(v)
        if visual_part then
            visual_part.Size = Vector3.new(v, v, v)
        end
    end

    LocalPlayer.CharacterAdded:Connect(function()
        visual_part = nil
        task.wait(0.4)
        rebuild_visual()
    end)

    local serve_remote = find_remote_by_keywords({ "serve" })
    local spike_remote = find_remote_by_keywords({ "spike", "attack", "hit" })
    local dive_remote = find_remote_by_keywords({ "dive" })

    if not serve_remote and not spike_remote and not dive_remote then
        set_status("ações: nenhum remote achado")
    else
        set_status("ações: " .. (serve_remote and "serve " or "") .. (spike_remote and "spike " or "") .. (dive_remote and "dive" or ""))
    end

    local function get_ball()
        for _, inst in ipairs(Workspace:GetDescendants()) do
            if inst:IsA("BasePart") and inst.Name:lower():find("ball", 1, true) then
                return inst
            end
        end
        return nil
    end

    local function fire(remote)
        if not remote then return end
        task.spawn(function()
            pcall(function()
                if remote:IsA("RemoteEvent") then
                    remote:FireServer()
                else
                    remote:InvokeServer()
                end
            end)
        end)
    end

    local last_action = 0
    RunService.Heartbeat:Connect(function()
        if not (state.auto_serve or state.auto_spike or state.auto_dive) then return end
        local now = os.clock()
        if now - last_action < 0.25 then return end

        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end

        local ball = get_ball()
        if not ball then return end

        local dist = (ball.Position - hrp.Position).Magnitude
        if dist > state.hit_range then return end

        if state.auto_serve and serve_remote then
            fire(serve_remote)
            last_action = now
        elseif state.auto_spike and spike_remote then
            fire(spike_remote)
            last_action = now
        elseif state.auto_dive and dive_remote then
            fire(dive_remote)
            last_action = now
        end
    end)
end
