--[[--------------------------------------------------------------------
    OKIRO.Loader — общий API загрузки и реестр модулей.
    Загружается ровно один раз через _okiro_loader/lua/autorun.
----------------------------------------------------------------------]]

OKIRO        = OKIRO or {}
OKIRO.Loader = OKIRO.Loader or {
    Version  = "1.0.0",
    Mounted  = {},   -- { [name] = version }
    Order    = {},   -- порядок монтирования, чтобы печатать стабильно
}

local file_Find  = file.Find
local table_sort = table.sort

----------------------------------------------------------------------
-- OKIRO.LoadFolder(rel)
--   Грузит все *.lua в папке `rel` (путь от lua/, с завершающим
--   слешем — например "okiro/main_system/core/").
--
--   Порядок важен: сначала sh_*, потом sv_*, потом cl_*.
--   Так клиентский / серверный код видит уже инициализированный
--   shared-конфиг. Внутри одной категории сортировка алфавитная.
----------------------------------------------------------------------
local PREFIX_ORDER = { sh_ = 1, sv_ = 2, cl_ = 3 }

function OKIRO.LoadFolder(rel)
    if not rel or rel == "" then return end

    if string.sub(rel, -1) ~= "/" then rel = rel .. "/" end

    local files = file_Find(rel .. "*.lua", "LUA")
    if not files or #files == 0 then return end

    table_sort(files, function(a, b)
        local pa = PREFIX_ORDER[string.sub(a, 1, 3)] or 99
        local pb = PREFIX_ORDER[string.sub(b, 1, 3)] or 99
        if pa ~= pb then return pa < pb end
        return a < b
    end)

    for _, f in ipairs(files) do
        local full   = rel .. f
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
            if SERVER then
                MsgC(Color(255, 200, 0),
                    ("[OKIRO.Loader] [warn] '%s' без префикса sv_/cl_/sh_, пропущен\n"):format(full))
            end
        end
    end
end

----------------------------------------------------------------------
-- OKIRO.LoadFolders({ "okiro/x/core/", "okiro/x/modules/y/", ... })
--   Удобный вариант для последовательной загрузки нескольких папок.
----------------------------------------------------------------------
function OKIRO.LoadFolders(list)
    for _, p in ipairs(list) do OKIRO.LoadFolder(p) end
end

----------------------------------------------------------------------
-- OKIRO.RegisterMount(name, version)
--   Аддон сообщает, что он подгружен. Вызывает хук OKIRO.ModuleMounted.
----------------------------------------------------------------------
function OKIRO.RegisterMount(name, version)
    if not name then return end
    version = version or "?"

    if OKIRO.Loader.Mounted[name] then
        -- двойной mount — это либо ошибка порядка, либо двойная загрузка
        if SERVER then
            MsgC(Color(255, 200, 0),
                ("[OKIRO.Loader] [warn] двойной mount модуля '%s'\n"):format(name))
        end
        return
    end

    OKIRO.Loader.Mounted[name] = version
    table.insert(OKIRO.Loader.Order, name)

    hook.Run("OKIRO.ModuleMounted", name, version)
end

----------------------------------------------------------------------
-- OKIRO.Loader:PrintSummary()
----------------------------------------------------------------------
function OKIRO.Loader:PrintSummary()
    local count = #self.Order
    MsgC(Color(120, 220, 255), "\n[OKIRO.Loader] ====================================\n")
    MsgC(Color(120, 220, 255), ("[OKIRO.Loader] загружено модулей okiro: %d\n"):format(count))
    MsgC(Color(120, 220, 255), "[OKIRO.Loader] ====================================\n")
    for _, name in ipairs(self.Order) do
        MsgC(Color(180, 220, 255),
            ("  ✓ %-22s v%s\n"):format(name, self.Mounted[name]))
    end
    MsgC(Color(120, 220, 255), "[OKIRO.Loader] ====================================\n\n")
end

----------------------------------------------------------------------
-- OKIRO.Loader:Has(name)
----------------------------------------------------------------------
function OKIRO.Loader:Has(name)
    return self.Mounted[name] ~= nil
end

if SERVER then
    print(("[OKIRO.Loader] ready (v%s)"):format(OKIRO.Loader.Version))
end
