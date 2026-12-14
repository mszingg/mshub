-- lua, misc module, client, target: Volleyball Legends (Fusion Hub)
return function(state, callbacks, tabs, set_status, force_toggle_off)
    local Players = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local TeleportService = game:GetService("TeleportService")
    local VirtualUser = game:GetService("VirtualUser")
    local LocalPlayer = Players.LocalPlayer

    local codes_list = {
        "UPDATE_100", "TSH_IS_BACK", "CLANS",
        "CENTURYWOW!", "LUCKYSPIN20!",
        "UPDATE_99", "SEASON_21", "LET_IT_SNOW",
        "UPDATE_98", "KORUTO", "HIGH_NOON",
    }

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

    local function redeem_all()
        local remote = find_knit_remote("CodeService", "Redeem")
        if not remote then
            set_status("CodeService.Redeem não achado")
            force_toggle_off("auto_redeem")
            return
        end

        local ok_count = 0
        for i, code in ipairs(codes_list) do
            set_status(string.format("código %d/%d: %s", i, #codes_list, code))
            local ok, res = pcall(function() return remote:InvokeServer(code) end)
            if ok and res then ok_count = ok_count + 1 end
            task.wait(0.35)
        end

        set_status(string.format("códigos: %d/%d aceitos", ok_count, #codes_list))
        force_toggle_off("auto_redeem")
    end

    callbacks.auto_redeem = function(v)
        if v then task.spawn(redeem_all) end
    end

    task.spawn(function()
        while task.wait(30) do
            if state.anti_afk then
                pcall(function()
                    VirtualUser:CaptureController()
                    VirtualUser:ClickButton1(Vector2.new(0, 0))
                end)
            end
        end
    end)

    callbacks.anti_afk = function(v)
        if v then set_status("anti-afk ligado") end
    end

    callbacks.rejoin_now = function()
        pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
    end

    LocalPlayer.PlayerGui.ChildAdded:Connect(function(child)
        if state.auto_rejoin and child.Name == "ErrorPrompt" then
            task.wait(2)
            callbacks.rejoin_now()
        end
    end)

    callbacks.auto_rejoin = function(v)
        if v then set_status("rejoin automático armado") end
    end
end
