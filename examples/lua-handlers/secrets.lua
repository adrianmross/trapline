-- Pre handler for `git commit`: refuse when the staged diff adds a credential.
local ev = vim.json.decode(io.read("*a"))

local SHAPES = {
  { "AKIA" .. ("[%u%d]"):rep(16), "AWS access key" },
  { "ghp_" .. ("%w"):rep(36), "GitHub token" },
  { "%-%-%-%-%-BEGIN [%u ]*PRIVATE KEY%-%-%-%-%-", "private key" },
}

local function staged_secret()
  local r = vim.system({ "git", "diff", "--cached", "-U0" }, { cwd = ev.cwd, text = true }):wait()
  if r.code ~= 0 then return end
  local file, line
  for l in r.stdout:gmatch("[^\n]+") do
    local f = l:match("^%+%+%+ b/(.+)")
    local n = l:match("^@@ %-%S+ %+(%d+)")
    if f then file = f
    elseif n then line = tonumber(n)
    elseif l:sub(1, 1) == "+" then
      for _, s in ipairs(SHAPES) do
        if l:find(s[1]) then return file, line, s[2] end
      end
      line = line + 1
    end
  end
end

local d = { fired = { "secrets.lua" } }
if ev.phase == "pre" and ev.tool == "git" and ev.args[1] == "commit" then
  local f, n, what = staged_secret()
  if f then
    d.proceed = false
    d.messages = { { level = "warn", text = ("%s staged at %s:%d. Unstage it (git restore --staged %s), move the value to an ignored file and read it from the environment."):format(what, f, n, f) } }
  end
end
io.write(vim.json.encode(d))
