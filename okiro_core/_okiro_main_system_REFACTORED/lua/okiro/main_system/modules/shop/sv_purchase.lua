--[[--------------------------------------------------------------------
    Магазин — серверная логика покупки.
    net.Receive("OKIRO.MS.Shop.Buy") + раздача токенов через
    ply:AddRerollX, как и раньше.
----------------------------------------------------------------------]]

if not SERVER then return end

OKIRO         = OKIRO or {}
OKIRO.MS      = OKIRO.MS or {}
OKIRO.MS.Shop = OKIRO.MS.Shop or {}

local Items = OKIRO.MS.Shop.Items

local function getMoney(ply)
    return ply:getDarkRPVar("money") or 0
end

local Grant = {
    rerollclasse = function(ply) ply:AddRerollClasse(1) end,
    rerollrang   = function(ply) ply:AddRerollRang(1) end,
    rerollmagie  = function(ply) ply:AddRerollMagie(1) end,
    rerollstats  = function(ply) ply:AddResetStats(1) end,
}

net.Receive("OKIRO.MS.Shop.Buy", function(_, ply)
    if not IsValid(ply) then return end

    local key = net.ReadString()
    local item = Items[key]
    if not item then return end

    local money = getMoney(ply)
    if money < item.price then
        net.Start("OKIRO.MS.ErrorNotification")
            net.WriteString("ERREUR: Vous n'avez pas assez d'argent !")
        net.Send(ply)
        return
    end

    ply:addMoney(-item.price)

    local grant = Grant[key]
    if grant then grant(ply) end

    net.Start("OKIRO.MS.Notification")
        net.WriteString("Vous venez d'acheter : x1 " .. item.name)
    net.Send(ply)
end)

----------------------------------------------------------------------
-- Чат-команда !boutique → клиентский concommand open_shop.
----------------------------------------------------------------------
hook.Add("PlayerSay", "OKIRO.MS.Shop.OpenChatCommand", function(ply, text)
    if string.lower(text) == "!boutique" then
        ply:ConCommand("okiro_open_shop")
    end
end)
