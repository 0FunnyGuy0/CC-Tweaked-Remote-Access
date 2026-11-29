-- ============================================================================
-- Remote Access Client (User Terminal)
-- Provides a local interactive shell with autocomplete, executes client-side
-- commands (cd, ls, etc.), and forwards remote commands over Rednet.
-- ============================================================================

local handylib = require("/libraries/handylib")
local autocomplete = require("/libraries/autocomplete")
local server_id_file_path = "/startup/remote_access_user/server_id.txt"

local user_id = os.computerID()
local commands_list = {}

-- ============================================================================
-- 1. Server ID Initialization
-- Loads the target server computer ID from disk or prompts the user on first run
-- ============================================================================
local server_id
if fs.exists(server_id_file_path) then
    local file = fs.open(server_id_file_path, "r")
    server_id = tonumber(file.readLine())
    file.close()
else
    printError("Server ID not found.")
    term.write("Enter Server ID: ")
    server_id = tonumber(read())
    local file = fs.open(server_id_file_path, "w")
    file.write(server_id)
    file.close()
end

-- Sends a ping to the server to retrieve the latest file_tree and server command list
local function ping(id)
    if not id then
        printError("Failed to initialize variables. Arguments are not provided")
        return
    end

    if type(id) ~= "number" then
        printError("Failed to initialize variables. Wrong type of argument: " .. type(id))
        return
    end

    rednet.send(id, {"ping"})
    local output = handylib.peripherals.validate_message(id)

    if output and type(output) == "table" then
        return output[1], output[2] -- returns file_tree and server command keys
    end
    return nil
end

handylib.peripherals.open_rednet()

-- ============================================================================
-- 2. Client-Side Shell State & Built-in Commands
-- Note: Every command receives `args` where `args[#args]` is the current `cwd`.
-- ============================================================================
local cwd = ""
local file_tree, server_commands_keys

-- Changes the client's virtual working directory after verifying it exists in file_tree
local function cd(args)
    if #args ~= 2 then
        return "Wrong number of arguments"
    end

    local node = handylib.paths.resolve_path_tree(file_tree, args[1])
    if type(node) ~= "table" then
        return "Not a directory: " .. args[1]
    end

    cwd = args[1]
    return ""
end

-- Lists directories (in green) and files (in white) at the target path in file_tree
local function ls(args)
    local target_node = handylib.paths.resolve_path_tree(file_tree, args[1])
    local width, _ = term.getSize()

    for key, value in pairs(target_node) do
        local curs_x, curs_y = term.getCursorPos()

        -- Wrap to the next line if the entry name won't fit on the current row
        if #key > (width - curs_x) then
            term.setCursorPos(1, curs_y + 1)
        end

        if value ~= "file" then
            term.setTextColor(colors.green)
            term.write(key .. " ")
            term.setTextColor(colors.white)
        else
            term.write(key .. " ")
        end
    end

    print()
    return ""
end

