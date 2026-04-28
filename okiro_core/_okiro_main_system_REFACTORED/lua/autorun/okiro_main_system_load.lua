--[[--------------------------------------------------------------------
    Okiro Main System — точка входа.

    Этот файл — ЕДИНСТВЕННОЕ, что GMod подхватывает автоматически.
    Дальше всё разруливается вручную, чтобы порядок загрузки и
    side/scope каждого файла были явно под контролем.

    Префикс имени файла определяет, где он исполнится:
        sh_*  → и сервер, и клиент   (на сервере + AddCSLuaFile)
        sv_*  → только сервер
        cl_*  → только клиент         (на сервере  AddCSLuaFile, на клиенте  include)
----------------------------------------------------------------------]]

OKIRO         = OKIRO or {}
OKIRO.MS      = OKIRO.MS or {
    Version = "1.0.0",
    Loaded  = false,
}

local PATH = "okiro/main_system/"

----------------------------------------------------------------------
-- Утилита: загрузка одной папки по правилам префиксов.
----------------------------------------------------------------------
local file_Find = file.Find
local table_sort = table.sort

local function loadFolder(rel)
    local files = file_Find(PATH .. rel .. "*.lua", "LUA")
    if not files then return end

    table_sort(files) -- детерминированный порядок

    for _, f in ipairs(files) do
        local full   = PATH .. rel .. f
        local prefix = string.sub(f, 1, 3)

        if prefix == "sv_" then
            if SERVER then include(full) end

        elseif prefix == "cl_" then
            if SERVER then
                AddCSLuaFile(full)
            else
                include(full)
            end

        elseif prefix == "sh_" then
            if SERVER then AddCSLuaFile(full) end
            include(full)
        else
            -- Файлы без префикса игнорируем намеренно — это либо помусоренный
            -- ассет, либо забытый режим. Лог поможет это поймать.
            if SERVER then
                print(("[OKIRO.MS] [warn] '%s' без префикса sv_/cl_/sh_, пропущен"):format(full))
            end
        end
    end
end

----------------------------------------------------------------------
-- Порядок загрузки.
-- 1) core (конфиги первыми, чтобы модули могли их читать),
-- 2) net-сообщения регистрируем,
-- 3) модули,
-- 4) UI поверх всего.
----------------------------------------------------------------------
loadFolder("core/")
loadFolder("modules/pain/")
loadFolder("modules/shop/")
loadFolder("modules/entmenu/")
loadFolder("ui/")

OKIRO.MS.Loaded = true
hook.Run("OKIRO.MS.Loaded")

if SERVER then
    print(("[OKIRO.MS] ✓ загружен (v%s)"):format(OKIRO.MS.Version))
end
