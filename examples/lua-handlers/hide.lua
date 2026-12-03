-- Sandbox handler: hide every .env* file in the working directory from the agent.
-- Reads the live directory, which a static rule cannot.
local ev = vim.json.decode(io.read("*a"))
local hide = {}
for f in vim.fs.dir(ev.cwd) do
  if f:match("^%.env") then hide[#hide + 1] = ev.cwd .. "/" .. f end
end
io.write(vim.json.encode({ fs = { deny_read = hide } }))
