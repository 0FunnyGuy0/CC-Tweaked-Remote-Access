local lines = {} -- Library functions table


function lines.get_remainder(line, prefix) -- Gets the rest of the line if prefix is the same
    return line:match("^" .. prefix .. "(.*)")
end


return lines
