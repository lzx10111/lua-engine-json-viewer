local AboutEvents = {}

function AboutEvents:onLblGithubUrlClick(fm, sender)
    ---@diagnostic disable-next-line: undefined-global
    shellExecute("https://github.com/lzx10111/lua-engine-json-viewer")
end

function AboutEvents:onBtnCloseClick(fm, sender)
    fm.form:close()
end

return AboutEvents