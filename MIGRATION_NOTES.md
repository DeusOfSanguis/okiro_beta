# Миграция структуры на канон GMod/GLua

Документ описывает ровно эту PR-миграцию: каждый окировский аддон приведён
к стандартной GMod/GLua-структуре, добавлен общий загрузчик `_okiro_loader`,
сломанный корневой `lua/autorun/okiro_global_loader.lua` удалён.

> Что **не** трогали этой PR: `lotm/`, `admin/`, `third_party/`, `workshop/`.

## Принципы

### 1. Один аддон — одна точка входа

Каждый аддон имеет ровно один файл `lua/autorun/<addon>_load.lua`.
Этот файл:

- зовёт `OKIRO.LoadFolder("okiro/<addon>/...")` если основной загрузчик уже примонтирован;
- иначе работает по локальному fallback (та же логика, но без реестра).

Старые «лоадеры» с россыпью `include` / `AddCSLuaFile` удалены — теперь
содержимое `lua/okiro/<addon>/` определяется по именам файлов.

### 2. Префиксы файлов

В одной папке `lua/okiro/<addon>/`:

| Префикс | Где исполняется             | AddCSLuaFile? |
| ------- | --------------------------- | ------------- |
| `sh_*`  | сервер **и** клиент         | да            |
| `sv_*`  | только сервер               | нет           |
| `cl_*`  | только клиент               | да            |

**Порядок загрузки** внутри одной папки: `sh_*` → `sv_*` → `cl_*`,
далее по алфавиту. Это критично: конфиги (`sh_config`) обязаны загружаться
раньше клиентских хуков, иначе UI упадёт на nil-полях.

> Подводный камень: голый `table.sort(files)` ломает порядок —
> алфавит ставит `cl_hooks` раньше `sh_config`. У нас прописан
> отдельный компаратор «сначала по префиксу, потом по алфавиту»
> и в `OKIRO.LoadFolder`, и в каждом fallback-лоадере точки входа.

### 3. Никаких `addon.json`

Серверные данные (модели, текстуры) лежат отдельно и не находятся в этом
репо. Поэтому никаких манифестов в этой PR не добавляется.

## Что в этой PR

### Новое: `okiro_core/_okiro_loader`

- `lua/autorun/okiro_loader_load.lua` — поднимает глобал `OKIRO`,
  вызывает `OKIRO.LoaderReady`, после `InitPostEntity` — `OKIRO.AllLoaded`.
- `lua/okiro/loader/sh_loader.lua` — публичный API:
  - `OKIRO.LoadFolder(rel)` — загрузить одну папку с правильным порядком префиксов;
  - `OKIRO.LoadFolders(list)` — несколько папок подряд;
  - `OKIRO.RegisterMount(name, version)` — регистрация модуля в реестре + `hook.Run("OKIRO.ModuleMounted", ...)`;
  - `OKIRO.Loader:Has(name)`, `OKIRO.Loader:PrintSummary()` — диагностика.

Папка `_okiro_loader` начинается с `_`, поэтому в `addons/` сортируется раньше остальных и монтируется первой.

### Перенесено в канон

| Аддон                              | Было                                        | Стало                                            |
| ---------------------------------- | ------------------------------------------- | ------------------------------------------------ |
| `okiro_core/_okiro_main_system`    | autorun/sl_config_*, server/, client/, etc. | `lua/okiro/main_system/{config,legacy_server,legacy_client,modules/parry}/` |
| `okiro_ui/_okiro_hud`              | `loader_hud.lua` + `lua/hud/client/`         | `lua/okiro/hud/cl_hud.lua`                       |
| `okiro_ui/_okiro_tab`              | `sp_scoreboard_loader` + `lua/okiro_scoreboard/` | `lua/okiro/tab/{sh_config,cl_elements}.lua`  |
| `okiro_ui/_okiro_deathscreen`      | `loader_deathscreen.lua` + `lua/deathscreen/{client,server}/` | `lua/okiro/deathscreen/{cl_deathscreen,sv_network,sv_playerdeath}.lua` |
| `okiro_ui/_okiro_esc`              | `inf.lua`, `cl_hooks`, `cl_vgui` в autorun  | `lua/okiro/esc/{sh_config,cl_hooks,cl_vgui,sv_resource}.lua` |
| `okiro_gameplay/_okiro_revive`     | `loader_revive.lua` + `lua/revive/{client,server}/` | `lua/okiro/revive/{cl_revive,sv_hook,sv_network}.lua` |
| `okiro_gameplay/_okiro_weapon_selector` | `eliteswephud_loader.lua` + `lua/eliteswephud/` | `lua/okiro/weapon_selector/{sh_config,cl_hud}.lua` |
| `okiro_gameplay/_okiro_inconnu`    | `_okiro_inconnu/{client,server}/`            | `lua/okiro/inconnu/{sh_init,sv_network,cl_hooks}.lua` |
| `okiro_gameplay/_okiro_reroll_system` | `lua/reroll/{cards,magie,ranks}/{config,core/{client,server},ui/*}` | `lua/okiro/reroll/{sh_init,sv_resources,magie,ranks,cards}/` (с префиксами) |

### Удалено

- `lua/autorun/okiro_global_loader.lua` — был сломан: `file.Find("okiro_beta/...")` не резолвится из `addons/`.
- `lua/autorun/okiro_module_scanner.lua` — диагностический cmd, привязанный к сломанному загрузчику.
- Старые per-аддон лоадеры (`loader_*.lua`, `*_loader.lua`, `_okiro_inconnu_load.lua` в старой форме).

## Поведенческие сохранения

Эта PR — **строго перенос**. Никаких behavior-изменений, кроме одного исправления
порядка загрузки (см. секцию «Префиксы файлов»).

Известный pre-existing мисматч (НЕ исправлен в этой PR, чтобы не менять поведение):
`_okiro_main_system` имел два mad_parry со разными `cooldown` — в shared autorun (3) и в server/ (4). Серверный затирал shared. Сейчас они существуют как `sh_parry.lua` (cooldown=3) + `sv_parry.lua` (cooldown=4); порядок прежний, серверный по-прежнему перезаписывает.

## Что дальше

Будущие PR (вне этой):

- Реальный рефактор `legacy_server/sv_net.lua` (1127 строк) и других мегамодулей.
- Удаление глобалов вроде `ACHAT_SL`, `formatCount`, заменить на namespaced API (`OKIRO.MainSystem.*`).
- Тесты на загрузке (gluatest).
- Канонизация `_okiro_main_level`, `_okiro_sololeveling_mob`, `_okiro_tlib`, `_okiro_ost` (этой PR не трогались — их структура была относительно небольшой и менее острой).
