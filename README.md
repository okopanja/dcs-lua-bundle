# dcs-lua-bundle

Self-contained build of the Lua libraries used by DCS:World add-ons:

- **LuaSocket** 3.1.0 (networking extension)
- **LuaSec** 1.3.2 (TLS/SSL over LuaSocket, statically linked against OpenSSL)
- ~~**lua-cjson** 2.1.0.10 (JSON encoding and decoding)~~
- **CA certificates** bundle (`ca-certificates.crt`)

The libraries are built for 64-bit Lua 5.1.5 and released as a versioned zip so
any of your other projects can consume the exact same pre-built DLLs and Lua
modules.

## Why this repo

The Lua-library build used to live inside the DataLink workflow. This repository
hosts the build so it can run on its own and the resulting bundle can be
downloaded by other repos instead of being rebuilt for every release.

## Build system layout

PowerShell only compiles the Lua interpreter. That interpreter then runs the rest
of the build, which is written in Lua.

| File | Purpose |
|------|---------|
| `build/bootstrap.ps1` | Downloads and compiles Lua 5.1.5, then runs `build.lua`. |
| `build/build.lua` | Runs the steps below in order. |
| `build/config.lua` | Versions and paths of everything except Lua itself. |
| `build/openssl.lua` | Downloads the OpenSSL SDK, checks its signature and unpacks it. |
| `build/verify-signature.ps1` | Checks the Authenticode signature of a downloaded file. |
| `build/luarocks.lua` | Downloads LuaRocks, writes its config and runs it. |
| `build/luasocket.lua`, `build/luasec.lua` | Build the three libraries. |
| `build/bundle.lua` | Stages the output and runs the smoke test. |
| `build/util.lua` | Command and file helpers. |
| `build/smoke_test.lua` | Loads the staged libraries and makes a verified HTTPS request. |
| `.github/workflows/build.yml` | Reusable workflow that builds and uploads the bundle. |
| `.github/workflows/release.yml` | On a `v*` tag, builds and publishes a GitHub release. |
| `external/` | MSVC build script and LuaSec rockspec. |
| `certs/` | CA certificate bundle shipped with the libraries. |

## Local build

Needs Visual Studio with the C++ tools, Git and an internet connection. From an
**x64 Native Tools Command Prompt**, in the repository root:

```bat
powershell -ExecutionPolicy Bypass -File build\\bootstrap.ps1
```

The result is written to `build\\lua-libraries\\`. Everything downloaded or
compiled along the way stays in `build\\work\\`, which is recreated on every run.
No admin rights are needed, and existing Lua, LuaRocks and OpenSSL installations
are left alone.

## Consuming the bundle

Download `dcs-lua-bundle-<version>-windows-x64.zip` from the releases page and
copy its folders into your mod:

- `dll/` - `ssl.dll`, `socket/core.dll`
- `lua/` - LuaSocket and LuaSec Lua modules (`mime.lua` is included, but its native `mime/core.dll` is not)
- `certs/` - `ca-certificates.crt`

The LuaSocket build still produces `mime/core.dll`, but it is not staged in the
bundle or included in release zips.

## Verifying provenance

The release zip and the files inside it carry
[artifact attestations](https://docs.github.com/en/actions/concepts/security/artifact-attestations).
Check a download with the GitHub CLI:

```powershell
gh attestation verify dcs-lua-bundle-<version>-windows-x64.zip --repo okopanja/dcs-lua-bundle
```

The same command works for an extracted file, such as `dll\\ssl.dll`. Pull request
builds are not attested.

## Releasing

```powershell
git tag v<version>
git push origin v<version>
```

## CI

A workflow can also build the bundle itself:

```yaml
jobs:
  build-lua-libraries:
    uses: okopanja/dcs-lua-bundle/.github/workflows/build.yml@main
    permissions:
      contents: read
      id-token: write
      attestations: write
```

The `lua-libraries-windows-x64` artifact holds the same `dll/`, `lua/` and
`certs/` folders. All three permissions are required, otherwise GitHub rejects
the workflow.

Attestations made this way are stored in the calling repository. Verify them with:

```powershell
gh attestation verify <file> --repo <owner>/<caller> --signer-workflow okopanja/dcs-lua-bundle/.github/workflows/build.yml
```

## License

The bundled libraries carry their own licenses (Lua: MIT/ZLib, LuaSocket: MIT,
LuaSec: MIT, OpenSSL: OpenSSL). See the individual project READMEs for details.
