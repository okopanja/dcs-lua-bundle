-- Builds and tests the bundle. Started by bootstrap.ps1 as:
--   lua.exe build.lua <repository root> <built Lua source root>
local root = assert(arg[1], "repository root argument is required")
local luaRoot = assert(arg[2], "Lua root argument is required")

package.path = root .. "\\build\\?.lua;" .. package.path
io.stdout:setvbuf("no")

local cfg = require("config")(root, luaRoot)
local util = require("util")
local openssl = require("openssl")
local luarocks = require("luarocks")
local luasocket = require("luasocket")
local luasec = require("luasec")
-- local luacjson = require("luacjson")
local bundle = require("bundle")

util.removeDir(cfg.output)

local opensslDir = openssl.install(cfg)
luarocks.install(cfg)
luasocket.build(cfg)
luasec.build(cfg, opensslDir)
-- luacjson.build(cfg)
bundle.stage(cfg)
bundle.test(cfg)

print("Bundle ready in " .. cfg.output)
