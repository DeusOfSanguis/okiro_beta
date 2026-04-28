# Okiro Beta — Канонизация по правилам GLua / Garry's Mod

> Документ описывает, как привести репозиторий `okiro_beta` к каноничной структуре
> Garry's Mod **коллекции аддонов**, по которой каждая папка верхнего уровня
> является самодостаточным аддоном, готовым к раскладке в `garrysmod/addons/`.
>
> Правила взяты из официальной wiki: <https://wiki.facepunch.com/gmod/>
> и из устоявшихся community-best-practices (sam, ULib, pac3, lotm, mc_quests).

---

## 0. TL;DR

- Каждая папка верхнего уровня — **отдельный аддон**: должна содержать `lua/`,
  опционально `materials/`, `models/`, `sound/`, `resource/`, `entities/`, `weapons/`
  **в корне самой себя**, и `addon.json` в корне.
- В `lua/autorun/` могут лежать только **shared**-файлы (выполняются и на сервере, и на клиенте).
  Серверные → `lua/autorun/server/`, клиентские → `lua/autorun/client/`.
- Никаких глобалов без namespace. Один аддон → один namespace (`OKIRO`, `LOTM`, `OKIRO.UI` и т.д.).
- Файлы внутри namespace-папки — с префиксом `sv_` / `cl_` / `sh_`. Файлы с префиксом
  загружаются загрузчиком модуля **вручную** через `include` / `AddCSLuaFile`
  (а не через autorun, чтобы держать порядок загрузки под контролем).
- В корне репозитория **не должно быть** живой папки `lua/` со своим autorun.
  Глобальный загрузчик мешает GMod-у самому подхватывать аддоны и создаёт
  двойную загрузку. Его место — внутри `okiro_core/_okiro_loader/`.
- `restructure.sh` уже выполнил первый шаг — категоризацию верхнего уровня. Дальше
  чиним внутренности каждого модуля.

---

## 1. Аудит текущего состояния

### 1.1 Что хорошо ✅

| Папка | Что хорошо |
|---|---|
| `lotm/` | Чистая namespace `LOTM`, подпапки `core/`, `ui/`, файлы с `sv_/cl_/sh_`, единая точка входа `autorun/lotm_init.lua`, документированный API. **Берём как эталон.** |
| `okiro_gameplay/_okiro_inconnu` | Уже разбит на `client/`, `server/` внутри namespace-папки `_okiro_inconnu/`. |
| `okiro_gameplay/_okiro_reroll_system` | Иерархия `reroll/cards`, `reroll/magie`, `reroll/ranks`, у каждой `core/` + `ui/`, есть единый `autorun/reroll_loader.lua`. |
| `admin/sam-156` | Эталонная коммерческая структура: `sam/command`, `sam/libs`, `sam/menu/tabs`, `sam/modules`, и `autorun` только грузит `sam/sh_init.lua`. **Не трогаем.** |
| `third_party/`, `workshop/` | Сторонние аддоны. **Не трогаем.** Только проверяем, что у каждого свой `addon.json`/`workshop.txt` (для коллекции из `addons/`). |

### 1.2 Что плохо ❌

#### 1.2.1 Глобалы и namespace

Файл `okiro_core/_okiro_main_system/lua/autorun/sl_config_init.lua`:

```lua
initsl_data2 = { ... }      -- ❌ глобал
initsl_data3 = { ... }      -- ❌ глобал
function formatCount(...)   -- ❌ глобал, конфликтует с другими аддонами
function formatMoney(...)   -- ❌ глобал
ACHAT_SL = { ... }          -- ❌ глобал
```

В одном файле:
- shared-конфиг,
- серверная сетевая логика (`util.AddNetworkString`, `net.Receive`),
- клиентский VGUI (`vgui.Create("DFrame")`),
- админский concommand `open_entmenu`.

Это нарушает все правила:
- файл в `lua/autorun/` запускается и на клиенте, и на сервере → лишняя работа +
  риск exposure серверной логики;
- 4 разные подсистемы в одном файле — невозможно поддерживать;
- глобалы текут в `_G`.

#### 1.2.2 Структура каталогов

