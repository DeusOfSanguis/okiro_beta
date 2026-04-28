--[[--------------------------------------------------------------------
    Все util.AddNetworkString'ы Okiro Main System регистрируются здесь.
    Это даёт нам ровно один файл, в котором можно увидеть, какие сетевые
    каналы есть, и гарантирует, что они появятся ДО любого net.Receive
    (потому что core/ грузится первым из autorun-loader'а).
----------------------------------------------------------------------]]

if not SERVER then return end

local addNet = util.AddNetworkString

-- shop / реролл-токены
addNet("OKIRO.MS.Shop.Buy")
addNet("OKIRO.MS.Notification")
addNet("OKIRO.MS.ErrorNotification")

-- админский спавнер сущностей
addNet("OKIRO.MS.EntMenu.Spawn")
