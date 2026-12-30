-- Loads the staged bundle and performs a certificate-verified HTTPS request.
-- Usage: lua.exe build\\smoke_test.lua <bundle directory>
local root = assert(arg[1], "bundle directory argument is required")

-- Only the staged files are searched, so nothing from the build tree can leak in.
package.path = root .. "\\lua\\?.lua"
package.cpath = root .. "\\dll\\?.dll"

local socket = require("socket")
local ltn12 = require("ltn12")
local ssl = require("ssl")
local https = require("ssl.https")

local ok, code = https.request({
  url = "https://www.lua.org/",
  sink = ltn12.sink.null(),
  verify = "peer",
  cafile = root .. "\\certs\\ca-certificates.crt",
})
assert(ok and code == 200, "HTTPS request failed: " .. tostring(code))

print("OK: " .. socket._VERSION .. ", LuaSec " .. ssl._VERSION .. ", verified HTTPS 200")
