# Okiro :: Reroll System

Система реролла магии / рангов / карт. Канонизирована под GMod/GLua.

## Структура

```
_okiro_reroll_system/
├── lua/
│   ├── autorun/
│   │   └── okiro_reroll_system_load.lua    — точка входа (грузит 4 папки по очереди)
│   └── okiro/
│       └── reroll/
│           ├── sh_init.lua                 — глобалы MagieReroll, CardShuffle
│           ├── sv_resources.lua            — раздача materials/fonts (если включено)
│           ├── magie/
│           │   ├── sh_config.lua
│           │   ├── sv_core.lua
│           │   ├── cl_core.lua
│           │   └── cl_ui_*.lua             — util, frame, item_panel, scroll, button, back
│           ├── ranks/
│           │   ├── sh_config.lua
│           │   ├── sv_core.lua
│           │   ├── cl_core.lua
│           │   └── cl_ui_*.lua             — frame, item_panel, scroll, button
│           └── cards/
│               ├── sh_config.lua
│               ├── sv_core.lua
│               ├── cl_core.lua
│               └── cl_ui_*.lua             — frame, card, button
└── resource/fonts/                         — albertsans-black/semibold, lexend-medium
```

## Порядок загрузки

`reroll/` → `reroll/magie/` → `reroll/ranks/` → `reroll/cards/`.
Внутри каждой папки: `sh_*` → `sv_*` → `cl_*`, далее по алфавиту.
Это значит, что `sh_config` гарантированно подгружен раньше любого `cl_ui_*`,
а UI-файлы между собой загружаются в алфавитном порядке (`cl_ui_back` …
`cl_ui_util`) — порядок UI не важен, т.к. они только декларируют функции/панели.

## Глобалы

- `MagieReroll` (+ `MagieReroll.Config`, `MagieReroll.UI`, `MagieReroll.Ranks`, `MagieReroll.Ranks.Config`)
- `CardShuffle` (+ `CardShuffle.Config`)

Все они поднимаются в `sh_init.lua`.

## Раздача ресурсов

`sv_resources.lua` исполняет `resource.AddFolder("materials/sincopa/reroll", true)` и
3 шрифта только если `MagieReroll.Config.DownloadFiles == true`.
