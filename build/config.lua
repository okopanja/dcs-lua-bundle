-- Versions and paths of everything built after the Lua interpreter.
return function(root, luaRoot)
  local work = root .. "\\build\\work"
  return {
    openssl = {
      releaseTag = "publish/4.1.1-2",
      signer = "OpenSSL Software Services Czech, s.r.o.",
      dir = work .. "\\openssl",
    },
    luarocks = {
      version = "3.13.0",
      dir = work .. "\\luarocks",
      tree = work .. "\\rocks",
      cache = work .. "\\luarocks-cache",
      config = work .. "\\luarocks-config.lua",
    },
    -- luacjson = {
    --   version = "2.1.0.10-1",
    -- },
    luasocket = {
      repository = "https://github.com/lunarmodules/luasocket.git",
      tag = "v3.1.0",
      rockspec = "rockspecs\\luasocket-3.1.0-1.rockspec",
      dir = work .. "\\luasocket",
    },
    luasec = {
      repository = "https://github.com/lunarmodules/luasec.git",
      tag = "v1.3.2",
      rockspec = "luasec-1.3.2-2.rockspec",
      dir = work .. "\\luasec",
    },
    root = root,
    certificates = root .. "\\certs\\ca-certificates.crt",
    external = root .. "\\external",
    work = work,
    luaBin = luaRoot .. "\\src",
    output = root .. "\\build\\lua-libraries",
  }
end