Многие модули имеют дикую вложенность вида
`okiro_core/_okiro_main_level/lua/darkrp_modules/levels/...`,
`okiro_core/_okiro_main_system/lua/sam/modules/...`. Это **пересекается с папками**
других аддонов (sam-156 уже владеет `lua/sam/`, DarkRP уже владеет
`lua/darkrp_modules/`). Должно быть: всё, что имеет отношение к Okiro, лежит под
`lua/okiro/...` и не вторгается в чужие namespace.

#### 1.2.3 `lua/autorun/okiro_global_loader.lua` (в корне репо)

Файл лежит в `<root>/lua/autorun/`. Это значит:
- если репо положить в `addons/okiro_beta/`, GMod увидит этот `lua/autorun/` и
  начнёт грузить его как часть аддона `okiro_beta`. **Одновременно**
  GMod будет грузить и каждый дочерний аддон (`okiro_core/_okiro_main_system/lua/autorun/...`).
  Получаем двойной обход и дублированные `include`.
- Логика сканера (`file.Find("okiro_beta/...", "LUA")`) рассчитана на путь,
  которого **в `addons/` не существует** — `LUA` ищет от `garrysmod/addons/<addon>/lua/`
  внутрь, путь `okiro_beta/okiro_core/...` не разрешится.

→ Глобальный лоадер должен либо стать отдельным аддоном `okiro_loader`,
который умеет `file.Find` по `"addons/okiro_*"` (это требует FS-доступа,
которого нет у обычных аддонов), **либо удалиться полностью** — у GMod уже
есть свой механизм загрузки addons, явный лоадер не нужен.

**Решение: удалить `<root>/lua/`. Каждый дочерний аддон сам автономен.**
Порядок загрузки между модулями делать через хуки (`hook.Add("OKIRO.CoreLoaded", ...)`).

#### 1.2.4 Обфусцированный код в репо

`okiro_core/_okiro_main_system/lua/autorun/server/ob.obfuscated.lua` — обфусцированный
файл. Для приватного проекта это терпимо, но:
- его не должно быть в `lua/autorun/server/` без префикса `sv_` и без описания;
- если это неизвестный сторонний код — его место в `third_party/` с README о происхождении;
- если свой — вычистить и переписать.

#### 1.2.5 Префиксы файлов

Внутри `_okiro_main_system/lua/autorun/` файлы называются `sl_config_init.lua`,
`sl_config_classe.lua` — без префикса `sv_/cl_/sh_`. Они оказываются shared
по факту нахождения в `autorun/`, но содержат и серверные, и клиентские блоки
через `if SERVER / if CLIENT`. Каноничный способ: **разнести по файлам и папкам**.

#### 1.2.6 `addon.json` отсутствует

Ни у одного из своих модулей нет `addon.json`. GMod это не требует жёстко
(аддон загрузится и без него), но он критически важен для:
- Workshop-публикации,
- legacy-сервер с `gmpublish`,
- читаемости — какой аддон что делает.

#### 1.2.7 `.gitattributes` / `.gitignore`

Проверить, что игнорируются:
- `*.cache`, `data_static/`, `cfg/server.cfg` (если попадут),
- `*.DS_Store`, `Thumbs.db`,
- обфусцированный артефакт сборки (если он не должен быть в репо).

---

## 2. Каноничная структура одного аддона

```
<addon_name>/
├── addon.json                    # манифест
├── README.md                     # описание модуля
├── lua/
│   ├── autorun/                  # shared автозагрузка (тонкая точка входа)
│   │   ├── <addon>_load.lua      # ЕДИНСТВЕННЫЙ файл здесь
│   │   ├── server/               # серверный autorun (если нужно)
│   │   │   └── <addon>_init_server.lua
│   │   └── client/               # клиентский autorun (если нужно)
│   │       └── <addon>_init_client.lua
│   ├── <addon>/                  # namespace-папка (не autorun!)
│   │   ├── core/
│   │   │   ├── sh_config.lua
│   │   │   ├── sh_api.lua
│   │   │   ├── sv_data.lua
│   │   │   ├── sv_net.lua
│   │   │   ├── cl_net.lua
│   │   │   └── cl_hud.lua
│   │   ├── modules/
│   │   │   └── <feature>/
│   │   │       ├── sh_<feature>.lua
│   │   │       ├── sv_<feature>.lua
│   │   │       └── cl_<feature>.lua
│   │   └── ui/
│   │       ├── cl_menu.lua
│   │       └── vgui/
│   │           └── cl_vgui_<panel>.lua
│   ├── entities/                 # SENT
│   │   └── <ent_class>/
│   │       ├── shared.lua
│   │       ├── init.lua
│   │       └── cl_init.lua
│   ├── weapons/                  # SWEP
│   │   └── <weapon>/
│   │       ├── shared.lua
│   │       ├── init.lua
│   │       └── cl_init.lua
│   └── effects/                  # CEffectData
├── materials/
├── models/
├── sound/
└── resource/
    └── fonts/
```

