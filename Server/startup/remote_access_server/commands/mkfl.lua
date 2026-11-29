return function (args)
    if #args ~= 2 then
        return "Wrong number of arguments"
    end

    if fs.exists(args[1]) and not(fs.isDir(args[1])) then
        return "File exists"
    end

    local file = fs.open(args[1], "w")
    file.close()

    return ""
end