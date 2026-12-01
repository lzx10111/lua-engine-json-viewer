local LEF = require("lua-engine-form")
local JsonViewerEvents = require("JsonViewerEvents")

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