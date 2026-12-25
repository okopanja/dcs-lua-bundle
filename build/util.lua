-- Process and file helpers. Every failure raises an error, which stops the build.
local util = {}

local system32 = os.getenv("SystemRoot") .. "\\System32\\"

function util.quote(value)
  return '"' .. value .. '"'
end

function util.run(command)
  print("> " .. command)
  -- cmd.exe strips the outermost quotes of its command line, so add a pair for it to strip.
  local code = os.execute('"' .. command .. '"')
  if code ~= 0 then
    error("command failed with exit code " .. tostring(code) .. ": " .. command, 0)
  end
end

function util.exists(file)
  local handle = io.open(file, "rb")
  if handle then
    handle:close()
  end
  return handle ~= nil
end

function util.mkdir(dir)
  util.run("if not exist " .. util.quote(dir) .. " mkdir " .. util.quote(dir))
end

function util.removeDir(dir)
  util.run("if exist " .. util.quote(dir) .. " rmdir /s /q " .. util.quote(dir))
end

function util.copy(source, destination)
  util.mkdir(destination:match("^(.*)\\"))
  local input = assert(io.open(source, "rb"))
  local data = input:read("*a")
  input:close()
  local output = assert(io.open(destination, "wb"))
  assert(output:write(data))
  assert(output:close())
end

function util.download(url, destination)
  util.run(string.format('%s -fsSL --retry 3 -o %s %s',
    util.quote(system32 .. "curl.exe"), util.quote(destination), util.quote(url)))
end

function util.unzip(archive, destination)
  util.mkdir(destination)
  util.run(string.format('%s -xf %s -C %s',
    util.quote(system32 .. "tar.exe"), util.quote(archive), util.quote(destination)))
end

return util
