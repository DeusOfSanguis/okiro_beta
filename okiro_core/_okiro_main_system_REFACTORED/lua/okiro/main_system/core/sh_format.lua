--[[--------------------------------------------------------------------
    Форматирование чисел и денег (₩ — Solo Leveling Won).
    Раньше: function formatCount(...) / formatMoney(...) — глобалы.
    Стало:  OKIRO.Format.Count / OKIRO.Format.Money.
----------------------------------------------------------------------]]

OKIRO        = OKIRO or {}
OKIRO.Format = OKIRO.Format or {}

local math_abs    = math.abs
local string_fmt  = string.format

local function formatGeneric(amount, suffixes, baseSuffix)
    local abs = math_abs(amount)
    local val, suf = abs, baseSuffix

    if abs >= 1e9 then
        val, suf = abs / 1e9, suffixes.B
    elseif abs >= 1e6 then
        val, suf = abs / 1e6, suffixes.M
    elseif abs >= 1e3 then
        val, suf = abs / 1e3, suffixes.k
    end

    if val % 1 ~= 0 then
        val = string_fmt("%.2f", val)
    end

    if amount < 0 then
        return "-" .. tostring(val) .. suf
    end
    return tostring(val) .. suf
end

function OKIRO.Format.Count(amount)
    return formatGeneric(amount, { B = "B", M = "M", k = "k" }, "")
end

function OKIRO.Format.Money(amount)
    return formatGeneric(amount, { B = "B ₩", M = "M ₩", k = "k ₩" }, " ₩")
end

----------------------------------------------------------------------
-- Backwards-compat shims. TODO(deprecate): planned removal in v1.2.
----------------------------------------------------------------------
formatCount = OKIRO.Format.Count
formatMoney = OKIRO.Format.Money
