--[[--------------------------------------------------------------------
    Pain System — игрок при HP < 10% получает урон, если двигается.
    Раньше: hook.Add("SetupMove", "SDA:PainSysteme", ...)
            анонимный глобал в lua/autorun/sl_config_init.lua.
    Стало: чистый shared-модуль с namespaced хуком.
----------------------------------------------------------------------]]

OKIRO         = OKIRO or {}
OKIRO.MS      = OKIRO.MS or {}
OKIRO.MS.Pain = OKIRO.MS.Pain or {}

local hook_Add     = hook.Add
local timer_Simple = timer.Simple

local KEYS = {
    IN_ATTACK, IN_FORWARD, IN_BACK, IN_MOVELEFT,
    IN_MOVERIGHT, IN_ATTACK2, IN_RUN, IN_SPEED,
}

local THRESHOLD = 0.1   -- 10% от макс. HP
local PAIN_DMG  = 10
local DEBOUNCE  = 1     -- сек

hook_Add("SetupMove", "OKIRO.MS.Pain.SetupMove", function(ply, mv, cmd)
    if not IsValid(ply) then return end

    local maxhp = ply:GetMaxHealth()
    if maxhp <= 0 then return end

    local ratio = ply:Health() / maxhp
    if ratio > THRESHOLD then return end

    local pressed = false
    for i = 1, #KEYS do
        if cmd:KeyDown(KEYS[i]) then
            pressed = true
            break
        end
    end

    if not pressed or ply.okiroPainDebounce then return end
    ply.okiroPainDebounce = true

    if SERVER then
        if not ply:Alive() then return end
        ply:TakeDamage(PAIN_DMG)
        ply:EmitSound("player/pl_pain" .. math.random(5, 7) .. ".wav")
    else
        if not ply:Alive() then return end
        ply:ChatPrint(
            "Vous êtes gravement blessé, ne bougez pas si vous ne voulez pas aggravé davantage vos blessures !"
        )
    end

    timer_Simple(DEBOUNCE, function()
        if IsValid(ply) then ply.okiroPainDebounce = false end
    end)
end)
