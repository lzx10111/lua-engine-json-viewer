package.path = "./src/lib/?.lua;./src/lib/?/init.lua;./dist/?.lua;./dist/?/init.lua;" .. package.path

local LEF = require("lua-engine-form")
local Forms = require("lua-engine-json-viewer")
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

local JsonViewerFM = Forms.JsonViewerCreator:init()
Forms.AboutCreator:init()

LEF.FormFactory:start()

-- JsonViewerFM.actions:loadJson(testJson)
JsonViewerFM.actions:loadJsonFromFile("data/2026-12-27_20-09-10_France_vs_Germany_pes6-match-statistics.json")