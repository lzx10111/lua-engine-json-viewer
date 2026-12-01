-- =========================================================================
-- forms (Portable Component Bundle for lua-engine-form)
-- =========================================================================

local AboutEvents = (function()
local AboutEvents = {}

function AboutEvents:onLblGithubUrlClick(fm, sender)
    ---@diagnostic disable-next-line: undefined-global
    shellExecute("https://github.com/lzx10111/lua-engine-json-viewer")
end

function AboutEvents:onBtnCloseClick(fm, sender)
    fm.form:close()
end

return AboutEvents
end)()

local AboutCreator = (function()
local LEF = require("lua-engine-form")
local AboutEvents = AboutEvents

local AboutCreator = setmetatable({}, { __index = LEF.FormCreator })
AboutCreator.__index = AboutCreator

function AboutCreator:config()
    return {
        parent = "frmJsonViewer"
    }
end

function AboutCreator:build()
    local frmAbout = createForm(false)
    frmAbout.Name = "frmAbout"
    frmAbout.Caption = "About - lua-engine-json-viewer"
    frmAbout.Width = 380
    frmAbout.Height = 260
    frmAbout.Position = poScreenCenter

    -- Logo generado por código (Panel + Símbolo JSON)
    ---@diagnostic disable-next-line: undefined-global
    local pnlLogo = createPanel(frmAbout)
    pnlLogo.Name = "pnlLogo"
    pnlLogo.Parent = frmAbout
    pnlLogo.Left = 20
    pnlLogo.Top = 20
    pnlLogo.Width = 64
    pnlLogo.Height = 64
    pnlLogo.Color = 0x002B2B2B
    pnlLogo.Font.Color = 0x0056D67A
    pnlLogo.Font.Name = "Consolas"
    pnlLogo.Font.Size = 20
    pnlLogo.Font.Style = "[fsBold]"
    pnlLogo.Caption = "{ }"

    -- Título de la aplicación
    ---@diagnostic disable-next-line: undefined-global
    local lblTitle = createLabel(frmAbout)
    lblTitle.Name = "lblTitle"
    lblTitle.Parent = frmAbout
    lblTitle.Left = 100
    lblTitle.Top = 22
    lblTitle.Caption = "lua-json-viewer-form"
    lblTitle.Font.Size = 13
    lblTitle.Font.Style = "[fsBold]"

    -- Subtítulo / Framework usado
    ---@diagnostic disable-next-line: undefined-global
    local lblFramework = createLabel(frmAbout)
    lblFramework.Name = "lblFramework"
    lblFramework.Parent = frmAbout
    lblFramework.Left = 100
    lblFramework.Top = 48
    lblFramework.Caption = "Built with lua-engine-form\nDeclarative UI Framework for Cheat Engine"
    lblFramework.Font.Size = 9

    -- Etiqueta GitHub
    ---@diagnostic disable-next-line: undefined-global
    local lblRepoTitle = createLabel(frmAbout)
    lblRepoTitle.Name = "lblRepoTitle"
    lblRepoTitle.Parent = frmAbout
    lblRepoTitle.Left = 20
    lblRepoTitle.Top = 105
    lblRepoTitle.Caption = "GitHub Repository:"
    lblRepoTitle.Font.Style = "[fsBold]"

    -- Enlace clicable de GitHub
    ---@diagnostic disable-next-line: undefined-global
    local lblGithubUrl = createLabel(frmAbout)
    lblGithubUrl.Name = "lblGithubUrl"
    lblGithubUrl.Parent = frmAbout
    lblGithubUrl.Left = 20
    lblGithubUrl.Top = 125
    lblGithubUrl.Caption = "https://github.com/lzx10111/lua-engine-json-viewer"
    lblGithubUrl.Font.Color = 0x00FF8000
    lblGithubUrl.Font.Style = "[fsUnderline]"
    lblGithubUrl.Cursor = crHandPoint

    -- Botón cerrar
    ---@diagnostic disable-next-line: undefined-global
    local btnClose = createButton(frmAbout)
    btnClose.Name = "btnClose"
    btnClose.Parent = frmAbout
    btnClose.Caption = "Close"
    btnClose.Left = 140
    btnClose.Top = 195
    btnClose.Width = 100
    btnClose.Height = 30

    return frmAbout
end

function AboutCreator:events()
    return AboutEvents
end

return AboutCreator
end)()

