local luarocks = require("luarocks")

-- Not named cjson.lua, which would clash with the module name of the library itself.
local luacjson = {}

function luacjson.build(cfg)
  -- On Windows LuaRocks only exports luaopen_cjson, so require("cjson.safe") needs its own
  -- export. LD is the one linker variable LuaRocks honours with MSVC.
  luarocks.run(cfg, "install lua-cjson " .. cfg.luacjson.version
    .. ' "LD=link -export:luaopen_cjson_safe"')
end

return luacjson
