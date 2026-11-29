local handylib = {} -- Library functions table


function handylib.load_sublibraries(path)
    for _, value in ipairs(fs.list(path)) do
        local full_path = fs.combine(path, value)

        if fs.isDir(full_path) then
            handylib.load_sublibraries(full_path .. "/")
        else
            local require_path, extension = value:match("^([^%.]+)%.?(.*)$") or value
            if extension == nil or extension == "" or extension == "lua" then
                handylib[require_path] = require(path .. require_path)
            end
        end
    end
end


function handylib.load_command_folder(folder_path) -- Load a single file as a function into a list
    local commands = {}
    if fs.exists(folder_path) and fs.isDir(folder_path) then
        for _, file in ipairs(fs.list(folder_path)) do
            local name, ext = file:match("^([^%.]+)%.?(%a*)$")
            if ext == "lua" then
                local module_path = folder_path .. "/" .. name
                commands[name] = require(module_path)
            end
        end
    end
    return commands
end


handylib.load_sublibraries("/libraries/handylib/sublibraries/") -- Path must start with '/' and end with '/'


return handylib
