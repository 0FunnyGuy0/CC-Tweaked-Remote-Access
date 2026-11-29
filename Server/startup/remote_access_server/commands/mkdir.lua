return function (args)
    if #args ~= 2 then
        return "Wrong number of arguments"
    end

    if fs.exists(args[1]) and fs.isDir(args[1]) then
        return "Directory exists"
    end

    shell.run("mkdir" .. " " .. args[1])

    return ""
end