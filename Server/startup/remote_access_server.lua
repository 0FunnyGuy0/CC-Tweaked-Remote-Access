-- ============================================================================
-- Remote Access Server
-- Listens for Rednet commands from an authorized client computer, executes
-- built-in or folder-loaded command modules, and sends results back.
-- ============================================================================

local handylib = require("/libraries/handylib")
local user_id_file_path = "/startup/remote_access_server/user_id.txt"

-- Load all external server command modules from the commands directory
local server_commands = handylib.load_command_folder("/startup/remote_access_server/commands/")

-- Reads the previously authorized client computer ID from disk, or returns nil
local function load_saved_user_id()
    if fs.exists(user_id_file_path) then
        local file = fs.open(user_id_file_path, "r")
        local id = tonumber(file.readLine())
        file.close()
        return id
    end
    return nil
end

-- Saves the authorized client computer ID to disk for future boots
local function save_user_id(id)
    if id then
        local file = fs.open(user_id_file_path, "w")
        file.write(tostring(id))
        file.close()
    end
end

-- ============================================================================
-- 1. Authorized Client ID Initialization
-- Prompts for a new client ID (with a 2s timeout if a saved ID already exists)
-- ============================================================================
local typed_input = nil
if fs.exists(user_id_file_path) then
    term.write("Insert ID of desired user (2s timeout): ")

    parallel.waitForAny(
        function()
            typed_input = read()
        end,
        function()
            sleep(2)
        end
    )
else
    term.write("Insert ID of desired user")
    typed_input = read()
end

local user_id = tonumber(typed_input)

if user_id then
    save_user_id(user_id)
else
    user_id = load_saved_user_id()
    print("\nNo ID entered in time. Loaded saved ID: " .. tostring(user_id))
    sleep(1)
end

term.setCursorPos(1, 1)
term.clear()

-- ============================================================================
-- 2. Built-in Server Commands & Rednet Loop
-- ============================================================================

-- Responds to client handshake/sync pings with the full filesystem tree
-- and a list of available server command names for client autocomplete
local function ping(_)
    local command_keys = {}

    for name, _ in pairs(server_commands) do
        table.insert(command_keys, name)
    end

    return {handylib.paths.build_fs_tree(""), command_keys}
end

-- Commands handled directly inside the server script rather than external files
local special_commands = {
    ping = ping
}

handylib.peripherals.open_rednet()

-- Main server loop: waits for validated tables `{command, options}` from user_id
while true do
    local command_table = handylib.peripherals.validate_message(user_id)

    if command_table and type(command_table) == "table" then
        local command, options = command_table[1], command_table[2]

        -- Check built-in server commands first, then fall back to loaded modules
        local output = handylib.functions.dynamic_func_call(special_commands, command, options)

        if not output then
            output = handylib.functions.dynamic_func_call(server_commands, command, options)
        end

        -- Return command output (or "Not a command" if no handler matched)
        if output ~= nil then
            rednet.send(user_id, output)
        else
            rednet.send(user_id, "Not a command")
        end
    end
end