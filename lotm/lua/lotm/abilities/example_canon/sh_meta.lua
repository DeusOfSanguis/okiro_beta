--[[--------------------------------------------------------------------
    Шаблон новой способности LOTM (canonical layout).

    abilities/<name>/
        sh_meta.lua    — описание (id, имя, иконка, кулдаун)
        sv_logic.lua   — исполнение, хитбокс, урон
        cl_fx.lua      — клиентские эффекты (звук, partile, screen shake)

    Файл sh_meta.lua обязателен. sv_/cl_ — по необходимости.
----------------------------------------------------------------------]]

LOTM            = LOTM or {}
LOTM.Abilities  = LOTM.Abilities or {}

local META = {
    id          = "example_canon",
    name        = "Canonical Example",
    description = "Эталонная способность — пример того, как структурировать модули.",
    icon        = "materials/lotm/abilities/example.png",
    cooldown    = 6,
    manaCost    = 25,
}

-- Регистрация. Реальная логика — в sv_logic.lua / cl_fx.lua,
-- к которым meta обращается через хуки LOTM.AbilityUsed.
LOTM.Abilities:Register(META)
