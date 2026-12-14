-- lua, esp module, client, target: Volleyball Legends (Fusion Hub)
return function(state, callbacks, tabs)
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local local_player = Players.LocalPlayer

    local player_highlights = {}   -- [Player] = Highlight
    local player_labels = {}       -- [Player] = BillboardGui
    local box_highlights = {}      -- [Instance] = Highlight

    -- ESP Jogadores: highlight + nome/distância via billboard
    local function add_player_esp(plr)
        if plr == local_player then return end
        local char = plr.Character
        if not char then return end

        local hl = Instance.new("Highlight")
        hl.FillColor = Color3.fromRGB(150, 60, 225)
        hl.OutlineColor = Color3.fromRGB(230, 225, 235)
        hl.FillTransparency = 0.7
        hl.OutlineTransparency = 0
        hl.Enabled = state.esp_players
        hl.Parent = char
        player_highlights[plr] = hl

        local head = char:FindFirstChild("Head")
        if head then
            local bb = Instance.new("BillboardGui")
            bb.Size = UDim2.new(0, 140, 0, 36)
            bb.StudsOffset = Vector3.new(0, 2.2, 0)
            bb.AlwaysOnTop = true
            bb.Enabled = state.esp_players
            bb.Parent = head

            local label = Instance.new("TextLabel")
            label.Size = UDim2.new(1, 0, 1, 0)
            label.BackgroundTransparency = 1
            label.TextColor3 = Color3.fromRGB(230, 225, 235)
            label.Font = Enum.Font.GothamBold
            label.TextSize = 13
            label.TextStrokeTransparency = 0.4
            label.Text = plr.Name
            label.Parent = bb

            player_labels[plr] = { gui = bb, label = label }
        end
    end

    local function remove_player_esp(plr)
        if player_highlights[plr] then player_highlights[plr]:Destroy() player_highlights[plr] = nil end
        if player_labels[plr] then player_labels[plr].gui:Destroy() player_labels[plr] = nil end
    end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr.Character then add_player_esp(plr) end
        plr.CharacterAdded:Connect(function() remove_player_esp(plr) add_player_esp(plr) end)
    end
    Players.PlayerAdded:Connect(function(plr)
        plr.CharacterAdded:Connect(function() remove_player_esp(plr) add_player_esp(plr) end)
    end)
    Players.PlayerRemoving:Connect(remove_player_esp)

    callbacks.esp_players = function(v)
        for plr, hl in pairs(player_highlights) do hl.Enabled = v end
        for plr, d in pairs(player_labels) do d.gui.Enabled = v end
    end

    -- ESP Caixas: varre workspace por nome. FILL: ajustar os padrões de nome pros objetos reais do mapa (crates, bônus, etc)
    local box_name_patterns = { "Crate", "Box", "Bonus", "Pickup" }

    local function matches_box(inst)
        for _, pattern in ipairs(box_name_patterns) do
            if string.find(inst.Name, pattern) then return true end
        end
        return false
    end

    local function add_box_esp(inst)
        if box_highlights[inst] then return end
        local hl = Instance.new("Highlight")
        hl.FillColor = Color3.fromRGB(255, 200, 60)
        hl.OutlineColor = Color3.fromRGB(255, 220, 120)
        hl.FillTransparency = 0.6
        hl.Enabled = state.esp_boxes
        hl.Parent = inst
        box_highlights[inst] = hl
    end

    local function scan_boxes()
        for _, inst in ipairs(workspace:GetDescendants()) do
            if (inst:IsA("BasePart") or inst:IsA("Model")) and matches_box(inst) then
                add_box_esp(inst)
            end
        end
    end
    scan_boxes()
    workspace.DescendantAdded:Connect(function(inst)
        if (inst:IsA("BasePart") or inst:IsA("Model")) and matches_box(inst) then
            task.defer(add_box_esp, inst)
        end
    end)
    workspace.DescendantRemoving:Connect(function(inst)
        if box_highlights[inst] then box_highlights[inst] = nil end
    end)

    callbacks.esp_boxes = function(v)
        for inst, hl in pairs(box_highlights) do
            if inst.Parent then hl.Enabled = v end
        end
    end
end