-- Fetches a remote file from the server, opens it in local `edit`, and syncs changes back
local function edit(args)
    if #args ~= 2 then
        return "Wrong number of arguments"
    end

    -- Replace trailing `cwd` argument with `user_id` so the server knows where to send file data
    local edit_table = args
    local dummy = table.remove(edit_table)
    edit_table[#edit_table + 1] = user_id

    local edit_file_path = "/remote_access_edit_file.txt"

    -- Request file contents from server and write to a temporary local file
    rednet.send(server_id, {"edit", edit_table})
    local file_data = handylib.peripherals.validate_message(server_id)

    local file = fs.open(edit_file_path, "w")
    file.write(file_data)
    file.close()

    -- Launch CC:Tweaked editor locally
    shell.run("edit" .. " " .. edit_file_path)

    -- Read updated file and send back to server (or `false` if empty/nil)
    file = fs.open(edit_file_path, "r")
    file_data = file.readAll()
    file.close()

    if file_data then
        rednet.send(server_id, file_data)
    else
        rednet.send(server_id, false)
    end

    -- Consume the server's trailing confirmation/fallback message and clean up temp file
    handylib.peripherals.validate_message(server_id)
    shell.run("rm" .. " " .. edit_file_path)

    return ""
end

-- Fetches a remote image/file from the server, opens it in local `paint`, and syncs changes back
local function paint(args)
    if #args ~= 2 then
        return "Wrong number of arguments"
    end

    local edit_table = args
    local dummy = table.remove(edit_table)
    edit_table[#edit_table + 1] = user_id

    local edit_file_path = "/remote_access_edit_file.txt"

    rednet.send(server_id, {"edit", edit_table})
    local file_data = handylib.peripherals.validate_message(server_id)

    local file = fs.open(edit_file_path, "w")
    file.write(file_data)
    file.close()

    shell.run("paint" .. " " .. edit_file_path)

    file = fs.open(edit_file_path, "r")
    file_data = file.readAll()
    file.close()

    if file_data then
        rednet.send(server_id, file_data)
    else
        rednet.send(server_id, false)
    end

    handylib.peripherals.validate_message(server_id)
    shell.run("rm" .. " " .. edit_file_path)

    return ""
end

-- Clears the local terminal screen and resets cursor to top-left
local function clear(_)
    term.clear()
    term.setCursorPos(1, 1)
    return ""
end

-- Sends a reboot command to the server, plays a progress animation, and reboots the client
local function reboot(_)
    term.clear()
    rednet.send(server_id, {"reboot", cwd})

    local line1, line2, line3 = "Rebooting server", ". ", "Done"

    local width, height = term.getSize()
    width, height = math.floor(width / 2), math.floor(height / 2)
    term.setTextColor(colors.yellow)
    term.setCursorPos(math.floor(width - (#line1 / 2)), height - 1)
    print(line1)
    term.setCursorPos(width - 3, height)
    for i = 1, 3 do
        term.write(line2)
        sleep(1)
    end
    term.setCursorPos(math.floor(width - (#line3 / 2)), height + 1)
    print(line3)
    sleep(1)

    os.reboot()
end

-- Prints all unique local and remote commands available in `commands_list`
local function help(_)
    local width, _ = term.getSize()
    local clear_list = {}

    -- Deduplicate commands across loop iterations
    for _, value in ipairs(commands_list) do
        if not clear_list[value] then
            clear_list[value] = true
        end
    end

    for key, _ in pairs(clear_list) do
        local curs_x, curs_y = term.getCursorPos()
        if #key > (width - curs_x) then
            term.setCursorPos(1, curs_y + 1)
        end
        term.write(key .. " ")
    end
    print()
    return ""
end

-- Launches an interactive local Lua REPL
local function lua(_)
    shell.run("lua")
    return ""
end

-- Updates the saved server ID on disk (accepts ID as an argument or prompts interactively)
local function chsrv(args)
    local file = fs.open(server_id_file_path, "w")

    if #args == 2 then
        file.write(args[1])
    else
        term.write("Enter new server id: ")
        file.write(read())
    end

    file.close()
    return ""
end

-- Map of commands executed on the client machine or both server and client
local user_commands = {
    cd = cd,
    ls = ls,
    edit = edit,
    paint = paint,
    clear = clear,
    reboot = reboot,
    help = help,
    lua = lua,
    chsrv = chsrv
}

-- ============================================================================
-- 3. Main Interactive Shell Loop
-- ============================================================================
while true do
    -- Sync file_tree and server command names before each prompt
    file_tree, server_commands_keys = ping(server_id)

    -- Merge local and server command names for autocomplete hints
    for key in pairs(user_commands) do table.insert(commands_list, key) end
    for _, key in ipairs(server_commands_keys) do table.insert(commands_list, key) end

    autocomplete.init(file_tree, cwd, commands_list)

    -- Read user input using the custom horizontal-scrolling prompt
    local command_str = autocomplete.autocomplete()

    -- Split input string into whitespace-delimited tokens
    local args = {}
    for word in command_str:gmatch("%S+") do table.insert(args, word) end

    if #args > 0 then
        local cmd_name = table.remove(args, 1)

        -- Resolve all path arguments relative to the current virtual directory
        for i, val in ipairs(args) do
            args[i] = fs.combine(cwd, val)
        end

        -- Append `cwd` as the final argument so zero-arg commands (like `ls`) know where they run
        args[#args + 1] = cwd

        -- Attempt local execution first
        local output = handylib.functions.dynamic_func_call(user_commands, cmd_name, args)

        -- Forward unknown commands over Rednet to the server
        if not output then
            rednet.send(server_id, {cmd_name, args})
            output = handylib.peripherals.validate_message(server_id, 0.1)

            if output then
                if output == "Not a command" then
                    printError("Unknown command: " .. cmd_name)
                else
                    if output ~= "" then
                        print(output)
                    end
                end
            else
                printError("Server timeout or no response.")
            end
        else
            if output ~= "" then
                print(output)
            end
        end
    end
end