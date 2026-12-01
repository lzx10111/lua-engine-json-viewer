local LEF = require("lua-engine-form")
local AboutEvents = require("AboutEvents")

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