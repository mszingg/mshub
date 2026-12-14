-- lua, entrypoint, client, target: Volleyball Legends (Fusion Hub)
-- FILL: trocar os URLs pelo raw do seu host (github raw, pastebin raw, etc)
local BASE = "FILL: https://seu-host/raw"

local state, callbacks, tabs, set_misc_status, force_toggle_off = loadstring(game:HttpGet(BASE .. "/interface.lua"))()

loadstring(game:HttpGet(BASE .. "/esp.lua"))()(state, callbacks, tabs)
loadstring(game:HttpGet(BASE .. "/combat.lua"))()(state, callbacks, tabs)
loadstring(game:HttpGet(BASE .. "/spins.lua"))()(state, callbacks, tabs)
loadstring(game:HttpGet(BASE .. "/misc.lua"))()(state, callbacks, tabs, set_misc_status, force_toggle_off)
