# Okiro :: Inconnu

Система «инконню» (неизвестный/анонимный игрок). Канонизирована под GMod/GLua.

## Структура

```
_okiro_inconnu/
└── lua/
    ├── autorun/
    │   └── okiro_inconnu_load.lua    — точка входа
    └── okiro/
        └── inconnu/
            ├── sh_init.lua           — инициализация глобала OInconnu
            ├── sv_network.lua        — net-обработчики
            └── cl_hooks.lua          — клиентские хуки/UI
```

## Глобалы

- `OInconnu` — таблица состояния, поднимается в `sh_init.lua`. Используется обоими модулями.

## Порядок загрузки

`sh_init.lua` (глобал) → `sv_network.lua` → `cl_hooks.lua`.
