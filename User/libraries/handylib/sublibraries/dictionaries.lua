local dictionaries = {}


function dictionaries.get_distinct_keys(dict1, dict2) -- Returns all distinct keys and values from two dictionaries
    local result = {}

    for key, value in pairs(dict1) do
        if dict2[key] == nil then
            result[key] = value
        end
    end

    for key, value in pairs(dict2) do
        if dict1[key] == nil then
            result[key] = value
        end
    end

    return result
end


return dictionaries