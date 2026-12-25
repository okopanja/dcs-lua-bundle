-- Loads the staged bundle and performs a certificate-verified HTTPS request.
-- Usage: lua.exe build\smoke_test.lua <bundle directory>
local root = assert(arg[1], "bundle directory argument is required")

-- Only the staged files are searched, so nothing from the build tree can leak in.
package.path = root .. "\\lua\\?.lua"
package.cpath = root .. "\\dll\\?.dll"

local socket = require("socket")
local ltn12 = require("ltn12")
local mime = require("mime")
local ssl = require("ssl")
local https = require("ssl.https")

assert(mime.b64("dcs") == "ZGNz", "mime.core returned a wrong base64 value")

local cjson = require("cjson")
require("cjson.util")
local decoded = cjson.decode(cjson.encode({ name = "dcs", values = { 1, 2.5, true } }))
assert(decoded.name == "dcs" and decoded.values[2] == 2.5 and decoded.values[3] == true,
  "cjson did not round-trip a table")
assert(require("cjson.safe").decode("{") == nil, "cjson.safe did not return nil for invalid JSON")

local ok, code = https.request({
  url = "https://www.lua.org/",
  sink = ltn12.sink.null(),
  verify = "peer",
  cafile = root .. "\\certs\\ca-certificates.crt",
})
assert(ok and code == 200, "HTTPS request failed: " .. tostring(code))

print("OK: " .. socket._VERSION .. ", LuaSec " .. ssl._VERSION .. ", lua-cjson " .. cjson._VERSION
  .. ", verified HTTPS 200")
