local LEF = require("lua-engine-form")
local Json = require("Json")
local JsonViewerCommands = require("JsonViewerCommands")

local JsonViewerEvents = {}

---Formats a duration in milliseconds into a human-readable string (`ms` or `s`).
---@param ms number Duration in milliseconds
---@return string formattedDuration
local function formatDuration(ms)
    if ms >= 1000 then
        return string.format("%.2fs", ms / 1000)
    end
    return string.format("%dms", ms)
end

---Recursively builds TreeView nodes and indexes each node's raw key and value by `AbsoluteIndex`.
---@param nodeMap table<integer, { key: any, value: any, isRoot?: boolean }>
---@param parentNode any
---@param luaData any
local function populateTree(nodeMap, parentNode, luaData)
    if type(luaData) ~= "table" then
        local displayValue = (type(luaData) == "string") and ('"' .. luaData .. '"') or tostring(luaData)
        parentNode.Text = string.format("%s: %s", parentNode.Text, displayValue)
        return
    end

    for key, value in pairs(luaData) do
        if type(value) == "table" then
            local isArray = (#value > 0)
            local nodeLabel = isArray and string.format("%s [Array]", tostring(key)) or tostring(key)

            local childNode = parentNode.add(nodeLabel)
            nodeMap[childNode.AbsoluteIndex] = { key = key, value = value }

            populateTree(nodeMap, childNode, value)
        else
            local displayValue = tostring(value)
            if type(value) == "string" then displayValue = '"' .. displayValue .. '"' end
            local displayText = string.format("%s: %s", tostring(key), displayValue)

            local leafNode = parentNode.add(displayText)
            nodeMap[leafNode.AbsoluteIndex] = { key = key, value = value }
        end
    end
end

---Updates the enabled state of Copy Key and Copy Value buttons based on the currently selected TreeView node.
---@param fm FormManager
local function updateCopyButtonsState(fm)
    if not fm or not fm.components then return end
    local tree = fm.components.treeView
    local btnKey = fm.components.btnCopyKey
    local btnVal = fm.components.btnCopyValue
    if not tree or not btnKey or not btnVal then return end

    local selected = tree.Selected
    local nodeInfo = selected and fm.states.nodeData and fm.states.nodeData[selected.AbsoluteIndex]

    if nodeInfo then
        btnKey.Enabled = not nodeInfo.isRoot
        btnVal.Enabled = true
    else
        btnKey.Enabled = false
        btnVal.Enabled = false
    end
end

---Briefly changes a button's caption to `"Copied!"` and restores its original label after 900ms.
---@param button any
---@param originalCaption string
local function flashButtonFeedback(button, originalCaption)
    if not button then return end
    button.Caption = "Copied!"
    ---@diagnostic disable-next-line: undefined-global
    local t = createTimer()
    t.Interval = 900
    t.OnTimer = function(timer)
        timer.destroy()
        if button then
            button.Caption = originalCaption
        end
    end
end

local function parseMemoContent(fm, rootText)
    JsonViewerEvents:_initPerfTracker(fm)
    local perf = fm.states.perf

    local jsonString = fm.components.jsonMemo.Lines.Text
    if jsonString == "" then jsonString = "{}" end

    if fm.components.lblLoadTime then
        fm.components.lblLoadTime.Caption = "Loading..."
    end

    ---@diagnostic disable-next-line: undefined-global
    createThread(function(thread)
        ---@diagnostic disable-next-line: undefined-global
        local tLogicStart = getTickCount()
        local success, parsedTable = pcall(Json.decode, jsonString)
        ---@diagnostic disable-next-line: undefined-global
        perf.logicMs = perf.logicMs + (getTickCount() - tLogicStart)

        thread.synchronize(function()
            ---@diagnostic disable-next-line: undefined-global
            local tUiStart = getTickCount()

            fm.components.treeView.beginUpdate()
            fm.components.treeView.Items.clear()
            fm.states.nodeData = {}

            if success and parsedTable ~= nil then
                fm.isValidJson = true
                local rootTitle = rootText or "JSON_DATA_ROOT"
                local rootNode = fm.components.treeView.Items.add(rootTitle)
                fm.states.nodeData[rootNode.AbsoluteIndex] = {
                    key = rootTitle,
                    value = parsedTable,
                    isRoot = true
                }

                populateTree(fm.states.nodeData, rootNode, parsedTable)
                rootNode.expand(false)
            else
                fm.isValidJson = false
            end

            fm.components.treeView.endUpdate()
            updateCopyButtonsState(fm)

            ---@diagnostic disable-next-line: undefined-global
            perf.uiMs = perf.uiMs + (getTickCount() - tUiStart)

            if fm.components.lblLoadTime then
                if fm.isValidJson then
                    fm.components.lblLoadTime.Caption = string.format(
                        "Logic: %s | UI: %s",
                        formatDuration(perf.logicMs),
                        formatDuration(perf.uiMs)
                    )
                else
                    fm.components.lblLoadTime.Caption = "Invalid JSON"
                end
            end

            fm.states.perf = nil
        end)
    end)
end

--- Lifecycle hook invoked automatically during Creator:init() right after the form is built and defaults are applied.
---@param fm FormManager
function JsonViewerEvents:onReady(fm)
    self:preLoadJsonString(fm)
end

---Initializes the performance tracking state on the given FormManager if not already active.
---@param fm FormManager The active FormManager instance for the JSON viewer
function JsonViewerEvents:_initPerfTracker(fm)
    if not fm.states.perf then
        fm.states.perf = {
            logicMs = 0,
            uiMs = 0
        }
    end
end

---Parses a raw JSON-formatted string and renders its hierarchical structure inside the JSON viewer.
---If `rootLabel` is a dot-separated path (e.g., `"root.player.name"`), only the last segment (`"name"`) is used as the root node title.
---@param fm FormManager The active FormManager instance for the JSON viewer
---@param jsonString string A valid JSON-formatted string to parse and display
---@param rootLabel? string Optional key name or dot-separated path for the root node (defaults to `"JSON_DATA_ROOT"`)
function JsonViewerEvents:loadJsonString(fm, jsonString, rootLabel)
    if fm and fm.components.jsonMemo then
        self:_initPerfTracker(fm)
        local rootText = nil
        if type(rootLabel) == "string" and rootLabel ~= "" then
            rootText = rootLabel:match("([^%.]+)$") or rootLabel
        end

        ---@diagnostic disable-next-line: undefined-global
        local tMemoStart = getTickCount()
        fm.components.jsonMemo.Lines.Text = jsonString or "{\n}"
        ---@diagnostic disable-next-line: undefined-global
        fm.states.perf.uiMs = fm.states.perf.uiMs + (getTickCount() - tMemoStart)

        parseMemoContent(fm, rootText)
    end
end

---Renders a raw JSON string or automatically serializes a Lua table/primitive value into the JSON viewer.
---If `rootLabel` is a dot-separated path (e.g., `"root.player.name"`), only the last segment (`"name"`) is used as the root node title.
---@param fm FormManager The active FormManager instance for the JSON viewer
---@param data string|table|any A raw JSON-formatted string or a Lua table/value to serialize and display
---@param rootLabel? string Optional key name or dot-separated path for the root node (defaults to `"JSON_DATA_ROOT"`)
function JsonViewerEvents:loadJson(fm, data, rootLabel)
    if fm then self:_initPerfTracker(fm) end

    ---@diagnostic disable-next-line: undefined-global
    local tEncodeStart = getTickCount()
    local jsonStr = (type(data) == "string") and data or Json.encode(data)
    if fm and fm.states.perf then
        ---@diagnostic disable-next-line: undefined-global
        fm.states.perf.logicMs = fm.states.perf.logicMs + (getTickCount() - tEncodeStart)
    end

    self:loadJsonString(fm, jsonStr, rootLabel)
end

---Reads a JSON file from disk and renders its content into the JSON viewer.
---If `rootLabel` is omitted, the filename without its extension is used as the root node title.
---@param fm FormManager The active FormManager instance for the JSON viewer
---@param filePath string Path to the `.json` file on disk
---@param rootLabel? string Optional key name or dot-separated path for the root node (defaults to the filename)
---@return boolean success True if the file was read and loaded, false otherwise
---@return string? errorMessage Error description if reading failed
function JsonViewerEvents:loadJsonFromFile(fm, filePath, rootLabel)
    if fm then self:_initPerfTracker(fm) end
    if type(filePath) ~= "string" or filePath == "" then
        if fm then fm.states.perf = nil end
        return false, "Invalid file path"
    end

    ---@diagnostic disable-next-line: undefined-global
    local tIoStart = getTickCount()
    local file, err = io.open(filePath, "r")
    if not file then
        if fm then fm.states.perf = nil end
        return false, err
    end

    local content = file:read("*a")
    file:close()
    if fm and fm.states.perf then
        ---@diagnostic disable-next-line: undefined-global
        fm.states.perf.logicMs = fm.states.perf.logicMs + (getTickCount() - tIoStart)
    end

    local label = rootLabel or filePath:match("([^/\\]+)%.[^%.]+$") or filePath:match("([^/\\]+)$")

    self:loadJson(fm, content, label)
    return true
end

--- Pre-warms the underlying Lazarus UI visual components to ensure faster, smoother rendering before loading large JSON payloads.
---@param fm FormManager The active FormManager instance for the JSON viewer
function JsonViewerEvents:preLoadJsonString(fm)
    if not fm or not fm.form or fm._warmedUp then return end
    fm._warmedUp = true

    local isChildForm = (fm.hasParent ~= nil)

    if isChildForm then
        fm.form.Position = "poDesigned"
        fm.form.Left = -32000
        fm.form.Top = -32000
        fm:show()
    end

    local items = {}
    for i = 1, 50 do
        items[i] = tostring(i)
    end

    local staticWarmupJson = "[" .. table.concat(items, ",") .. "]"
    self:loadJsonString(fm, staticWarmupJson)

    if isChildForm then
        fm:hide()
        fm.form.Position = "poOwnerFormCenter"
    end
end

--- Returns the JsonViewerCommands module to register into the console.
---@param fm FormManager
---@return table
function JsonViewerEvents:getViewerCommands(fm)
    return JsonViewerCommands
end

---@param fm FormManager
function JsonViewerEvents:onTreeViewClick(fm, sender)
    updateCopyButtonsState(fm)
end

---@param fm FormManager
function JsonViewerEvents:onBtnCopyKeyClick(fm, sender)
    local selected = fm.components.treeView.Selected
    local nodeInfo = selected and fm.states.nodeData and fm.states.nodeData[selected.AbsoluteIndex]
    if not nodeInfo or nodeInfo.isRoot then return end

    ---@diagnostic disable-next-line: undefined-global
    writeToClipboard(tostring(nodeInfo.key))
    flashButtonFeedback(sender, "Copy Key")
end

---@param fm FormManager
function JsonViewerEvents:onBtnCopyValueClick(fm, sender)
    local selected = fm.components.treeView.Selected
    local nodeInfo = selected and fm.states.nodeData and fm.states.nodeData[selected.AbsoluteIndex]
    if not nodeInfo then return end

    local textToCopy
    if type(nodeInfo.value) == "table" then
        textToCopy = Json.encode(nodeInfo.value)
    else
        textToCopy = tostring(nodeInfo.value)
    end

    ---@diagnostic disable-next-line: undefined-global
    writeToClipboard(textToCopy)
    flashButtonFeedback(sender, "Copy Value")
end

---@param fm FormManager
function JsonViewerEvents:onBtnAboutClick(fm, sender)
    local aboutFM = LEF.FormFactory:getByName("frmAbout")
    if aboutFM then
        aboutFM:show()
    end
end

return JsonViewerEvents