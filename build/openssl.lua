local util = require("util")

local openssl = {}

-- Extracts the SDK into the work folder and returns its directory. An administrative
-- "install" (/a) only unpacks files: no admin rights and no system-wide changes.
function openssl.install(cfg)
  local version = assert(cfg.openssl.releaseTag:match("^publish/(%d+%.%d+%.%d+)%-%d+$"),
    "unexpected OpenSSL release tag: " .. cfg.openssl.releaseTag)
  local name = "OpenSSL-x64-VS-" .. version .. ".msi"
  local installer = cfg.work .. "\\" .. name
  local dir = cfg.openssl.dir

  util.download("https://github.com/openssl/installer/releases/download/"
    .. cfg.openssl.releaseTag .. "/" .. name, installer)
  util.run(string.format("msiexec.exe /a %s /qn TARGETDIR=%s", util.quote(installer), util.quote(dir)))

  for _, file in ipairs({ "include\\openssl\\ssl.h", "lib\\libssl_static.lib", "lib\\libcrypto_static.lib" }) do
    assert(util.exists(dir .. "\\" .. file), "OpenSSL SDK is missing " .. file)
  end
  return dir
end

return openssl
