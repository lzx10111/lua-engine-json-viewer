local AboutEvents = {}

function AboutEvents:onLblGithubUrlClick(fm, sender)
    ---@diagnostic disable-next-line: undefined-global
    shellExecute("https://github.com/lzx10111/lua-json-viewer-form")
end

function AboutEvents:onBtnCloseClick(fm, sender)
    fm.form:close()
end

return AboutEvents