local LEF = require("lua-engine-form")

local AboutEvents = {}

--- Lifecycle hook invoked automatically during Creator:init() right after the form is built and defaults are applied.
---@param fm FormManager
function AboutEvents:onReady(fm)
    -- Initialization logic here
end

function AboutEvents:onLblGithubUrlClick(fm, sender)
    ---@diagnostic disable-next-line: undefined-global
    shellExecute("https://github.com/lzx10111/lua-engine-json-viewer")
end

function AboutEvents:onBtnCloseClick(fm, sender)
    fm.form:close()
end

return AboutEvents
