-- Fusion · leitor de GUI: abra a tela de escolha de time/posicao e execute.
-- Espera 5 s, le tudo que esta visivel na tela (botoes e textos curtos), copia e salva em fusion_gui.txt
local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local pg = LP:WaitForChild("PlayerGui")
print("[FUSION] lendo a tela em 5 s... deixe a escolha de time aberta")
task.wait(5)

local function shown(d, root)
    local cur = d
    while cur and cur ~= root.Parent do
        if cur:IsA("GuiObject") and not cur.Visible then return false end
        if cur:IsA("ScreenGui") and not cur.Enabled then return false end
        cur = cur.Parent
    end
    return true
end

local out = { "FUSION GUI | jogador=" .. LP.Name }
for _, sg in ipairs(pg:GetChildren()) do
    if sg:IsA("ScreenGui") and sg.Enabled and sg.Name ~= "FusionLoader" and sg.Name ~= "FusionHub" then
        out[#out + 1] = "## " .. sg.Name
        for _, d in ipairs(sg:GetDescendants()) do
            local isBtn = d:IsA("GuiButton")
            local isTxt = d:IsA("TextLabel") and d.Text ~= "" and #d.Text <= 40
            local isImg = d:IsA("ImageLabel") and d.Image ~= ""
            if (isBtn or isTxt or isImg) and shown(d, sg) and d.AbsoluteSize.X > 4 then
                local path = string.gsub(d:GetFullName(), "^Players%.[^.]+%.PlayerGui%.", "")
                local t = ""
                if isTxt or d:IsA("TextButton") then t = d.Text end
                if isImg then t = string.sub(d.Image, 1, 40) end
                out[#out + 1] = string.format("%s %s '%s' %dx%d@%d,%d", d.ClassName, path, t,
                    d.AbsoluteSize.X, d.AbsoluteSize.Y, d.AbsolutePosition.X, d.AbsolutePosition.Y)
            end
        end
    end
end
local txt = table.concat(out, "\n")
pcall(function() if writefile then writefile("fusion_gui.txt", txt) end end)
local short = string.sub(txt, 1, 19000)
pcall(function() if setclipboard then setclipboard(short) end end)
print("[FUSION] GUI lida: " .. #out .. " itens, " .. #txt .. " chars (copiado; arquivo fusion_gui.txt)")
