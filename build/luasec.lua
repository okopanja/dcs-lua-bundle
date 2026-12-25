local util = require("util")
local luarocks = require("luarocks")

local luasec = {}

function luasec.build(cfg, opensslDir)
  util.run(string.format("git clone --depth 1 --branch %s %s %s",
    cfg.luasec.tag, cfg.luasec.repository, util.quote(cfg.luasec.dir)))
  util.copy(cfg.external .. "\\" .. cfg.luasec.rockspec,
    cfg.luasec.dir .. "\\" .. cfg.luasec.rockspec)
  luarocks.run(cfg,
    "make " .. cfg.luasec.rockspec .. " " .. util.quote("OPENSSL_DIR=" .. opensslDir) .. " --force",
    cfg.luasec.dir)
end

return luasec
