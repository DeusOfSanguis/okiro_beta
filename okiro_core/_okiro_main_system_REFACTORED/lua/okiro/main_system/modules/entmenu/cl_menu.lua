--[[--------------------------------------------------------------------
    Админ-меню спавна сущностей — клиентский DFrame.
    Открывается командой okiro_entmenu (legacy: open_entmenu).
----------------------------------------------------------------------]]

if not CLIENT then return end

OKIRO            = OKIRO or {}
OKIRO.MS         = OKIRO.MS or {}
OKIRO.MS.EntMenu = OKIRO.MS.EntMenu or {}

local function isStaff()
    local lp = LocalPlayer()
    if not IsValid(lp) then return false end
    local g = lp:GetUserGroup()
    return g == "anim" or g == "modo" or lp:IsAdmin()
end

local function buildMenu()
    if not isStaff() then return end

    local frame = vgui.Create("DFrame")
    frame:SetTitle("Spawn Entities")
    frame:gSetSize(800, 600)
    frame:Center()
    frame:MakePopup()

    local left = vgui.Create("DPanel", frame)
    left:Dock(LEFT)
    left:gSetWidth(200)

    local right = vgui.Create("DPanel", frame)
    right:Dock(FILL)

    local catList = vgui.Create("DListView", left)
    catList:Dock(FILL)
    catList:AddColumn("Categories")

    local entList = vgui.Create("DIconLayout", right)
    entList:Dock(FILL)
    entList:SetSpaceY(5)
    entList:SetSpaceX(5)

    local entities  = list.Get("SpawnableEntities")
    local categorised = {}

    for _, ent in pairs(entities) do
        local cat = ent.Category or "Other"
        if not categorised[cat] then
            categorised[cat] = {}
            catList:AddLine(cat)
        end
        table.insert(categorised[cat], ent)
    end

    catList.OnRowSelected = function(_, _, row)
        entList:Clear()
        local cat = row:GetColumnText(1)
        for _, ent in ipairs(categorised[cat] or {}) do
            local icon = vgui.Create("SpawnIcon", entList)
            icon:SetModel(ent.Model)
            icon:SetToolTip(ent.PrintName or ent.ClassName)
            icon.DoClick = function()
                net.Start("OKIRO.MS.EntMenu.Spawn")
                    net.WriteString(ent.ClassName)
                net.SendToServer()
            end
        end
    end
end

OKIRO.MS.EntMenu.Open = buildMenu

concommand.Add("okiro_entmenu", buildMenu)
concommand.Add("open_entmenu", buildMenu) -- legacy alias
