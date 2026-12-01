package.loaded["lua-engine-form"] = nil
package.loaded["forms_bundle"] = nil

table.insert(package.searchers, 1, function(moduleName)
    local shortName = moduleName:match("([^%.\\/]+)$") or moduleName
    local file = findTableFile(moduleName)
        or findTableFile(moduleName .. ".lua")
        or findTableFile(shortName)
        or findTableFile(shortName .. ".lua")

    if file then
        local stream = file.Stream
        stream.Position = 0
        ---@diagnostic disable-next-line: undefined-global
        local code = readStringLocal(stream.Memory, stream.Size)
        assert(code and #code > 0, "[TableFile Loader] Empty file: " .. shortName)
        return assert(load(code, "@" .. shortName .. ".lua"))
    end
    return "\n\tno TableFile '" .. moduleName .. ".lua'"
end)


local LEF = require("lua-engine-form")
local Forms = require("forms_bundle")
local testJson = [=[
{
  "game": "CyberMod CE",
  "version": 1.42,
  "isAttached": true,
  "player": {
    "name": "Lzx",
    "level": 99,
    "health": 100.5,
    "isGodMode": false,
    "guild": null,
    "position": {
      "x": 1420.8,
      "y": -305.2,
      "z": 54.0
    }
  },
  "inventory": [
    {
      "id": 101,
      "item": "Espada Maestra",
      "quantity": 1,
      "equipped": true
    },
    {
      "id": 205,
      "item": "Pocion de Mana",
      "quantity": 15,
      "equipped": false
    }
  ],
  "activeFlags": [
    "NO_CLIP",
    "INFINITE_AMMO",
    "FAST_RUN"
  ]
}
]=]

LEF.FormFactory:clear()

Forms.JsonViewerCreator:init()
Forms.AboutCreator:init()

LEF.FormFactory:start()
local fm = LEF.FormFactory:getByName("frmJsonViewer")

if fm then
    ---@diagnostic disable-next-line: undefined-field
    fm:loadJsonString(testJson)
end