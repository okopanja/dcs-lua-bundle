local luarocks = require("luarocks")

local luasocket = {}

function luasocket.build(cfg)
  luarocks.run(cfg, "install luasocket " .. cfg.luasocket.version)
end

return luasocket
