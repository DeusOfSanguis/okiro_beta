# _okiro_loader

Базовый загрузчик и общий runtime для всех аддонов **okiro_***.

Этот аддон обязан грузиться **первым** среди всех okiro-аддонов. GMod
выбирает порядок аддонов внутри `garrysmod/addons/` в алфавитном порядке
имени папки, поэтому аддон специально называется `_okiro_loader` —
символ `_` идёт до букв, и папка попадает в начало.

## Что даёт

```lua
OKIRO              -- глобальный namespace
OKIRO.Loader       -- сам лоадер
OKIRO.LoadFolder   -- общий хелпер: грузит все *.lua в папке по префиксам
OKIRO.RegisterMount(name, version)  -- модуль регистрирует факт загрузки
```

### Префиксы файлов

`OKIRO.LoadFolder(path)` сканирует папку `path` (относительно `lua/`)
и для каждого `*.lua` смотрит первые 3 символа имени:

| Префикс | Сторона                                        |
|---------|------------------------------------------------|
| `sh_`   | shared — `AddCSLuaFile` + `include`             |
| `sv_`   | server — `include`, только если `SERVER`        |
| `cl_`   | client — `AddCSLuaFile` на сервере, иначе `include` |

Файл без префикса пропускается с предупреждением в консоль.

### Хуки

| Хук                       | Когда                                                |
|---------------------------|------------------------------------------------------|
| `OKIRO.LoaderReady`       | загрузчик инициализирован, можно регистрироваться    |
| `OKIRO.ModuleMounted`     | вызывается с `(name, version)` после `RegisterMount` |
| `OKIRO.AllLoaded`         | в `InitPostEntity`, когда GMod закончил инициализацию|

### Типичный `<addon>_load.lua`

```lua
-- okiro_core/_okiro_main_system/lua/autorun/okiro_main_system_load.lua

OKIRO    = OKIRO or {}
OKIRO.MS = OKIRO.MS or { Version = "1.0.0" }

local PATH = "okiro/main_system/"

-- Если лоадер уже подмонтировался — используем его API.
-- Если лоадера ещё нет (порядок загрузки сорвался) — есть fallback ниже.
local loadFolder = OKIRO.LoadFolder or function(rel)
    local files = file.Find(rel .. "*.lua", "LUA")
    if not files then return end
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

loadFolder(PATH .. "core/")
loadFolder(PATH .. "modules/pain/")
loadFolder(PATH .. "modules/shop/")
loadFolder(PATH .. "modules/entmenu/")

if OKIRO.RegisterMount then
    OKIRO.RegisterMount("main_system", OKIRO.MS.Version)
end
```

## Зачем это нужно

GMod **сам** автоматически грузит каждый аддон в `addons/` независимо
друг от друга. Стороннему лоадеру не дотянуться до файлов чужих
аддонов из-за изоляции файловой системы (`"LUA"` searchpath
объединяет аддоны, но `file.Find("addons/...", ...)` не работает).
Поэтому реальная задача общего лоадера — **не** грузить за всех, а:

1. Дать единый API `OKIRO.LoadFolder` (чтобы каждый модуль не копировал
   логику разбора префиксов).
2. Считать загруженные модули и их версии (диагностика на сервере).
3. Дать единые хуки `OKIRO.AllLoaded` и `OKIRO.ModuleMounted`.
