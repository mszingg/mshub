-- lua, misc module, client, target: Volleyball Legends (Fusion Hub)
-- confirmado no dump: ReplicatedStorage...knit.Services.CodeService.RF.Redeem
-- FILL: só falta a lista de códigos ativos (codes_list abaixo).
return function(state, callbacks, tabs, set_misc_status, force_toggle_off)
    local ReplicatedStorage = game:GetService("ReplicatedStorage")

    local codes_list = {
        -- "FILL: CODE1",
        -- "FILL: CODE2",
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
            set_misc_status("CodeService.RF.Redeem não encontrado (jogo atualizou?)")
            force_toggle_off("auto_redeem")
            return
        end

        local ok_count, total = 0, #codes_list
        if total == 0 then
            set_misc_status("lista de códigos vazia, preenche codes_list")
            force_toggle_off("auto_redeem")
            return
        end

        for i, code in ipairs(codes_list) do
            set_misc_status(string.format("resgatando %d/%d: %s", i, total, code))
            local ok, result = pcall(function() return remote:InvokeServer(code) end)
            if ok and result then ok_count = ok_count + 1 end
            task.wait(0.4)
        end

        set_misc_status(string.format("concluído: %d/%d resgatados", ok_count, total))
        force_toggle_off("auto_redeem")
    end

    callbacks.auto_redeem = function(v)
        if v then
            task.spawn(redeem_all)
        end
    end
end
