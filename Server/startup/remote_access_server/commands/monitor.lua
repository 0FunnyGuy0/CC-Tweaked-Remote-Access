return function(args)
    if #args ~= 3 then
        return "Wrong number of arguments"
    elseif not peripheral.find("monitor") then
        return "No monitors found"
    end

    local sides = {"left", "right", "up", "down", "front", "back"}

    for _, value in ipairs(sides) do
        if args[1] == value then
            if fs.exists(args[2]) and not(fs.isDir(args[2])) then
                shell.run("monitor" .. " " .. args[1] .. " " .. args[2])
                return ""
            end
            return "Program " .. args[2] .. " does not exist"
        end
    end
    return "Corresponding side needed"
end