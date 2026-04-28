--[[
    Okiro :: Inconnu — общий init.
    Поднимает глобал OInconnu (использовался в client/cl_hooks.lua и server/sv_network.lua).
    Грузится первым благодаря префиксу sh_ (порядок: sh_ → sv_ → cl_).
]]

OInconnu = OInconnu or {}
