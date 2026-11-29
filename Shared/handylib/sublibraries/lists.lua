local lists = {} -- Library functions table


function lists.match_line(list, prefix) -- Finds the first element in the list that's start is the same to prefix
    for _, value in ipairs(list) do
        if type(value) == "string" and string.sub(value, 1, #prefix) == prefix then
            return value
        end
    end
end


function lists.get_current_word(list) -- Transforms last sequence of characters inside list up to the space symbol into a string
    local current_word = ""

    -- Loop backwards from the very end of the buffer table
    for i = #list, 1, -1 do
        local char = list[i]

        -- Stop as soon as it hits a space
        if char == " " then
            break
        end

        -- Prepend the character to build the word in the correct order
        current_word = char .. current_word
    end

    return current_word
end


return lists
