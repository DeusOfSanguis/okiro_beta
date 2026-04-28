--[[--------------------------------------------------------------------
    Админ-меню спавна сущностей — серверная сторона.
    Слушаем "OKIRO.MS.EntMenu.Spawn", спавним entity по классу,
    привязываем undo и cleanup.
----------------------------------------------------------------------]]

if not SERVER then return end

OKIRO            = OKIRO or {}
OKIRO.MS         = OKIRO.MS or {}
OKIRO.MS.EntMenu = OKIRO.MS.EntMenu or {}

local function canSpawn(ply)
    if not IsValid(ply) then return false end
    local g = ply:GetUserGroup()
    return g == "anim" or g == "modo" or ply:IsAdmin()
end

OKIRO.MS.EntMenu.CanSpawn = canSpawn

net.Receive("OKIRO.MS.EntMenu.Spawn", function(_, ply)
    if not canSpawn(ply) then return end

    local class = net.ReadString()
    if not class or class == "" then return end

    local trace = ply:GetEyeTrace()
    local pos   = trace.HitPos + trace.HitNormal * 16

    local ent = ents.Create(class)
    if not IsValid(ent) then
        ply:ChatPrint("Invalid entity.")
        return
    end

    ent:SetPos(pos)
    ent:Spawn()
    ent:Activate()

    if ent.CPPISetOwner then
        ent:CPPISetOwner(ply)
    else
        ent:SetOwner(ply)
    end

    undo.Create(class)
        undo.AddEntity(ent)
        undo.SetPlayer(ply)
    undo.Finish()

    ply:AddCleanup("entities", ent)
end)
