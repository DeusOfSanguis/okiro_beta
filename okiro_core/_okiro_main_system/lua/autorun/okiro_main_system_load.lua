--[[--------------------------------------------------------------------
    Okiro Main System — точка входа.

    Это ЕДИНСТВЕННЫЙ файл в lua/autorun/ этого аддона. Дальше всю работу
    делает OKIRO.LoadFolder из _okiro_loader: разводит файлы по
    префиксам (sh_/sv_/cl_) и грузит их в правильной последовательности.

    Если по какой-то причине _okiro_loader не успел подняться раньше
    (нештатный порядок аддонов в addons/), используется fallback с той
    же логикой — иначе модуль просто не загрузится.
----------------------------------------------------------------------]]

OKIRO    = OKIRO or {}
OKIRO.MS = OKIRO.MS or { Version = "1.0.0", Loaded = false }

----------------------------------------------------------------------
-- Fallback на случай отсутствия _okiro_loader.
-- Соблюдает тот же порядок, что и OKIRO.LoadFolder: sh_ → sv_ → cl_.
----------------------------------------------------------------------
local loadFolder = OKIRO.LoadFolder or function(rel)
    if string.sub(rel, -1) ~= "/" then rel = rel .. "/" end
    local files = file.Find(rel .. "*.lua", "LUA")
    if not files then return end
    local order = { sh_ = 1, sv_ = 2, cl_ = 3 }
    table.sort(files, function(a, b)
        local pa = order[string.sub(a, 1, 3)] or 99
        local pb = order[string.sub(b, 1, 3)] or 99
        if pa ~= pb then return pa < pb end
        return a < b
    end)
    for _, f in ipairs(files) do
        local full   = rel .. f
        local prefix = string.sub(f, 1, 3)
        if prefix == "sv_" then
            if SERVER then include(full) end
        elseif prefix == "cl_" then
            if SERVER then AddCSLuaFile(full) else include(full) end
        elseif prefix == "sh_" then
            if SERVER then AddCSLuaFile(full) end
            include(full)
        end
    end
end

local PATH = "okiro/main_system/"

----------------------------------------------------------------------
-- Порядок загрузки.
--
-- 1) config/   — все sl_config_* (shared, чистые таблицы данных)
-- 2) legacy_server / legacy_client — историческая логика, временно как есть.
--    Каждый файл получил префикс sv_/cl_ и поэтому правильно расщепляется.
-- 3) modules/  — новые модули (parry, в перспективе shop/pain/entmenu).
----------------------------------------------------------------------
loadFolder(PATH .. "config/")
loadFolder(PATH .. "legacy_server/")
loadFolder(PATH .. "legacy_client/")
loadFolder(PATH .. "modules/parry/")

OKIRO.MS.Loaded = true

if OKIRO.RegisterMount then
    OKIRO.RegisterMount("main_system", OKIRO.MS.Version)
end

if SERVER then
    print(("[OKIRO.MS] ✓ загружен (v%s)"):format(OKIRO.MS.Version))
end