local Json = (function()
local Json = {}

-- ==========================================
-- ENCODER (Tabla Lua -> String JSON)
-- ==========================================
local function escapeStr(s)
    s = s:gsub("\\", "\\\\")
    s = s:gsub('"', '\\"')
    s = s:gsub("\n", "\\n")
    s = s:gsub("\r", "\\r")
    s = s:gsub("\t", "\\t")
    return '"' .. s .. '"'
end

local function isArray(t)
    local count = 0
    for k, _ in pairs(t) do
        if type(k) ~= "number" or k <= 0 or math.floor(k) ~= k then
            return false
        end
        count = count + 1
    end
    for i = 1, count do
        if t[i] == nil then return false end
    end
    return true
end

function Json.encode(val)
    local t = type(val)
    if val == nil then
        return "null"
    elseif t == "boolean" or t == "number" then
        return tostring(val)
    elseif t == "string" then
        return escapeStr(val)
    elseif t == "table" then
        local parts = {}
        if isArray(val) then
            for i = 1, #val do
                parts[i] = Json.encode(val[i])
            end
            return "[" .. table.concat(parts, ",") .. "]"
        else
            for k, v in pairs(val) do
                table.insert(parts, escapeStr(tostring(k)) .. ":" .. Json.encode(v))
            end
            return "{" .. table.concat(parts, ",") .. "}"
        end
    else
        return '"' .. tostring(val) .. '"'
    end
end

-- ==========================================
-- DECODER (String JSON -> Tabla Lua)
-- ==========================================
function Json.decode(str)
    if type(str) ~= "string" then error("Expected string for JSON decode") end
    local pos = 1
    local len = #str

    local function skipWhitespace()
        while pos <= len do
            local c = str:sub(pos, pos)
            if c == " " or c == "\t" or c == "\n" or c == "\r" then
                pos = pos + 1
            else
                break
            end
        end
    end

    local parseValue

    local function parseString()
        pos = pos + 1 -- skip opening '"'
        local res = {}
        while pos <= len do
            local c = str:sub(pos, pos)
            if c == '"' then
                pos = pos + 1
                return table.concat(res)
            elseif c == "\\" then
                local nxt = str:sub(pos + 1, pos + 1)
                if nxt == '"' or nxt == "\\" or nxt == "/" then table.insert(res, nxt)
                elseif nxt == "b" then table.insert(res, "\b")
                elseif nxt == "f" then table.insert(res, "\f")
                elseif nxt == "n" then table.insert(res, "\n")
                elseif nxt == "r" then table.insert(res, "\r")
                elseif nxt == "t" then table.insert(res, "\t")
                elseif nxt == "u" then
                    local hex = str:sub(pos + 2, pos + 5)
                    local code = tonumber(hex, 16)
                    if code and code < 128 then table.insert(res, string.char(code)) end
                    pos = pos + 4
                end
                pos = pos + 2
            else
                table.insert(res, c)
                pos = pos + 1
            end
        end
        error("Unterminated string in JSON")
    end

    local function parseNumber()
        local startPos = pos
        while pos <= len do
            local c = str:sub(pos, pos)
            if c:match("[%d%.%+%-eE]") then
                pos = pos + 1
            else
                break
            end
        end
        local num = tonumber(str:sub(startPos, pos - 1))
        if not num then error("Invalid number in JSON") end
        return num
    end

    local function parseArray()
        pos = pos + 1 -- skip '['
        local arr = {}
        skipWhitespace()
        if str:sub(pos, pos) == "]" then
            pos = pos + 1
            return arr
        end
        while true do
            skipWhitespace()
            table.insert(arr, parseValue())
            skipWhitespace()
            local c = str:sub(pos, pos)
            if c == "]" then
                pos = pos + 1
                return arr
            elseif c == "," then
                pos = pos + 1
            else
                error("Expected ',' or ']' in JSON array")
            end
        end
    end

    local function parseObject()
        pos = pos + 1 -- skip '{'
        local obj = {}
        skipWhitespace()
        if str:sub(pos, pos) == "}" then
            pos = pos + 1
            return obj
        end
        while true do
            skipWhitespace()
            if str:sub(pos, pos) ~= '"' then error("Expected string key in JSON object") end
            local key = parseString()
            skipWhitespace()
            if str:sub(pos, pos) ~= ":" then error("Expected ':' after key in JSON object") end
            pos = pos + 1
            skipWhitespace()
            obj[key] = parseValue()
            skipWhitespace()
            local c = str:sub(pos, pos)
            if c == "}" then
                pos = pos + 1
                return obj
            elseif c == "," then
                pos = pos + 1
            else
                error("Expected ',' or '}' in JSON object")
            end
        end
    end

    parseValue = function()
        skipWhitespace()
        local c = str:sub(pos, pos)
        if c == '"' then return parseString()
        elseif c == "{" then return parseObject()
        elseif c == "[" then return parseArray()
        elseif c == "t" and str:sub(pos, pos + 3) == "true" then pos = pos + 4; return true
        elseif c == "f" and str:sub(pos, pos + 4) == "false" then pos = pos + 5; return false
        elseif c == "n" and str:sub(pos, pos + 3) == "null" then pos = pos + 4; return nil
        elseif c:match("[%d%-]") then return parseNumber()
        else error("Unexpected character in JSON at pos " .. pos .. ": " .. c)
        end
    end

    local result = parseValue()
    skipWhitespace()
    return result
end

return Json
end)()

