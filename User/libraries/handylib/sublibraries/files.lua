local files = {} -- Library functions table


function files.load_history(filepath) -- Reads file line by line and saves it to the table
    local history = {}
    if fs.exists(filepath) then
        local file = io.open(filepath, "r")
        for line in file:lines() do
            table.insert(history, line)
        end
        file:close()
    end
    return history
end


function files.save_history(filepath, history) -- Writes table of elements into a file (1 line is 1 element; 100 elements is a cap)
    -- Cap history to a maximum of 100 lines (keep the most recent 100)
    while #history > 100 do
        table.remove(history, 1)
    end

    local file = io.open(filepath, "w")
    for _, line in ipairs(history) do
        file:write(line .. "\n")
    end
    file:close()
end


return files