### 2.1 Шаблон `<addon>_load.lua`

```lua
-- Точка входа: ничего тяжёлого, только маршрутизация include'ов.
-- Префикс файла говорит, где он должен исполниться:
--   sh_*  →  и сервер, и клиент
--   sv_*  →  только сервер
--   cl_*  →  только клиент (и AddCSLuaFile на сервере)

OKIRO = OKIRO or {}
OKIRO.MainSystem = OKIRO.MainSystem or {
    Version  = "1.0.0",
    Loaded   = false,
    _Files   = {},
}

local PATH = "okiro/main_system/"

local function loadFolder(rel)
    local files = file.Find(PATH .. rel .. "*.lua", "LUA")
    table.sort(files)
    for _, f in ipairs(files) do
        local full = PATH .. rel .. f
        local prefix = f:sub(1, 3)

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
        end
    end
end

-- 1. Конфиги первыми (sh_)
loadFolder("core/")
loadFolder("modules/levels/")
loadFolder("modules/portals/")
loadFolder("modules/shop/")
loadFolder("ui/")

OKIRO.MainSystem.Loaded = true
hook.Run("OKIRO.MainSystemLoaded")
```

### 2.2 Шаблон `addon.json`

```json
{
    "title":       "Okiro Main System",
    "type":        "ServerContent",
    "tags":        ["roleplay", "fun"],
    "ignore":      [".git/*", "*.psd", "*.md"],
    "description": "Ядро Okiro Beta. Конфиги, базовый API, общие энтити.\nВерсия: 1.0.0\nЗависимости: _okiro_tlib, glibs"
}
```

`type` — один из: `gamemode`, `map`, `weapon`, `vehicle`, `npc`, `entity`,
`tool`, `effects`, `model`, `ServerContent` (универсально). Workshop-аддоны
используют `workshop.txt` или `.gma` через `gmpublish`.

---

## 3. План работ по своим модулям

> Обозначения: 🟢 готово, 🟡 частично, 🔴 нужно перебрать.

### 3.1 `okiro_core/`

| Модуль | Статус | Что сделать |
|---|---|---|
| `_okiro_main_system` | 🔴 | Полная пересборка (см. §4 — образец). Вынести `sl_config_*` в `lua/okiro/main_system/core/sh_config_*.lua`. Серверный код в `sv_*`, клиентский в `cl_*`. Глобалы → `OKIRO.MainSystem.X`. Удалить `ob.obfuscated.lua` или перенести в `third_party/`. |
| `_okiro_main_level` | 🟡 | Папки `darkrp_modules/levels/` и `plugins/levels/` — это **DarkRP**-namespace. Оставить как есть (DarkRP сам их подхватит), но добавить `addon.json`. Свой код Okiro (если есть) перенести в `lua/okiro/main_level/`. |
| `_okiro_sololeveling_mob` | 🟡 | Проверить namespace, разбить `sv_/cl_/sh_`. Выявить глобалы, которые должны быть `OKIRO.Mobs`. |
| `_okiro_tlib` | 🟡 | Это библиотека утилит — должно быть `lua/okiro/tlib/sh_*.lua` и единый `OKIRO.TLib`. |
| `_okiro_ost` | 🟡 | Чисто аудио, нужен только `sound/` + `lua/autorun/<ost>_load.lua` с регистрацией. |

### 3.2 `okiro_ui/`

