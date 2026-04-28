--[[--------------------------------------------------------------------
    Магазин — клиентское окно покупок (TLFrame, см. _okiro_tlib).
    Раньше: vgui-блок жил прямо в lua/autorun/sl_config_init.lua.
    Стало:  cl_menu.lua, открывается через concommand "okiro_open_shop".
----------------------------------------------------------------------]]

if not CLIENT then return end

OKIRO         = OKIRO or {}
OKIRO.MS      = OKIRO.MS or {}
OKIRO.MS.Shop = OKIRO.MS.Shop or {}

local function buildShop()
    local items = OKIRO.MS.Shop.Items or {}

    local frame = vgui.Create("TLFrame")
    frame:gSetSize(400, 360)
    frame:ShowCloseButton(true)
    frame:SetHeader("Boutique")
    frame:Center()
    frame:MakePopup()

    local y = 80
    for key, item in pairs(items) do
        local nameLbl = vgui.Create("DLabel", frame)
        nameLbl:SetFont("M_Font3")
        nameLbl:gSetPos(30, y)
        nameLbl:SetText(item.name)
        nameLbl:SizeToContents()

        local priceLbl = vgui.Create("DLabel", frame)
        priceLbl:SetFont("M_Font5")
        priceLbl:gSetPos(30, y + 20)
        priceLbl:SetText("Prix: " .. item.price .. " ₩")
        priceLbl:SizeToContents()

        local buy = vgui.Create("TLButton", frame)
        buy:SetFont("M_Font5")
        buy:gSetPos(270, y)
        buy:gSetSize(100, 40)
        buy:SetText("Acheter")
        buy.DoClick = function()
            net.Start("OKIRO.MS.Shop.Buy")
                net.WriteString(key)
            net.SendToServer()
            frame:Close()
        end

        y = y + 70
    end
end

OKIRO.MS.Shop.Open = buildShop

concommand.Add("okiro_open_shop", buildShop)

-- legacy alias
concommand.Add("open_shop", buildShop)
