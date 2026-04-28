--[[
    Okiro :: Revive
    Точка входа аддона. Грузим всю папку lua/okiro/revive/ через канонический загрузчик.
    Если основной загрузчик (_okiro_loader) ещё не примонтирован — используем встроенный fallback
    с тем же порядком префиксов: sh_ → sv_ → cl_, затем по алфавиту.
]]

local FOLDER = "okiro/revive/"
local ADDON  = "okiro_revive"
local VER    = "1.0.0"

if OKIRO and OKIRO.LoadFolder then
    OKIRO.LoadFolder(FOLDER)
    if OKIRO.RegisterMount then OKIRO.RegisterMount(ADDON, VER) end
    return
end

-- Fallback: загрузчик ещё не доступен.
local PREFIX_ORDER = { sh_ = 1, sv_ = 2, cl_ = 3 }
local function prefixWeight(name)
    local p = string.sub(name, 1, 3)
    return PREFIX_ORDER[p] or 99
end

local files = file.Find(FOLDER .. "*.lua", "LUA") or {}
table.sort(files, function(a, b)
    local wa, wb = prefixWeight(a), prefixWeight(b)
    if wa ~= wb then return wa < wb end
    return a < b
end)

for _, f in ipairs(files) do
    local rel = FOLDER .. f
    local prefix = string.sub(f, 1, 3)
    if prefix == "sh_" then
        if SERVER then AddCSLuaFile(rel) end
        include(rel)
    elseif prefix == "sv_" then
        if SERVER then include(rel) end
    elseif prefix == "cl_" then
        if SERVER then AddCSLuaFile(rel) else include(rel) end
    end
end
