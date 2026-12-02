# Lua handlers

Handlers that read live repo state, which a declarative rule cannot. Each reads
an Event as JSON on stdin and prints a Decision as JSON. They run under
`nvim --clean -l`, which ships `vim.json`, `vim.system` and `vim.fs`.

- `secrets.lua` (phase `pre`, tool `git`): blocks `git commit` when the staged
  diff adds an AWS key, GitHub token or private key.
- `hide.lua` (phase `sandbox`): adds every `.env*` in the working directory to
  `deny_read`, so `trapline run` hides it from the process.

`config.toml` wires both. Run from the repo root so the relative paths resolve,
or make them absolute. A handler that fails or times out warns and never blocks.
Each match spawns `nvim`, so keep `timeout_ms` generous.
