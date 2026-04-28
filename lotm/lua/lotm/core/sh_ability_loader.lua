--[[--------------------------------------------------------------------
    LOTM ability auto-loader.

    Подхватывает все способности в каноничной структуре:
        lua/lotm/abilities/<ability>/{sh_meta,sv_logic,cl_fx}.lua

    А также (для совместимости) одиночные файлы
        lua/lotm/abilities/example_*.lua  — грузятся как есть.

    Префиксы файлов sh_/sv_/cl_ обрабатываются стандартно
    (см. lotm_init.lua / OKIRO main_system_load для эталона).
----------------------------------------------------------------------]]

LOTM           = LOTM or {}
LOTM.Abilities = LOTM.Abilities or {}

local BASE = "lotm/abilities/"

local function loadByPrefix(full)
    local _, _, prefix = full:find("/(%a%a)_[^/]+$")
    prefix = prefix or ""

    if prefix == "sv" then
        if SERVER then include(full) end

    elseif prefix == "cl" then
        if SERVER then
            AddCSLuaFile(full)
        else
            include(full)
        end

    elseif prefix == "sh" then
        if SERVER then AddCSLuaFile(full) end
        include(full)

    else
        -- legacy: одиночные файлы без префикса грузим как shared
        if SERVER then AddCSLuaFile(full) end
        include(full)
    end
end

-- 1. Подпапки-способности с каноничным разбиением.
local _, dirs = file.Find(BASE .. "*", "LUA")
if dirs then
    table.sort(dirs)
    for _, d in ipairs(dirs) do
        local files = file.Find(BASE .. d .. "/*.lua", "LUA")
        if files then
            table.sort(files)
            for _, f in ipairs(files) do
                loadByPrefix(BASE .. d .. "/" .. f)
            end
        end
    end
end

-- 2. Файлы-одиночки (legacy, для example_fireball.lua / example_slash.lua).
local files = file.Find(BASE .. "*.lua", "LUA")
if files then
    table.sort(files)
    for _, f in ipairs(files) do
        loadByPrefix(BASE .. f)
    end
end
