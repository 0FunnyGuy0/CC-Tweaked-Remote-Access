return function(args)
    if #args ~= 3 then
        return "Wrong number of arguments"
    end

    if fs.exists(args[1]) then
        shell.run("mv" .. " " .. args[1] .. " " .. args[2])

        return ""
    else
        return "File/Directory does not exists"
    end
end