local JsonViewerEvents = (function()
local LEF = require("lua-engine-form")
local Json = Json

local JsonViewerEvents = {}

local function populateTree(treeView, parentNode, luaData)
    for key, value in pairs(luaData) do
        if type(value) == 'table' then
            local isArray = (#value > 0)
            local nodeLabel = isArray and string.format("%s [Array]", tostring(key)) or tostring(key)

            local childNode = parentNode.add(nodeLabel)
            populateTree(treeView, childNode, value)
        else
            local displayValue = tostring(value)
            if type(value) == 'string' then displayValue = '"' .. displayValue .. '"' end
            local displayText = string.format("%s: %s", tostring(key), displayValue)

            parentNode.add(displayText)
        end
    end
end

local function parseMemoContent(fm)
    local jsonString = fm.components.jsonMemo.Lines.Text
    if jsonString == "" then jsonString = "{}" end

    ---@diagnostic disable-next-line: undefined-global
    createThread(function(thread)
        local success, parsedTable = pcall(Json.decode, jsonString)

        thread.synchronize(function()
            fm.components.treeView.beginUpdate()
            fm.components.treeView.Items.clear()

            if success and parsedTable then
                fm.isValidJson = true
                local rootNode = fm.components.treeView.Items.add("JSON_DATA_ROOT")
                populateTree(fm.components.treeView, rootNode, parsedTable)
                rootNode.expand(false)
            else
                fm.isValidJson = false
            end


            fm.components.treeView.endUpdate()
        end)
    end)
end

function JsonViewerEvents:loadJsonString(fm, jsonString)
    if fm and fm.components.jsonMemo then
        fm.components.jsonMemo.Lines.Text = jsonString or "{\n}"
        parseMemoContent(fm)
    end
end

function JsonViewerEvents:onReady(fm)
    fm:preLoadJsonString()
end

function JsonViewerEvents:preLoadJsonString(fm)
    if not fm or not fm.form or fm._warmedUp then return end
    fm._warmedUp = true

    local isChildForm = (fm.parent ~= nil)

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
    fm:loadJsonString(staticWarmupJson)

    if isChildForm then
        fm:hide()
        fm.form.Position = "poOwnerFormCenter"
    end
end

function JsonViewerEvents:onBtnAboutClick(fm, sender)
    local aboutFM = LEF.FormFactory:getByName("frmAbout")
    if aboutFM then
        aboutFM:show()
    end
end

return JsonViewerEvents
end)()

local JsonViewerCreator = (function()
local LEF = require("lua-engine-form")
local JsonViewerEvents = JsonViewerEvents

local JsonViewerCreator = setmetatable({}, { __index = LEF.FormCreator })
JsonViewerCreator.__index = JsonViewerCreator

function JsonViewerCreator:build()
    local frmJsonViewer = createForm(false)
    frmJsonViewer.Name = "frmJsonViewer"
    frmJsonViewer.Caption = "Extra: JSON String Viewer"
    frmJsonViewer.Width = 500
    frmJsonViewer.Height = 600

    ---@diagnostic disable-next-line: undefined-global
    local pnlTopBar = createPanel(frmJsonViewer)
    pnlTopBar.Name = "pnlTopBar"
    pnlTopBar.Caption = ""
    pnlTopBar.Parent = frmJsonViewer
    pnlTopBar.Align = alTop
    pnlTopBar.Height = 34
    ---@diagnostic disable-next-line: undefined-global
    pnlTopBar.BevelOuter = bvNone

    ---@diagnostic disable-next-line: undefined-global
    local btnAbout = createButton(pnlTopBar)
    btnAbout.Name = "btnAbout"
    btnAbout.Parent = pnlTopBar
    btnAbout.Caption = "About"
    btnAbout.Align = alRight
    btnAbout.Width = 75

    ---@diagnostic disable-next-line: undefined-global
    local jsonMemo = createMemo(frmJsonViewer)
    jsonMemo.Name = "jsonMemo"
    jsonMemo.Parent = frmJsonViewer
    jsonMemo.Align = alTop
    jsonMemo.Top = pnlTopBar.Height
    jsonMemo.Height = 130
    jsonMemo.Font.Name = "Consolas"
    jsonMemo.Font.Size = 10

    ---@diagnostic disable-next-line: undefined-global
    local treeView = createTreeView(frmJsonViewer)
    treeView.Name = "treeView"
    treeView.Parent = frmJsonViewer
    treeView.Align = alClient
    treeView.ReadOnly = true
    treeView.Font.Size = 10

    return frmJsonViewer
end

function JsonViewerCreator:events()
    return JsonViewerEvents
end

return JsonViewerCreator
end)()

-- Exported FormCreator Classes
return {
    AboutCreator = AboutCreator,
    JsonViewerCreator = JsonViewerCreator
}
