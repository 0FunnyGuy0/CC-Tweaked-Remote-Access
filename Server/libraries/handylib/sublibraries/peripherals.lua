local peripherals = {} -- Library functions table


function peripherals.open_rednet() -- Find the side where a modem is attached and activates it
    local side = peripheral.find("modem")

    if side then
        local sideName = peripheral.getName(side) -- Gets the side where modem is installed
        rednet.open(sideName)
        return true
    end
end


function peripherals.validate_message(id, time)
    if id == nil then
        local caught_id, message = rednet.receive(nil, time)
        return message
    elseif time ~= nil then
        local caught_id, message
        local timer = os.startTimer(time)
        repeat
            local event, p1, p2 = os.pullEvent()
            if event == "rednet_message" then
                caught_id, message = p1, p2
            elseif event == "timer" and p1 == timer then
                return nil -- Timeout reached with no matching message
            end
        until caught_id == id
        os.cancelTimer(timer)
        return message
    else
        local caught_id, message
        repeat
            caught_id, message = rednet.receive()
        until caught_id == id
        return message
    end
end


return peripherals
