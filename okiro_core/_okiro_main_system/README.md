# _okiro_main_system

Ядро Okiro Beta. Конфиги классов/рангов/магии/инвентаря/скиллов,
форматтер денег, базовые хуки боли, паррирование, спавн-меню для
админов, окно покупок реролл-токенов.

## Точка входа

`lua/autorun/okiro_main_system_load.lua` — единственный файл в `autorun`,
который GMod подхватывает сам. Дальше всё разруливает `OKIRO.LoadFolder`
из аддона `_okiro_loader` (с fallback'ом на случай его отсутствия).

## Структура

```
lua/
├── autorun/
│   └── okiro_main_system_load.lua      ← единственная точка входа
└── okiro/main_system/
    ├── config/                         ← shared конфиги (sl_config_* в прошлом)
    │   ├── sh_init.lua
    │   ├── sh_classe.lua
    │   ├── sh_inventaire.lua
    │   ├── sh_magie.lua
    │   ├── sh_portail.lua
    │   ├── sh_rang.lua
    │   ├── sh_skills.lua
    │   └── sh_val.lua
    ├── legacy_server/                  ← бывший lua/autorun/server/*
    │   ├── sv_charactercreator.lua
    │   ├── sv_data.lua
    │   ├── sv_functions.lua
    │   ├── sv_modifiers.lua
    │   ├── sv_net.lua
    │   ├── sv_portail.lua
    │   └── sv_ob_obfuscated.lua        ← обфусцированный legacy
    ├── legacy_client/                  ← бывший lua/autorun/client/*
    │   ├── cl_charactercreator.lua
    │   ├── cl_functions.lua
    │   ├── cl_menu.lua
    │   └── cl_net.lua
    └── modules/
        └── parry/
            ├── sh_parry.lua
            └── sv_parry.lua
```

## Что дальше

`legacy_*` папки — переходная зона. В следующих PR:

1. Внутреннее содержимое `config/sh_*.lua` остаётся как есть (это просто
   данные), но глобалы `initsl_data2`, `ACHAT_SL`, `formatCount` будут
   переехать в `OKIRO.MS.*` с deprecated-shim'ами.
2. `legacy_server/sv_net.lua` (1127 строк) разбивается по фичам
   (`modules/shop/sv_purchase.lua`, `modules/entmenu/sv_spawn.lua` и т.п.).
3. `legacy_client/cl_net.lua` аналогично разбивается на UI-модули.
4. `legacy_server/sv_ob_obfuscated.lua` либо вычистить, либо переехать
   в `third_party/` с README о происхождении.

См. `STRUCTURE_FIXES.md` и `GLUA_GUIDELINES.md` в корне репо.