| Модуль | Статус | Что сделать |
|---|---|---|
| `_okiro_hud` | 🟡 | Уже есть `lua/hud/client/hud.lua`. Переименовать в `lua/okiro/hud/cl_hud.lua`, добавить `sh_config.lua`. |
| `_okiro_tab` | 🟡 | Уже есть `lua/okiro_scoreboard/{client,sh_config}` — почти канон. Переименовать `okiro_scoreboard` → `okiro/tab`. |
| `_okiro_esc` | 🔴 | `lua/autorun/cl_hooks.lua`, `cl_vgui.lua`, `inf.lua` — клиентские, но лежат в shared `autorun/`. **Перенести в `lua/autorun/client/`** + рефакторинг в `lua/okiro/esc/cl_*.lua`. |
| `_okiro_deathscreen` | 🟡 | Уже разбит на `client/` и `server/`. Префиксы файлов добавить (`cl_deathscreen.lua`, `sv_network.lua`, `sv_playerdeath.lua`). |

### 3.3 `okiro_gameplay/`

| Модуль | Статус | Что сделать |
|---|---|---|
| `_okiro_weapon_selector` | 🟡 | `eliteswephud_loader.lua` + `cl_hud.lua` + `sh_config.lua` — почти канон. Добавить namespace `OKIRO.WeaponSelector`. |
| `_okiro_revive` | 🟡 | Уже разбит на `client/` и `server/`. Добавить префиксы. |
| `_okiro_reroll_system` | 🟢 | Структура отличная. Только добавить `addon.json` и убедиться, что глобалов нет. |
| `_okiro_inconnu` | 🟢 | Тоже почти канон. `addon.json`, и проверить `cl_hooks.lua`/`sv_network.lua`. |

### 3.4 `lotm/` (LOTM = Lord of the Mysteries)

🟢 **Эталон**. Делаем минимум:
- добавить `addon.json`,
- разнести fallback-`include` старых `cl_hitbox.lua`/`cl_abilities.lua`/`cl_keybinds.lua` в `lua/autorun/client/` (сейчас они грузятся вручную из `lotm_init.lua`, что нормально, но если хочется убрать из init — autorun-папки тоже подойдут),
- описать API в `lotm/API.md`.

### 3.5 `admin/`

| Модуль | Статус | Что сделать |
|---|---|---|
| `sam-156` | 🟢 | Не трогать. Платный аддон, обновляется как whole. |
| `awarn3` | 🟢 | Не трогать. |
| `improved_admin_system` | 🟢 | Не трогать. |

### 3.6 `third_party/`, `workshop/`

🟢 **Не трогать вообще.** Это сторонние пакеты. Если хочется аккуратности —
у каждого должен лежать `WORKSHOP_ID.txt` или ссылка на источник в README,
чтобы было понятно, откуда обновлять.

---

## 4. Образец: `_okiro_main_system` после рефакторинга

Будет создано в этой ветке как пример, чтобы было что копировать остальные модули.

Целевая структура:

```
okiro_core/_okiro_main_system/
├── addon.json
├── README.md
├── lua/
│   ├── autorun/
│   │   └── okiro_main_system_load.lua          # точка входа
│   ├── okiro/
│   │   └── main_system/
│   │       ├── core/
│   │       │   ├── sh_config_init.lua          # initsl_data2/3 → OKIRO.MS.Defaults.*
│   │       │   ├── sh_config_classe.lua
│   │       │   ├── sh_config_inventaire.lua
│   │       │   ├── sh_config_magie.lua
│   │       │   ├── sh_config_portail.lua
│   │       │   ├── sh_config_rang.lua
│   │       │   ├── sh_config_skills.lua
│   │       │   ├── sh_config_val.lua
│   │       │   ├── sh_format.lua               # formatCount/formatMoney → OKIRO.Format.*
│   │       │   ├── sv_data.lua                 # data.lua
│   │       │   ├── sv_functions.lua
│   │       │   ├── sv_modifiers.lua
│   │       │   ├── sv_net.lua                  # все util.AddNetworkString
│   │       │   └── cl_net.lua                  # все net.Receive на клиенте
│   │       ├── modules/
│   │       │   ├── pain/
│   │       │   │   └── sh_pain.lua             # SetupMove SDA:PainSysteme
│   │       │   ├── shop/
│   │       │   │   ├── sh_items.lua            # ACHAT_SL
│   │       │   │   ├── sv_purchase.lua         # net.Receive("CheckPurchase")
│   │       │   │   └── cl_menu.lua             # vgui DFrame магазина
│   │       │   ├── parry/
│   │       │   │   ├── sh_parry.lua            # mad_parry_system.lua, shared часть
│   │       │   │   └── sv_parry.lua            # серверная часть
│   │       │   ├── portal/
│   │       │   │   └── sv_portal.lua           # portail.lua
│   │       │   └── entmenu/
│   │       │       ├── sh_net.lua              # AddNetworkString("SpawnSelectedEntity")
│   │       │       ├── sv_spawn.lua
│   │       │       └── cl_menu.lua             # CreateEntMenu
│   │       └── ui/
│   │           └── cl_charactercreator.lua
│   ├── effects/                                # как было — GMod ожидает здесь
│   ├── entities/                               # как было
│   └── weapons/                                # как было
├── materials/                                  # без изменений
└── resource/                                   # без изменений
```

