-- ============================================================================
-- Autocomplete & Horizontal-Scrolling Terminal Input Library
-- Renders a color-coded prompt (`cwd> `), inline ghost completion hints,
-- command history navigation, and horizontal scrolling for long paths/inputs.
-- ============================================================================

local handylib = require("/libraries/handylib")

local autocomplete = {} -- Public module table

-- Internal module state
local file_tree = nil
local cwd = "" -- Current working directory (e.g., "rom" or "")
local commands_list = {} -- Valid command names for first-word completion

-- Initializes or refreshes the filesystem tree, working directory, and command list
function autocomplete.init(file_tree_reference, initial_cwd, list_of_supported_commands)
    file_tree = file_tree_reference or file_tree
    cwd = initial_cwd or cwd
    commands_list = list_of_supported_commands or commands_list
end

-- Updates the tracked current working directory
function autocomplete.set_cwd(new_cwd)
    cwd = new_cwd or ""
end

-- Returns the current working directory with a trailing slash
function autocomplete.get_cwd()
    return cwd .. "/"
end

-- Input buffer & persistent command history state
local buffer = {} -- Array of single-character strings representing current input
local history_file = "libraries/autocomplete/history.txt"
local history = handylib.files.load_history(history_file)
local history_index = #history + 1
local temporary_buffer = {} -- Preserves unsent input when browsing history

-- ============================================================================
-- 1. Autocomplete Matching & Ghost Hint Rendering
-- ============================================================================

-- Finds the best completion match for the word currently under/before the cursor.
-- Prioritizes `commands_list` for the first word, then resolves paths in `file_tree`.
local function get_completion(new_buffer)
    local current_word = handylib.lists.get_current_word(new_buffer)
    local dir_path, prefix = handylib.paths.split_path_and_prefix(current_word)

    -- Do not suggest completions on an empty prefix
    if prefix == "" then
        return nil, prefix
    end

    -- 1. Match against registered commands if typing the very first word without a path
    if #new_buffer == #current_word and dir_path == "" then
        local matched_command = handylib.lists.match_line(commands_list, prefix)
        if matched_command then
            return matched_command, prefix
        end
    end

    -- 2. Resolve relative directory paths against `cwd`
    local resolved_dir = handylib.paths.normalize_path(cwd, dir_path)

    -- 3. Look up matching file/directory entries inside `file_tree`
    local target_node = handylib.paths.resolve_path_tree(file_tree, resolved_dir)
    if type(target_node) == "table" then
        local candidates = {}

        for name, content in pairs(target_node) do
            local display_name = (type(content) == "table") and (name .. "/") or name
            table.insert(candidates, display_name)
        end

        local matched_file = handylib.lists.match_line(candidates, prefix)
        if matched_file then
            return matched_file, prefix
        end
    end

    return nil, prefix
end

-- Draws the remaining untyped characters of a match in greyed-out ghost text
local function draw_autocomplete_hint(new_buffer)
    local completed_word, prefix = get_completion(new_buffer)

    if completed_word then
        local hint_word = handylib.lines.get_remainder(completed_word, prefix)

        if hint_word and #hint_word > 0 then
            for i = 1, #hint_word do
                local char = hint_word:sub(i, i)
                term.blit(char, "0", "7")
            end
            term.blit(" ", "0", "7")
        end
    end
end

-- ============================================================================
-- 2. Single-Line Rendering & Horizontal Scrolling
-- ============================================================================

