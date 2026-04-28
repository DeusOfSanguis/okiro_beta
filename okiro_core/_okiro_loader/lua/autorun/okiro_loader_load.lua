--[[--------------------------------------------------------------------
    _okiro_loader — базовый рантайм всех okiro-аддонов.

    Этот файл подгружается GMod первым среди okiro-папок, потому что
    папка названа `_okiro_loader` — символ `_` сортируется раньше букв.

    Здесь:
      • объявляется глобальный namespace OKIRO,
      • поднимается ядро лоадера (sh_loader.lua),
      • после InitPostEntity печатается сводка модулей.
----------------------------------------------------------------------]]

OKIRO = OKIRO or {}

if SERVER then AddCSLuaFile("okiro/loader/sh_loader.lua") end
include("okiro/loader/sh_loader.lua")

hook.Run("OKIRO.LoaderReady")

hook.Add("InitPostEntity", "OKIRO.Loader.AnnounceAllLoaded", function()
    hook.Run("OKIRO.AllLoaded")

    if SERVER and OKIRO.Loader and OKIRO.Loader.PrintSummary then
        OKIRO.Loader:PrintSummary()
    end
end)
