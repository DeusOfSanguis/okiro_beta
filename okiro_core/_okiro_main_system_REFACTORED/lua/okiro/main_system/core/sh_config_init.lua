--[[--------------------------------------------------------------------
    Okiro MS — стартовые значения данных игрока.
    Раньше:  initsl_data2 = {...}     -- глобал
             initsl_data3 = {...}     -- глобал
    Стало:   OKIRO.MS.Defaults.Stats / OKIRO.MS.Defaults.Class
----------------------------------------------------------------------]]

OKIRO          = OKIRO or {}
OKIRO.MS       = OKIRO.MS or {}
OKIRO.MS.Defaults = OKIRO.MS.Defaults or {}

OKIRO.MS.Defaults.Stats = {
    pts          = 0,
    rerollstats  = 0,
    force        = 1,
    agilite      = 1,
    sens         = 1,
    vitalite     = 1,
    intelligence = 1,
}

OKIRO.MS.Defaults.Class = {
    classe = 1,
    magie  = 1,
    rang   = 1,
}

----------------------------------------------------------------------
-- Backwards-compat. Удалить после того, как все потребители
-- переедут на OKIRO.MS.Defaults.
-- TODO(deprecate): planned removal in v1.2.
----------------------------------------------------------------------
initsl_data2 = OKIRO.MS.Defaults.Stats
initsl_data3 = OKIRO.MS.Defaults.Class