local buf_cursor = 1 -- 1-based cursor index inside `buffer` (1 .. #buffer + 1)

-- Redraws the prompt (`cwd> `), visible input slice, ghost hint, and cursor position
local function rewrite_term_message(new_buffer)
    local _, curs_y = term.getCursorPos()
    local term_w = select(1, term.getSize())
    local text_limit = term_w - 3 -- Reserve 3 columns for "> " and trailing cursor space
    local prompt = {}

    -- Clamp logical cursor within valid buffer bounds
    if buf_cursor < 1 then
        buf_cursor = 1
    elseif buf_cursor > #new_buffer + 1 then
        buf_cursor = #new_buffer + 1
    end

    term.clearLine()
    term.setCursorPos(1, curs_y)

    -- Build combined character array (`cwd` + `new_buffer`) for unified horizontal scrolling
    for i = 1, #cwd, 1 do
        prompt[#prompt + 1] = cwd:sub(i, i)
    end

    for i = 1, #new_buffer, 1 do
        prompt[#prompt + 1] = new_buffer[i]
    end

    -- Calculate start index when combined `cwd` + input exceeds available width
    local start_i = 1
    if #prompt > text_limit then
        start_i = 1 + (#prompt - text_limit)
        if start_i < 1 then
            start_i = 1
        end
    end

    -- Ensure the logical cursor stays visible if the user moves left past `start_i`
    local prompt_cursor = #cwd + buf_cursor
    if prompt_cursor < start_i then
        start_i = prompt_cursor
    end

    -- Render whatever portion of `cwd` remains visible in yellow
    local visible_cwd_chars = 0
    if start_i <= #cwd then
        for i = start_i, #cwd do
            term.blit(prompt[i], "4", "f")
            visible_cwd_chars = visible_cwd_chars + 1
        end

        start_i = #cwd + 1
    end

    -- Always render the "> " separator so the prompt remains recognizable even when `cwd` is scrolled off
    term.blit("> ", "44", "ff")

    -- Render visible command buffer characters
    local buf_start = math.max(1, start_i - #cwd)
    for i = start_i, #prompt do
        term.write(prompt[i])
    end

    -- Show inline completion hint only when the cursor is at the end of the input
    if buf_cursor == #new_buffer + 1 then
        draw_autocomplete_hint(new_buffer)
    end

    -- Position the blinking cursor accurately after visible `cwd`, `"> "`, and visible input chars
    local visible_prompt_cols = visible_cwd_chars + 2
    local cursor_in_visible_buf = math.max(0, buf_cursor - buf_start)
    local target_screen_x = visible_prompt_cols + cursor_in_visible_buf + 1
    term.setCursorPos(math.min(term_w, math.max(3, target_screen_x)), curs_y)
    term.setCursorBlink(true)
end

-- ============================================================================
-- 3. Special Key Handlers (Tab, Backspace, History Up/Down, Cursor Left/Right)
-- ============================================================================

-- Accepts the current autocomplete suggestion into `buffer`
local function skey_tab(new_buffer)
    local completed_word, prefix = get_completion(new_buffer)

    if completed_word then
        local hint_word = handylib.lines.get_remainder(completed_word, prefix)

        if hint_word and #hint_word > 0 then
            for i = 1, #hint_word do
                local char = hint_word:sub(i, i)
                table.insert(buffer, char)
            end
            buf_cursor = #buffer + 1
        end
    end

    rewrite_term_message(buffer)
    return buffer
end

-- Deletes the character immediately before `buf_cursor`
local function skey_backspace(new_buffer)
    if buf_cursor > 1 and #new_buffer > 0 then
        table.remove(new_buffer, buf_cursor - 1)
        buf_cursor = buf_cursor - 1
        rewrite_term_message(new_buffer)
    end
    return new_buffer
end

-- Navigates backward through command history, saving current input in `temporary_buffer`
local function skey_up(new_buffer)
    if #history > 0 and history_index > 1 then
        if history_index == #history + 1 then
            temporary_buffer = {}
            if #new_buffer > 0 then
                temporary_buffer = table.move(new_buffer, 1, #new_buffer, 1, temporary_buffer)
            end
        end

        history_index = history_index - 1

        new_buffer = {}
        local history_line = history[history_index]
        for i = 1, #history_line do
            new_buffer[#new_buffer + 1] = history_line:sub(i, i)
        end

        buffer = new_buffer
        buf_cursor = #buffer + 1
        rewrite_term_message(buffer)
    end
    return buffer
end

-- Navigates forward through command history, restoring `temporary_buffer` at the end
local function skey_down(new_buffer)
    if #history > 0 and history_index <= #history then
        history_index = history_index + 1

        new_buffer = {}
        if history_index <= #history then
            local history_line = history[history_index]
            for i = 1, #history_line do
                new_buffer[#new_buffer + 1] = history_line:sub(i, i)
            end
        else
            history_index = #history + 1
            if #temporary_buffer > 0 then
                new_buffer = table.move(temporary_buffer, 1, #temporary_buffer, 1, new_buffer)
                temporary_buffer = {}
            end
        end

        buffer = new_buffer
        buf_cursor = #buffer + 1
        rewrite_term_message(buffer)
    end
    return buffer
end

-- Moves the logical cursor one character left
local function skey_left(new_buffer)
    if buf_cursor > 1 then
        buf_cursor = buf_cursor - 1
        rewrite_term_message(new_buffer)
    end
    return new_buffer
end

-- Moves the logical cursor one character right
local function skey_right(new_buffer)
    if buf_cursor <= #new_buffer then
        buf_cursor = buf_cursor + 1
        rewrite_term_message(new_buffer)
    end
    return new_buffer
end

-- Maps CC:Tweaked key codes to their handler functions
local special_keys = {
    [258] = skey_tab,
    [259] = skey_backspace,
    [262] = skey_right,
    [263] = skey_left,
    [264] = skey_down,
    [265] = skey_up
}

-- ============================================================================
-- 4. Main Interactive Input Loop
-- ============================================================================

-- Captures keystrokes until Enter is pressed, saves non-empty commands to history,
-- and returns the completed command string.
function autocomplete.autocomplete()
    buffer = {} -- Reset input buffer for a fresh prompt
    temporary_buffer = {}
    history_index = #history + 1
    buf_cursor = 1
    local _, curs_y = term.getCursorPos()

    -- Draw initial empty prompt
    rewrite_term_message(buffer)

    local event, key

    repeat
        event, key = os.pullEvent()

        if event == "char" then
            if buf_cursor > #buffer then
                buffer[#buffer + 1] = key
            else
                table.insert(buffer, buf_cursor, key)
            end
            buf_cursor = buf_cursor + 1
            rewrite_term_message(buffer)
            history_index = #history + 1

        elseif event == "key" then
            if special_keys[key] then
                buffer = handylib.functions.dynamic_func_call(special_keys, key, buffer)
            end
        end
    until key == keys.enter

    local final_command = table.concat(buffer)

    -- Advance line and persist non-empty commands to history
    if #final_command > 0 then
        print()
        table.insert(history, final_command)
        handylib.files.save_history(history_file, history)
    else
        -- Clear empty prompt line when Enter is pressed with no input
        term.setCursorPos(1, curs_y)
        term.clearLine()
    end

    return final_command
end

return autocomplete