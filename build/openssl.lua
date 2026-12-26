local util = require("util")

local openssl = {}

local function verifySignature(cfg, file)
  local powershell = os.getenv("SystemRoot") .. "\\System32\\WindowsPowerShell\\v1.0\\powershell.exe"
  -- PSModulePath inherited from pwsh would stop Windows PowerShell from loading the signature cmdlet.
  util.run(string.format('set "PSModulePath=" && %s -NoProfile -NonInteractive -ExecutionPolicy Bypass'
    .. ' -File %s -Path %s -Signer %s', util.quote(powershell),
    util.quote(cfg.root .. "\\build\\verify-signature.ps1"), util.quote(file), util.quote(cfg.openssl.signer)))
end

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
  verifySignature(cfg, installer)
  util.run(string.format("msiexec.exe /a %s /qn TARGETDIR=%s", util.quote(installer), util.quote(dir)))

  for _, file in ipairs({ "include\\openssl\\ssl.h", "lib\\libssl_static.lib", "lib\\libcrypto_static.lib" }) do
    assert(util.exists(dir .. "\\" .. file), "OpenSSL SDK is missing " .. file)
  end
  return dir
end

return openssl
