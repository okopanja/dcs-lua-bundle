local util = require("util")
local luarocks = require("luarocks")

local luasocket = {}

function luasocket.build(cfg)
  util.run(string.format("git clone --depth 1 --branch %s %s %s",
    cfg.luasocket.tag, cfg.luasocket.repository, util.quote(cfg.luasocket.dir)))
  luarocks.run(cfg, "make " .. cfg.luasocket.rockspec .. " --force", cfg.luasocket.dir)
end

return luasocket
