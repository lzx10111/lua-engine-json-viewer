package.path = "./src/lib/?.lua;./src/lib/?/init.lua;./dist/?.lua;./dist/?/init.lua;" .. package.path

local LEF = require("lua-engine-form")
local Forms = require("lua-engine-json-viewer")

LEF.FormFactory:clear()

local JsonViewerFM = Forms.JsonViewerCreator:init()
Forms.AboutCreator:init()

LEF.FormFactory:start()

-- JsonViewerFM.actions:loadJson(testJson)
JsonViewerFM.actions:loadJsonFromFile("data/2026-12-27_20-09-10_France_vs_Germany_pes6-match-statistics.json")