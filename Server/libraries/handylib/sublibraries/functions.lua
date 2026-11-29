local functions = {} -- Library functions table


function functions.dynamic_func_call(functions_dict, func_name, func_var) -- Calls functions dynamically (optionaly inserting func_var) using provided dictionary and dynamic variable as a key
    local func = functions_dict[func_name]
    if func then
        if func_var then
            return func(func_var)
        else
            return func()
        end
    end
end


return functions