--[[--------------------------------------------------------------------
    Okiro Template — точка входа.
    См. STRUCTURE_FIXES.md §2.1 для общей схемы.
----------------------------------------------------------------------]]

OKIRO          = OKIRO or {}
OKIRO.Template = OKIRO.Template or {
    Version = "0.1.0",
    Loaded  = false,
}

local PATH = "okiro/template/"

local file_Find  = file.Find
local table_sort = table.sort

local function loadFolder(rel)
    local files = file_Find(PATH .. rel .. "*.lua", "LUA")
    if not files then return end
    table_sort(files)

    for _, f in ipairs(files) do
        local full   = PATH .. rel .. f
        local prefix = string.sub(f, 1, 3)

        if prefix == "sv_" then
            if SERVER then include(full) end
        elseif prefix == "cl_" then
            if SERVER then AddCSLuaFile(full) else include(full) end
        elseif prefix == "sh_" then
            if SERVER then AddCSLuaFile(full) end
            include(full)
        else
            if SERVER then
                print(("[OKIRO.Template] [warn] '%s' без префикса, пропущен"):format(full))
            end
        end
    end
end

-- Порядок: core (конфиги/net) → модули → UI.
loadFolder("core/")
-- loadFolder("modules/<feature>/")     -- раскомментируй и добавь свои
loadFolder("ui/")

OKIRO.Template.Loaded = true
hook.Run("OKIRO.Template.Loaded")