### 4.1 `lua/autorun/okiro_main_system_load.lua`

См. §2.1 — стандартный шаблон, адаптированный под этот модуль.

### 4.2 Пример рефакторинга `sh_config_init.lua`

**Было:**
```lua
initsl_data2 = { pts = 0, ... }
function formatCount(amount) ... end
ACHAT_SL = { ... }
```

**Станет:**
```lua
-- lua/okiro/main_system/core/sh_config_init.lua
OKIRO            = OKIRO or {}
OKIRO.MS         = OKIRO.MS or {}
OKIRO.MS.Defaults = {
    Stats = {
        pts          = 0,
        rerollstats  = 0,
        force        = 1,
        agilite      = 1,
        sens         = 1,
        vitalite     = 1,
        intelligence = 1,
    },
    Class = {
        classe = 1,
        magie  = 1,
        rang   = 1,
    },
}
```

И отдельно `sh_format.lua`:
```lua
OKIRO        = OKIRO or {}
OKIRO.Format = OKIRO.Format or {}

function OKIRO.Format.Count(amount) ... end
function OKIRO.Format.Money(amount) ... end

-- Backwards-compat (deprecated, удалить через релиз):
formatCount = OKIRO.Format.Count
formatMoney = OKIRO.Format.Money
```

### 4.3 Пример рефакторинга `mad_parry_system.lua`

Файл должен разделиться:
- `lua/okiro/main_system/modules/parry/sh_parry.lua` — shared конфиги, утилиты,
- `lua/okiro/main_system/modules/parry/sv_parry.lua` — `net.Receive`, физика.

В коде заменить глобал `MAD_PARRY` (если есть) на `OKIRO.MS.Parry`.

---

## 5. Каноничные правила GLua, которые применяем

1. **Один файл — одна ответственность.** Конфиг + сетевая логика + VGUI в одном
   файле — нет. Разделить.
2. **Префикс файла = scope**:
   - `sv_…` — `include` только если `SERVER`.
   - `cl_…` — `AddCSLuaFile` на сервере, `include` на клиенте.
   - `sh_…` — оба: `AddCSLuaFile` + `include`.
3. **Никаких неявных глобалов.** Всё, что не локальная переменная — должно
   принадлежать namespace аддона (`OKIRO.X.Y`).
4. **`local`-кеширование часто используемых функций** на верхнем уровне файла:
   ```lua
   local hook_Add  = hook.Add
   local IsValid   = IsValid
   local CurTime   = CurTime
   ```
   Это ускоряет hot paths (как сделано в `sl_config_init.lua` — это правильно).
5. **Имена хуков уникальны:** `hook.Add("PlayerSay", "OKIRO.MS.OpenShop", ...)`.
   Имя должно содержать namespace — иначе при перезагрузке аддона хуки задвоятся.
6. **`net.Start`/`net.Send` всегда в паре с `util.AddNetworkString`** на сервере,
   и `util.AddNetworkString` должен быть в `sv_net.lua`, который грузится **до**
   `net.Receive`. Поэтому порядок: сначала `core/sv_net.lua`, потом модули.
