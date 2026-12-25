# Builds the Lua interpreter, then hands over to build.lua for everything else.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$luaVersion = '5.1.5'

if ($env:VSCMD_ARG_TGT_ARCH -ne 'x64') {
    throw 'An x64 MSVC environment is required: run this from an "x64 Native Tools Command Prompt".'
}

$root = Split-Path $PSScriptRoot -Parent
$work = Join-Path $PSScriptRoot 'work'
$luaRoot = Join-Path $work "lua-$luaVersion"

if (Test-Path -LiteralPath $work) {
    Remove-Item -LiteralPath $work -Recurse -Force
}
New-Item -ItemType Directory -Path $work | Out-Null

$archive = Join-Path $work "lua-$luaVersion.tar.gz"
Invoke-WebRequest -Uri "https://www.lua.org/ftp/lua-$luaVersion.tar.gz" -OutFile $archive -UseBasicParsing
# Named explicitly because GNU tar, if it comes first on PATH, treats "C:" as a remote host.
& "$env:SystemRoot\System32\tar.exe" -xzf $archive -C $work
if ($LASTEXITCODE -ne 0) {
    throw "Lua source extraction failed with exit code $LASTEXITCODE."
}

Push-Location -LiteralPath $luaRoot
try {
    & cmd.exe /d /c (Join-Path '..\..\..' 'external\luavs-dcs.bat')
}
finally {
    Pop-Location
}
# The batch file's exit code does not reflect compiler errors, so check its output.
foreach ($file in 'lua.exe', 'lua.dll', 'lua.lib') {
    if (-not (Test-Path -LiteralPath (Join-Path $luaRoot "src\$file"))) {
        throw "Lua build did not produce src\$file."
    }
}

& (Join-Path $luaRoot 'src\lua.exe') (Join-Path $PSScriptRoot 'build.lua') $root $luaRoot
exit $LASTEXITCODE
