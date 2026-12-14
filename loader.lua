-- lua, entrypoint, client, target: Volleyball Legends (Fusion Hub)
local BASE = "https://raw.githubusercontent.com/mszingg/mshub/main"

local state, callbacks, tabs, set_misc_status, force_toggle_off = loadstring(game:HttpGet(BASE .. "/interface.lua"))()

loadstring(game:HttpGet(BASE .. "/esp.lua"))()(state, callbacks, tabs)
loadstring(game:HttpGet(BASE .. "/combat.lua"))()(state, callbacks, tabs)
loadstring(game:HttpGet(BASE .. "/spins.lua"))()(state, callbacks, tabs)
loadstring(game:HttpGet(BASE .. "/misc.lua"))()(state, callbacks, tabs, set_misc_status, force_toggle_off)
