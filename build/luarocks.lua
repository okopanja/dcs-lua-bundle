local util = require("util")

local luarocks = {}

function luarocks.install(cfg)
  local name = "luarocks-" .. cfg.luarocks.version .. "-windows-64"
  local archive = cfg.work .. "\\" .. name .. ".zip"
  util.download("https://luarocks.github.io/luarocks/releases/" .. name .. ".zip", archive)
  util.unzip(archive, cfg.luarocks.dir)
  luarocks.exe = cfg.luarocks.dir .. "\\" .. name .. "\\luarocks.exe"

  -- LuaRocks rejects lua.lib as not matching Lua 5.1 unless the version is in its name.
  util.copy(cfg.luaBin .. "\\lua.lib", cfg.luaBin .. "\\lua51.lib")

  local file = assert(io.open(cfg.luarocks.config, "w"))
  assert(file:write(string.format([==[
lua_version = "5.1"
local_cache = [[%s]]
variables = {
   LUA = [[%s\lua.exe]],
   LUA_BINDIR = [[%s]],
   LUA_INCDIR = [[%s]],
   LUA_LIBDIR = [[%s]],
   LUALIB = "lua51.lib",
}
]==], cfg.luarocks.cache, cfg.luaBin, cfg.luaBin, cfg.luaBin, cfg.luaBin)))
  assert(file:close())
end

-- Runs LuaRocks against the generated config, ignoring any per-user LuaRocks setup.
function luarocks.run(cfg, arguments, directory)
  -- Without --lua-dir, LuaRocks only searches PATH for an interpreter.
  local command = string.format('set "LUAROCKS_CONFIG_5_1=%s" && %s %s --lua-version=5.1 %s %s',
    cfg.luarocks.config, util.quote(luarocks.exe), util.quote("--lua-dir=" .. cfg.luaBin),
    util.quote("--tree=" .. cfg.luarocks.tree), arguments)
  if directory then
    command = "cd /d " .. util.quote(directory) .. " && " .. command
  end
  util.run(command)
end

return luarocks
