local handylib = require("/libraries/handylib")


return function (args)
    if #args ~= 2 then
        return "Wrong number of arguments"
    end

    local file, file_data
    if fs.exists(args[1]) and not(fs.isDir(args[1])) then
        file = fs.open(args[1], "r")
        file_data = file.readAll()
        file.close()
    else
        file_data = ""
    end

    rednet.send(args[2], file_data)
    file_data = handylib.peripherals.validate_message(args[2]) or file_data

    if file_data ~= "" then
        file = fs.open(args[1], "w")
        file.write(file_data)
        file.close()
    end
end