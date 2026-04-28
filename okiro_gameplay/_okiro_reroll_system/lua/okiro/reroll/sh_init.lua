--[[
    Okiro :: Reroll — общий init.
    Инициализирует глобалы, которыми пользуются все три подсистемы (magie, ranks, cards).
    Грузится первым внутри окружения reroll благодаря префиксу sh_.
]]

MagieReroll = MagieReroll or {}
MagieReroll.Config = MagieReroll.Config or {}
MagieReroll.UI = MagieReroll.UI or {}
MagieReroll.Ranks = MagieReroll.Ranks or {}
MagieReroll.Ranks.Config = MagieReroll.Ranks.Config or {}

CardShuffle = CardShuffle or {}
CardShuffle.Config = CardShuffle.Config or {}
