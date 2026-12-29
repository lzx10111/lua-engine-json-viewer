---@diagnostic disable: duplicate-doc-alias

---@alias CommandContext { console: Console, commands: ConsoleCommands }

local JsonViewerCommands = {}

local function getPathString(currentPath)
    return (not currentPath or #currentPath == 0)
        and "root"
        or ("root." .. table.concat(currentPath, "."))
end

local function resolveNode(dataSource, currentPath, extraPath)
    local node = (type(dataSource) == "function") and dataSource() or dataSource
    if type(node) ~= "table" then return nil end

    for _, key in ipairs(currentPath or {}) do
        if type(node) == "table" then
            node = node[key] or node[tonumber(key)]
        else
            return nil
        end
    end

    if extraPath and extraPath ~= "" then
        for key in string.gmatch(extraPath, "[^%.]+") do
            if type(node) == "table" then
                node = node[key] or node[tonumber(key)]
            else
                return nil
            end
        end
    end

    return node
end

JsonViewerCommands.view = {
    usage = "/view [sub.path]",
    desc = "Resolves and opens a JSON node in the external viewer.",
    ---@param ctx CommandContext
    ---@param extraPath? string
    handler = function(ctx, extraPath)
        extraPath = (type(extraPath) == "string") and extraPath:match("^%s*(.-)%s*$") or ""

        local currentPath = ctx.commands.getState("currentPath", {})
        local dataSource = ctx.commands.getState("dataSource", {})
        local onViewNode = ctx.commands.state.onViewNode
        local fullLabel = getPathString(currentPath) .. (extraPath ~= "" and ("." .. extraPath) or "")

        ctx.console.system("Viewing: " .. fullLabel, "view")

        ---@diagnostic disable-next-line: undefined-global
        createThread(function(thread)
            local targetNode = resolveNode(dataSource, currentPath, extraPath)

            thread.synchronize(function()
                if targetNode ~= nil then
                    if type(onViewNode) == "function" then
                        onViewNode(targetNode, fullLabel, ctx)
                    else
                        ctx.console.data(fullLabel .. " = " .. tostring(targetNode))
                    end
                else
                    ctx.console.error("Path not found: " .. fullLabel)
                end
            end)
        end)
    end
}

return JsonViewerCommands