# GLua / GMod — рабочие правила Okiro Beta

Короткая шпаргалка для тех, кто пишет код в этот репозиторий. Расширенный
разбор и мотивация — в `STRUCTURE_FIXES.md`.

## 1. Файлы и автозагрузка

- `lua/autorun/<file>.lua` — выполняется и на сервере, и на клиенте.
- `lua/autorun/server/<file>.lua` — только на сервере.
- `lua/autorun/client/<file>.lua` — только на клиенте.
- В одной папке аддона у нас в `lua/autorun/` лежит **ровно один файл** —
  точка входа `<addon>_load.lua`. Всё остальное он подгружает сам.

## 2. Префиксы файлов

В рабочих папках namespace (`lua/okiro/<addon>/...`):

| Префикс | Что делает loader                                |
|---------|--------------------------------------------------|
| `sh_`   | `AddCSLuaFile` + `include` — обе стороны          |
| `sv_`   | `include`, только если `SERVER`                  |
| `cl_`   | На сервере `AddCSLuaFile`, на клиенте `include`   |
| (нет)   | warning, файл пропущен                            |

## 3. Namespacing

```lua
OKIRO         = OKIRO or {}
OKIRO.MS      = OKIRO.MS or {}            -- свой sub-namespace
OKIRO.MS.Shop = OKIRO.MS.Shop or {}
```

Никогда не пишем `MyVar = ...` без `local`.

## 4. Хуки

```lua
hook.Add("PlayerSpawn", "OKIRO.MS.Shop.OnSpawn", function(ply) ... end)
```

Имя хука = `<NAMESPACE>.<Subsystem>.<Tag>`. Это позволяет:
- безопасно перезагружать аддон (`hook.Remove`),
- не конфликтовать со сторонними аддонами,
- грепать по логам.

## 5. Net-сообщения

- Все `util.AddNetworkString` — **в одном файле** `core/sv_net.lua`.
- Имена каналов — namespaced: `"OKIRO.MS.Shop.Buy"`.
- На клиенте `net.Receive("...", function(len) ... end)` — без `ply`.
- На сервере `net.Receive("...", function(len, ply) ... end)`.

## 6. Сущности и оружие

- Класс энтити = имя папки в `lua/entities/<class>/`.
- Файлы внутри: `shared.lua`, `init.lua`, `cl_init.lua`. `shared.lua`
  грузится первым с обеих сторон.
- Если нужны общие хелперы — выноси их в `lua/okiro/<addon>/core/sh_<tag>.lua`,
  а не в shared.lua энтити (его читает только GMod).

## 7. Производительность

В hot-path (хуки на каждый кадр / SetupMove / Think):

```lua
local hook_Add  = hook.Add
local IsValid   = IsValid
local CurTime   = CurTime
```

Кешируй часто вызываемые функции в локалях наверху файла.

## 8. Локализация

- Французские строки в текущем коде (LOTM/main_system) — наследие. Новый код
  пишем на русском или английском, а тексты для UI выносим в
  `lua/okiro/<addon>/core/sh_lang.lua`:

```lua
OKIRO.MS.Lang = OKIRO.MS.Lang or {}
OKIRO.MS.Lang.ru = { shop_title = "Магазин", ... }
OKIRO.MS.Lang.en = { shop_title = "Shop",    ... }
```

## 9. Чего НЕ делать

- ❌ `MyTable = {}` без `local` и без namespace.
- ❌ `vgui.Create(...)` в `lua/autorun/<file>.lua` без `if CLIENT then`.
- ❌ `util.AddNetworkString` в обработчике `net.Receive`.
- ❌ `include("../something")` — относительные пути в GLua не работают.
- ❌ `file.Read` без указания `"GAME"`/`"LUA"`/`"DATA"`.
- ❌ Класть свой код в `lua/sam/`, `lua/darkrp_modules/`, `lua/pac3/` —
   это namespace других аддонов.
- ❌ Класть обфусцированный код в `lua/autorun/server/` под видом обычного
   серверного скрипта.

## 10. Как добавить новый модуль

1. Скопируй `_template/` под нужным именем.
2. Замени `Template`/`template` на свой namespace.
3. Опиши API в `README.md`, манифест в `addon.json`.
4. Регистрируй net-каналы в `core/sv_net.lua`.
5. Логику клади в `lua/okiro/<name>/modules/<feature>/`.
6. Открой PR — один аддон = один PR.

## 11. Ссылки

- <https://wiki.facepunch.com/gmod/> — главная wiki.
- <https://wiki.facepunch.com/gmod/Beginner_Tutorial_Intro> — базовый онбординг.
- <https://wiki.facepunch.com/gmod/States> — что такое SERVER / CLIENT / shared.
- <https://wiki.facepunch.com/gmod/Workshop_Addon_Creation> — `addon.json`.
- <https://wiki.facepunch.com/gmod/net> — сетевая библиотека.
- <https://wiki.facepunch.com/gmod/Hooks> — система хуков.
