--[[--------------------------------------------------------------------
    Серверная логика способности example_canon.
    Слушаем LOTM.AbilityUsed для своего id, спавним хитбокс и уведомляем.
----------------------------------------------------------------------]]

if not SERVER then return end

LOTM = LOTM or {}

hook.Add("LOTM.AbilityUsed", "LOTM.Ability.example_canon", function(ply, ability, slot)
    if ability.id ~= "example_canon" then return end
    if not IsValid(ply) then return end

    local hitboxID = LOTM.Hitboxes:Register(ply, {
        id          = "example_canon_" .. ply:SteamID64() .. "_" .. CurTime(),
        bone        = "ValveBiped.Bip01_R_Hand",
        offset      = Vector(10, 0, 0),
        radius      = 18,
        damage      = 60,
        damageType  = DMG_SLASH,
        duration    = 1.2,
        callback    = function(attacker, victim, hb)
            if not IsValid(attacker) or not IsValid(victim) then return end
            attacker:EmitSound("weapons/iceaxe/iceaxe_swing1.wav")
        end,
    })
end)