7. **`AddCSLuaFile` без аргумента** в шапке только в `lua/autorun/<x>.lua` —
   шлёт сам себя клиенту. В остальных файлах — с аргументом-путём.
8. **`hook.Add("Initialize", ...)` ≠ `hook.Add("InitPostEntity", ...)`**.
   `Initialize` — всё ещё нет карты и игроков. Загрузку контента делать в
   `InitPostEntity` или в moment-of-need.
9. **Энтити**: класс = имя папки. `entities/foo/{shared,init,cl_init}.lua` —
   `shared` грузится первым с обеих сторон.
10. **Запрещено** `include` файлов из других аддонов напрямую — это создаёт
    жёсткую связность. Использовать `OKIRO.X.API` через `hook` или явный
    `OKIRO.MS:GetSomething()`.
11. **`util.AddNetworkString`** только на сервере, и желательно один раз
    при старте, а не в обработчике.
12. **Никогда не используем `_G[...]`** для динамической диспетчеризации, если
    можно сделать таблицей (`OKIRO.MS.Handlers[key]`).

---

## 6. Что делать с корневым `<root>/lua/autorun/`

Удалить. Сценарий:

```bash
# В этой ветке
git rm -r lua/
git commit -m "remove root-level autorun loader, every addon is self-contained"
```

Если хочется сохранить идею центрального лоадера (например, для подсчёта
загруженных модулей), сделать новый аддон **`okiro_core/_okiro_loader/`**,
который только слушает хуки `OKIRO.*Loaded` и печатает сводку.

---

## 7. Чек-лист для каждого нашего модуля

При переборке любого `_okiro_*`:

- [ ] есть `addon.json` в корне модуля
- [ ] есть `README.md` с описанием namespace и публичного API
- [ ] всё содержимое namespace лежит в `lua/okiro/<module>/`, **не** в `lua/<module>/`
- [ ] в `lua/autorun/` ровно один файл — `<module>_load.lua`
- [ ] серверные хуки/net-receive в `sv_*.lua`, клиентские VGUI в `cl_*.lua`
- [ ] нет глобалов вне `OKIRO.*`
- [ ] все `hook.Add` имеют namespaced имя (`OKIRO.MS.X`)
- [ ] все `util.AddNetworkString` собраны в одном файле `sv_net.lua`
- [ ] кеширование `local hook_Add = hook.Add` где это hot path
- [ ] нет обфусцированного кода в репо (или он явно в `third_party/`)
- [ ] нет вторжения в чужие namespace (`lua/sam/`, `lua/darkrp_modules/`,
  `lua/pac3/` и т.д.) — DarkRP-плагины оставлять только внутри модуля,
  у которого это его задача

---

## 8. Этапы внедрения

1. **PR #1 — этот документ + образцы** *(текущий)*. Не двигаем продакшен-код,
   готовим `_okiro_main_system_REFACTORED/` как референс рядом.
2. **PR #2** — `_okiro_main_system` переехал в новую структуру, старая папка
   удалена. Прогон сервера, проверка консоли на ошибки.
3. **PR #3** — `okiro_ui/*` (по одному модулю на коммит).
4. **PR #4** — `okiro_gameplay/*`.
5. **PR #5** — `lotm/` (только косметика и `addon.json`).
6. **PR #6** — удаление `<root>/lua/`, добавление `okiro_loader` (опционально).

Каждый PR — изолированный, ревьюимый, легко откатить.

---

## 9. Полезные ссылки

- Wiki Garry's Mod: <https://wiki.facepunch.com/gmod/>
- Файловая модель: <https://wiki.facepunch.com/gmod/File_Search_Paths>
- `AddCSLuaFile`: <https://wiki.facepunch.com/gmod/Global.AddCSLuaFile>
- `addon.json`: <https://wiki.facepunch.com/gmod/Workshop_Addon_Creation#addonjson>
- Хуки: <https://wiki.facepunch.com/gmod/GM_Hooks>
- Net library: <https://wiki.facepunch.com/gmod/net>
- ULib code style (исторический эталон): <https://github.com/TeamUlysses/ulib>
