--[[
    Okiro :: Reroll — раздача ресурсов (только сервер).
    Срабатывает только если включён MagieReroll.Config.DownloadFiles.
    Был перенесён из старого reroll_loader.lua без изменения поведения.
]]

if not SERVER then return end
if not (MagieReroll and MagieReroll.Config and MagieReroll.Config.DownloadFiles) then return end

-- Локальный helper: рекурсивная раздача папки.
local function AddFolderRecursive(dir, recurse, pattern)
    local files, folders = file.Find(dir .. (pattern and ("/" .. pattern) or "/*"), "GAME")

    for _, fname in ipairs(files) do
        resource.AddSingleFile(dir .. "/" .. fname)
    end

    if recurse then
        for _, subdir in ipairs(folders) do
            AddFolderRecursive(dir .. "/" .. subdir, recurse, pattern)
        end
    end
end

AddFolderRecursive("materials/sincopa/reroll", true)

resource.AddSingleFile("resource/fonts/albertsans-black.ttf")
resource.AddSingleFile("resource/fonts/albertsans-semibold.ttf")
resource.AddSingleFile("resource/fonts/lexend-medium.ttf")
