--[[
    Okiro :: Reroll System
    Точка входа аддона. Грузит:
      1) lua/okiro/reroll/                 — sh_init.lua + sv_resources.lua
      2) lua/okiro/reroll/magie/           — конфиг → core → ui
      3) lua/okiro/reroll/ranks/           — конфиг → core → ui
      4) lua/okiro/reroll/cards/           — конфиг → core → ui

    Внутри каждой папки порядок гарантирован префиксами:
      sh_ → sv_ → cl_, затем по алфавиту.

    Если основной загрузчик (_okiro_loader) ещё не примонтирован — fallback
    повторяет ту же логику локально.
]]

local FOLDERS = {
    "okiro/reroll/",
    "okiro/reroll/magie/",
    "okiro/reroll/ranks/",
    "okiro/reroll/cards/",
}
local ADDON = "okiro_reroll_system"
local VER   = "1.0.0"

if OKIRO and OKIRO.LoadFolders then
    OKIRO.LoadFolders(FOLDERS)
    if OKIRO.RegisterMount then OKIRO.RegisterMount(ADDON, VER) end
    return
end

-- Fallback.
local PREFIX_ORDER = { sh_ = 1, sv_ = 2, cl_ = 3 }
local function prefixWeight(name)
    local p = string.sub(name, 1, 3)
    return PREFIX_ORDER[p] or 99
end

local function loadFolder(folder)
    local files = file.Find(folder .. "*.lua", "LUA") or {}
    table.sort(files, function(a, b)
        local wa, wb = prefixWeight(a), prefixWeight(b)
        if wa ~= wb then return wa < wb end
        return a < b
    end)

    for _, f in ipairs(files) do
        local rel = folder .. f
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
end

for _, f in ipairs(FOLDERS) do loadFolder(f) end
