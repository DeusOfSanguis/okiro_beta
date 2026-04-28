# Okiro Main System (refactored sample)

> Это **образец** того, как должна выглядеть «правильная» структура аддона
> Okiro по гайдам GMod / GLua. Текущий рабочий код всё ещё лежит в
> `okiro_core/_okiro_main_system/` — этот каталог НЕ заменяет его автоматически,
> а служит шаблоном для PR #2 из [`STRUCTURE_FIXES.md`](../../STRUCTURE_FIXES.md).

## Namespace

```lua
OKIRO         = OKIRO or {}
OKIRO.MS      = OKIRO.MS or {}            -- Main System
OKIRO.MS.Defaults  = {}                   -- стартовые stats / class / rang
OKIRO.MS.Shop      = {}                   -- модуль магазина реролл-токенов
OKIRO.MS.Pain      = {}                   -- система боли при низком HP
OKIRO.MS.EntMenu   = {}                   -- админ-спавнер
OKIRO.Format       = OKIRO.Format or {}   -- глобальный форматтер денег / чисел
```

## Точка входа

`lua/autorun/okiro_main_system_load.lua` — единственный файл, который GMod
подхватывает автоматически. Он сам решает, что грузить на сервере, что на
клиенте, и что — на обоих сторонах, по префиксу имени файла:

| Префикс | Где исполняется |
|---|---|
| `sh_…` | сервер + клиент (на сервере вызывается `AddCSLuaFile`) |
| `sv_…` | только сервер |
| `cl_…` | только клиент (на сервере отправляется `AddCSLuaFile`) |

## Структура

```
lua/
├── autorun/
│   └── okiro_main_system_load.lua
└── okiro/main_system/
    ├── core/
    │   ├── sh_config_init.lua    # OKIRO.MS.Defaults.Stats / Class
    │   ├── sh_format.lua         # OKIRO.Format.Count / OKIRO.Format.Money
    │   └── sv_net.lua            # все util.AddNetworkString
    ├── modules/
    │   ├── pain/
    │   │   └── sh_pain.lua       # SetupMove (low-HP pain)
    │   ├── shop/
    │   │   ├── sh_items.lua      # OKIRO.MS.Shop.Items
    │   │   ├── sv_purchase.lua   # net.Receive("OKIRO.MS.Shop.Buy")
    │   │   └── cl_menu.lua       # vgui окно
    │   └── entmenu/
    │       ├── sv_spawn.lua
    │       └── cl_menu.lua
    └── ui/                        # (зарезервировано для будущих vgui панелей)
```

## Как добавить новый модуль

1. Создать папку `lua/okiro/main_system/modules/<feature>/`.
2. Положить туда `sh_<feature>.lua` (конфиг, API), `sv_<feature>.lua`
   (логика), `cl_<feature>.lua` (HUD/VGUI) — по необходимости.
3. Добавить вызов `loadFolder("modules/<feature>/")` в
   `lua/autorun/okiro_main_system_load.lua` в правильном порядке (после
   зависимостей).
4. Все хуки именовать `OKIRO.MS.<Feature>.<Tag>`.
5. Все net-сообщения регистрировать в `core/sv_net.lua`.

## Чек-лист «по канону»

- [x] есть `addon.json`
- [x] нет глобалов вне `OKIRO.*` (кроме deprecated-shim'ов `formatCount` /
      `formatMoney`, которые удалятся в следующем релизе)
- [x] серверная и клиентская логика **физически разделены** в разных файлах
- [x] все хуки получают namespaced имя
- [x] все `util.AddNetworkString` собраны в `core/sv_net.lua`
- [x] кеширование hot-path функций через `local hook_Add = hook.Add`
- [x] нет вторжения в чужие namespace (`lua/sam/`, `lua/darkrp_modules/`)
