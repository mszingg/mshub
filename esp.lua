-- lua, esp module, client, target: Volleyball Legends (Fusion Hub)
return function(state, callbacks, tabs, set_status, force_toggle_off)
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local Workspace = game:GetService("Workspace")
    local LocalPlayer = Players.LocalPlayer

    local entries = {}
    local ball_hl, ball_bb = nil, nil
    local ball_part = nil
    local crates = {}
    local crate_patterns = { "Crate", "Box", "Bonus", "Pickup", "Reward" }

    local function remove_player(plr)
        local e = entries[plr]
        if not e then return end
        if e.hl then e.hl:Destroy() end
        if e.bb then e.bb:Destroy() end
        entries[plr] = nil
    end

    local function add_player(plr)
        if plr == LocalPlayer then return end
        if entries[plr] then remove_player(plr) end
        local char = plr.Character
        if not char then return end

        local hl = Instance.new("Highlight")
        hl.FillColor = Color3.fromRGB(150, 60, 225)
        hl.OutlineColor = Color3.fromRGB(232, 226, 238)
        hl.FillTransparency = 0.7
        hl.OutlineTransparency = 0
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Enabled = state.esp_players
        hl.Parent = char

        local head = char:FindFirstChild("Head")
        local bb = Instance.new("BillboardGui")
        bb.Size = UDim2.new(0, 150, 0, 34)
        bb.StudsOffset = Vector3.new(0, 2.3, 0)
        bb.AlwaysOnTop = true
        bb.Enabled = state.esp_players
        bb.Adornee = head or char:FindFirstChild("HumanoidRootPart")
        bb.Parent = head or char:FindFirstChild("HumanoidRootPart") or char

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.TextColor3 = Color3.fromRGB(232, 226, 238)
        label.Font = Enum.Font.GothamBold
        label.TextSize = 13
        label.TextStrokeTransparency = 0.35
        label.Text = plr.Name
        label.Parent = bb

        entries[plr] = { hl = hl, bb = bb, label = label }
    end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            if plr.Character then add_player(plr) end
            plr.CharacterAdded:Connect(function()
                task.wait(0.3)
                add_player(plr)
            end)
            plr.CharacterRemoving:Connect(function() remove_player(plr) end)
        end
    end

    Players.PlayerAdded:Connect(function(plr)
        if plr == LocalPlayer then return end
        plr.CharacterAdded:Connect(function()
            task.wait(0.3)
            add_player(plr)
        end)
        plr.CharacterRemoving:Connect(function() remove_player(plr) end)
    end)

    Players.PlayerRemoving:Connect(remove_player)

    local function is_ball(inst)
        if not (inst:IsA("BasePart") or inst:IsA("Model")) then return false end
        local n = inst.Name:lower()
        return n:find("ball") ~= nil or n:find("volley") ~= nil
    end

    local function find_ball()
        for _, inst in ipairs(Workspace:GetChildren()) do
            if is_ball(inst) then return inst end
        end
        for _, inst in ipairs(Workspace:GetDescendants()) do
            if is_ball(inst) then return inst end
        end
        return nil
    end

    local function clear_ball()
        if ball_hl then ball_hl:Destroy() ball_hl = nil end
        if ball_bb then ball_bb:Destroy() ball_bb = nil end
        ball_part = nil
    end

    local function attach_ball(inst)
        if not inst or ball_part == inst then return end
        clear_ball()
        ball_part = inst

        ball_hl = Instance.new("Highlight")
        ball_hl.Adornee = inst
        ball_hl.FillColor = Color3.fromRGB(0, 200, 255)
        ball_hl.FillTransparency = 0.35
        ball_hl.OutlineColor = Color3.fromRGB(255, 255, 255)
        ball_hl.OutlineTransparency = 0
        ball_hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        ball_hl.Enabled = state.esp_ball
        ball_hl.Parent = inst

        ball_bb = Instance.new("BillboardGui")
        ball_bb.Adornee = inst
        ball_bb.Size = UDim2.new(0, 90, 0, 22)
        ball_bb.StudsOffset = Vector3.new(0, 2.5, 0)
        ball_bb.AlwaysOnTop = true
        ball_bb.Enabled = state.esp_ball
        ball_bb.Parent = inst

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.Text = "BOLA"
        label.TextColor3 = Color3.fromRGB(0, 200, 255)
        label.Font = Enum.Font.GothamBold
        label.TextSize = 12
        label.TextStrokeTransparency = 0
        label.Parent = ball_bb
    end

    local function matches_crate(inst)
        for _, p in ipairs(crate_patterns) do
            if inst.Name:find(p, 1, true) then return true end
        end
        return false
    end

    local function add_crate(inst)
        if crates[inst] then return end
        if #crate_patterns == 0 then return end
        local count = 0
        for _ in pairs(crates) do count = count + 1 end
        if count >= 250 then return end

        local hl = Instance.new("Highlight")
        hl.FillColor = Color3.fromRGB(255, 200, 60)
        hl.OutlineColor = Color3.fromRGB(255, 225, 130)
        hl.FillTransparency = 0.55
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Enabled = state.esp_crates
        hl.Parent = inst
        crates[inst] = hl
    end

    local function scan_crates()
        for _, inst in ipairs(Workspace:GetDescendants()) do
            if (inst:IsA("BasePart") or inst:IsA("Model")) and matches_crate(inst) then
                add_crate(inst)
            end
        end
    end

    Workspace.DescendantAdded:Connect(function(inst)
        if state.esp_crates and (inst:IsA("BasePart") or inst:IsA("Model")) and matches_crate(inst) then
            task.defer(add_crate, inst)
        end
        if state.esp_ball and is_ball(inst) and not (ball_part and ball_part.Parent) then
            task.defer(attach_ball, inst)
        end
    end)

    Workspace.DescendantRemoving:Connect(function(inst)
        crates[inst] = nil
        if inst == ball_part then clear_ball() end
    end)

    task.spawn(function()
        while task.wait(0.25) do
            if state.esp_ball then
                if not (ball_part and ball_part.Parent) then
                    local b = find_ball()
                    if b then attach_ball(b) end
                end
            end
            if state.esp_crates then scan_crates() end
        end
    end)

    RunService.Heartbeat:Connect(function()
        if not state.esp_players then return end
        local cam = Workspace.CurrentCamera
        if not cam then return end
        for plr, e in pairs(entries) do
            local char = plr.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp and e.label then
                if state.esp_distance then
                    local d = (hrp.Position - cam.CFrame.Position).Magnitude
                    e.label.Text = string.format("%s [%dm]", plr.Name, math.floor(d))
                else
                    e.label.Text = plr.Name
                end
            end
        end
    end)

    callbacks.esp_players = function(v)
        for plr, e in pairs(entries) do
            if e.hl then e.hl.Enabled = v end
            if e.bb then e.bb.Enabled = v end
        end
        if v then
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer and not entries[plr] and plr.Character then
                    add_player(plr)
                end
            end
        end
    end

    callbacks.esp_ball = function(v)
        if ball_hl then ball_hl.Enabled = v end
        if ball_bb then ball_bb.Enabled = v end
        if v and not (ball_part and ball_part.Parent) then
            local b = find_ball()
            if b then attach_ball(b) end
        end
    end

    callbacks.esp_crates = function(v)
        if v then scan_crates() end
        for inst, hl in pairs(crates) do
            if inst.Parent then hl.Enabled = v end
        end
    end
end
