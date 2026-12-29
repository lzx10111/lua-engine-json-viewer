local LEF = require("lua-engine-form")
local JsonViewerEvents = require("JsonViewerEvents")

---@class JsonViewerCreator : FormCreator
local JsonViewerCreator = setmetatable({}, { __index = LEF.FormCreator })
JsonViewerCreator.__index = JsonViewerCreator

function JsonViewerCreator:config()
    return {
        -- parent = "frmMain",
        -- container = "pnlWorkspace"
    }
end

function JsonViewerCreator:defaults()
    return {
        -- Component default properties (e.g., lblStatus = { Caption = "Ready" })
    }
end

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
    btnAbout.Left = 1000

    ---@diagnostic disable-next-line: undefined-global
    local btnCopyValue = createButton(pnlTopBar)
    btnCopyValue.Name = "btnCopyValue"
    btnCopyValue.Parent = pnlTopBar
    btnCopyValue.Caption = "Copy Value"
    btnCopyValue.Align = alRight
    btnCopyValue.Width = 85
    btnCopyValue.Left = 900
    btnCopyValue.Enabled = false

    ---@diagnostic disable-next-line: undefined-global
    local btnCopyKey = createButton(pnlTopBar)
    btnCopyKey.Name = "btnCopyKey"
    btnCopyKey.Parent = pnlTopBar
    btnCopyKey.Caption = "Copy Key"
    btnCopyKey.Align = alRight
    btnCopyKey.Width = 80
    btnCopyKey.Left = 800
    btnCopyKey.Enabled = false

    ---@diagnostic disable-next-line: undefined-global
    local lblLoadTime = createLabel(pnlTopBar)
    lblLoadTime.Name = "lblLoadTime"
    lblLoadTime.Parent = pnlTopBar
    lblLoadTime.Caption = ""
    lblLoadTime.Align = alLeft
    lblLoadTime.Layout = "tlCenter"
    lblLoadTime.BorderSpacing.Left = 10
    lblLoadTime.Font.Size = 9
    lblLoadTime.Font.Color = 0x666666

    ---@diagnostic disable-next-line: undefined-global
    local jsonMemo = createMemo(frmJsonViewer)
    jsonMemo.Name = "jsonMemo"
    jsonMemo.Parent = frmJsonViewer
    jsonMemo.Align = alTop
    jsonMemo.Top = pnlTopBar.Height
    jsonMemo.Height = 130
    jsonMemo.Font.Name = "Consolas"
    jsonMemo.Font.Size = 10
    jsonMemo.WordWrap = false
    ---@diagnostic disable-next-line: undefined-global
    jsonMemo.ScrollBars = ssBoth

    ---@diagnostic disable-next-line: undefined-global
    local treeView = createTreeView(frmJsonViewer)
    treeView.Name = "treeView"
    treeView.Parent = frmJsonViewer
    treeView.Align = alClient
    treeView.ReadOnly = true
    treeView.HideSelection = false
    treeView.Font.Size = 10

    return frmJsonViewer
end

function JsonViewerCreator:events()
    return JsonViewerEvents
end

return JsonViewerCreator
