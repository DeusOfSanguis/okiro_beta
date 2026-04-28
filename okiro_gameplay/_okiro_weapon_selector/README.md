# Okiro :: Weapon Selector

Колесо/HUD выбора оружия (бывш. EliteWeaponSelector от Esteb, v2.0).
Канонизирован под GMod/GLua-структуру.

## Структура

```
_okiro_weapon_selector/
├── lua/
│   ├── autorun/
│   │   └── okiro_weapon_selector_load.lua   — точка входа
│   └── okiro/
│       └── weapon_selector/
│           ├── sh_config.lua                — конфиг (общий, грузится первым)
│           └── cl_hud.lua                   — HUD/UI
└── themes/                                  — пресеты конфига (basic/blue/orange/red/violet)
```

## Темы

См. `themes/*.md`. Заменяй содержимое `sh_config.lua` нужной темой.

## Лицензия / автор

Оригинал: Esteb (Discord: !Esteb.#6666). Обёртка под Okiro — DeusOfSanguis.
