--[[--------------------------------------------------------------------
    Клиентские эффекты способности example_canon.
----------------------------------------------------------------------]]

if not CLIENT then return end

LOTM = LOTM or {}

hook.Add("LOTM.AbilityUsed", "LOTM.AbilityFX.example_canon", function(ply, ability, slot)
    if ability.id ~= "example_canon" then return end
    if not IsValid(ply) then return end

    -- Лёгкий screen shake локальному игроку.
    if ply == LocalPlayer() then
        util.ScreenShake(ply:GetPos(), 4, 12, 0.4, 200)
    end
end)
