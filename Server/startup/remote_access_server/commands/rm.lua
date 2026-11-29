return function (args)
    if #args ~= 2 then
        return "Wrong number of arguments"
    end

    if fs.exists(args[1]) then
        shell.run("rm" .. " " .. args[1])

        return ""
    else
        return "File/Directory does not exists"
    end
end