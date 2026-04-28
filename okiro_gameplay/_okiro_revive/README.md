# Okiro :: Revive

Система поднятия игроков. Канонизирован под GMod/GLua-структуру.

## Структура

```
_okiro_revive/
└── lua/
    ├── autorun/
    │   └── okiro_revive_load.lua          — точка входа (использует OKIRO.LoadFolder с fallback)
    └── okiro/
        └── revive/
            ├── sv_hook.lua                — серверные хуки и создание ragdoll
            ├── sv_network.lua             — net-сообщения (RequestRevive, OpenInteractionMenu)
            └── cl_revive.lua              — клиентский UI выбора Revive/Die
```

## Зависимости

- `_okiro_loader` (рекомендуется, но не строго — есть fallback в точке входа)
- материалы `materials/okiro/relever/{background,revive,die}.png` (грузятся как ресурсы сервера, не код)

## Порядок загрузки

`sh_*` → `sv_*` → `cl_*` (внутри одной папки), задаётся загрузчиком.
