--[[--------------------------------------------------------------------
    Okiro Deathscreen — точка входа.
----------------------------------------------------------------------]]

OKIRO             = OKIRO or {}
OKIRO.Deathscreen = OKIRO.Deathscreen or { Version = "1.0.0" }

local loadFolder = OKIRO.LoadFolder or function(rel)
    if string.sub(rel, -1) ~= "/" then rel = rel .. "/" end
    local files = file.Find(rel .. "*.lua", "LUA")
    if not files then return end
    local order = { sh_ = 1, sv_ = 2, cl_ = 3 }
    table.sort(files, function(a, b)
        local pa = order[string.sub(a, 1, 3)] or 99
        local pb = order[string.sub(b, 1, 3)] or 99
        if pa ~= pb then return pa < pb end
        return a < b
    end)
    for _, f in ipairs(files) do
        local full   = rel .. f
        local prefix = string.sub(f, 1, 3)
        if prefix == "sv_" then
            if SERVER then include(full) end
        elseif prefix == "cl_" then
            if SERVER then AddCSLuaFile(full) else include(full) end
        elseif prefix == "sh_" then
            if SERVER then AddCSLuaFile(full) end
            include(full)
        end
    end
end

loadFolder("okiro/deathscreen/")

if OKIRO.RegisterMount then
    OKIRO.RegisterMount("deathscreen", OKIRO.Deathscreen.Version)
end
