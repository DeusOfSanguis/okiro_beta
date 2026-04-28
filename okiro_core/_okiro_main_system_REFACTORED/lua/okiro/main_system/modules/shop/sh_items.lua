--[[--------------------------------------------------------------------
    Магазин реролл-токенов.
    Раньше: ACHAT_SL = { ... } — глобал.
    Стало:  OKIRO.MS.Shop.Items.
----------------------------------------------------------------------]]

OKIRO         = OKIRO or {}
OKIRO.MS      = OKIRO.MS or {}
OKIRO.MS.Shop = OKIRO.MS.Shop or {}

OKIRO.MS.Shop.Items = {
    rerollrang = {
        name  = "Реролл Ранга",
        price = 65000000,
    },
    rerollclasse = {
        name  = "Реролл Класса",
        price = 65000000,
    },
    rerollmagie = {
        name  = "Реролл Магии",
        price = 65000000,
    },
    rerollstats = {
        name  = "Реролл Статистики",
        price = 100000,
    },
}

----------------------------------------------------------------------
-- Backwards-compat. TODO(deprecate): planned removal in v1.2.
----------------------------------------------------------------------
ACHAT_SL = OKIRO.MS.Shop.Items
