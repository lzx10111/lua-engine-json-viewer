local LEF = require("lua-engine-form")
local Json = require("Json")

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