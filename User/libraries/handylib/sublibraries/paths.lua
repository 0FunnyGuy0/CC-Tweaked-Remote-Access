local pathes = {} -- Library functions table


function pathes.build_fs_tree(path) -- Builds tree of files and directories
    path = path or ""
    local tree = {}

    -- Get all files and folders in the current directory path
    local list = fs.list(path)

    for _, name in ipairs(list) do
        -- Build the correct relative path for checking/sub-listing
        local fullPath = (path == "" or path == "/") and name or (path .. "/" .. name)

        if fs.isDir(fullPath) then
            -- If it's a directory, recursively build its sub-table
            tree[name] = pathes.build_fs_tree(fullPath)
        else
            -- If it's a file, store true
            tree[name] = "file"
        end
    end

    return tree
end


function pathes.resolve_path_tree(tree, path_string) -- Traverses the nested tree and find the sub-table for a given path string
    if not path_string or path_string == "" or path_string == "/" then
        return tree
    end

    local current = tree
    -- Split the path by slashes '/'
    for segment in path_string:gmatch("[^/]+") do
        if type(current) == "table" and current[segment] then
            current = current[segment]
        else
            return nil -- Path doesn't exist in the tree
        end
    end

    return current
end


function pathes.update_tree_node(tree, path_string) -- Updates a specific branch of the tree
    -- If path is root, just rebuild the whole tree
    if not path_string or path_string == "" or path_string == "/" then
        -- Assuming handylib.build_fs_tree is defined above this
        local new_tree = pathes.build_fs_tree("")
        for k in pairs(tree) do tree[k] = nil end
        for k, v in pairs(new_tree) do tree[k] = v end
        return tree
    end

    -- Find the parent table containing the target node
    local segments = {}
    for segment in path_string:gmatch("[^/]+") do
        table.insert(segments, segment)
    end

    local target_key = table.remove(segments)
    local parent = tree

    for _, segment in ipairs(segments) do
        if type(parent) == "table" and parent[segment] then
            parent = parent[segment]
        else
            return nil -- Parent path not found
        end
    end

    -- Rescan only this specific directory from disk and replace its node
    if type(parent) == "table" then
        parent[target_key] = pathes.build_fs_tree(path_string)
    end

    return tree
end


function pathes.split_path_and_prefix(input_str) -- Splits path into parent directory and prefix (e.g. rom/apis => rom, apis)
    -- Find the last slash '/'
    local last_slash = input_str:match("^.*()/")
    if last_slash then
        local dir = input_str:sub(1, last_slash - 1)
        local prefix = input_str:sub(last_slash + 1)
        return dir, prefix
    else
        -- No slash, so the whole thing is just a prefix in the current directory
        return "", input_str
    end
end


function pathes.normalize_path(cwd, input_path) -- Resolves CWD + user input
    cwd = cwd or ""
    input_path = input_path or ""
    return fs.combine(cwd, input_path)
end


return pathes
