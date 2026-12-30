local util = require("util")

local bundle = {}

local dlls = {
  -- "cjson.dll",
  -- Built by LuaSocket, but omitted from the distributable.
  -- "mime\\core.dll",
  "socket\\core.dll",
  "ssl.dll",
}

local modules = {
  -- "cjson\\util.lua",
  "ltn12.lua",
  "mime.lua",
  "socket.lua",
  "socket\\ftp.lua",
  "socket\\headers.lua",
  "socket\\http.lua",
  "socket\\smtp.lua",
  "socket\\tp.lua",
  "socket\\url.lua",
  "ssl.lua",
  "ssl\\https.lua",
}

function bundle.stage(cfg)
  for _, dll in ipairs(dlls) do
    util.copy(cfg.luarocks.tree .. "\\lib\\lua\\5.1\\" .. dll, cfg.output .. "\\dll\\" .. dll)
  end
  for _, module in ipairs(modules) do
    util.copy(cfg.luarocks.tree .. "\\share\\lua\\5.1\\" .. module, cfg.output .. "\\lua\\" .. module)
  end
  util.copy(cfg.certificates, cfg.output .. "\\certs\\ca-certificates.crt")
end

function bundle.test(cfg)
  util.run(string.format("%s %s %s",
    util.quote(cfg.luaBin .. "\\lua.exe"),
    util.quote(cfg.root .. "\\build\\smoke_test.lua"),
    util.quote(cfg.output)))
end

return bundle
