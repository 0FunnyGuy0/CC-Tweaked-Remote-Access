# CC Tweaked Remote Access Shared
This folder contain files shared by both server and user. It is not needed for the program to work

## Handylib
Path for require: /libraries/handylib

### Useful functions 
peripherals.validate_message(id, time) - tries to receive messages from id throughout period of time. Waits until message is received if time isn't provided. Returns the first received message if id isn't provided

handylib.peripherals.open_rednet() - opens modem attached to computer (side does not matter)

handylib.pathes.resolve_path_tree(tree, path_string) -- Traverses the nested tree (table) and find the sub-table for a given path (string)

handylib.pathes.build_fs_tree(path) -- Builds tree of files and directories from given path or from / otherwise. Returns table e.g. tree{temp.txt = "file", directory{file.txt = "file"}, etc.}

handylib.functions.dynamic_func_call(functions_dict, func_name, func_var) -- Calls corresponding function_name fom function_dict (table{name = function, other name = function, etc.}) optionally passing func_var (can be any type) inside

## Two-sided commands
Contain code of both user and server needed for the function to work (written for the sake of easier comparison)