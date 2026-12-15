# kiri-source-chronicle.nvim

Browse [chronicle.nvim](https://github.com/yukimemi/chronicle.nvim) read and
write history in [kiri.nvim](https://github.com/yukimemi/kiri.nvim), without
Snacks. The empty query lists the most recent paths first. Select with
`<CR>` to open a file.

## Setup

Add this repository and both dependencies to Neovim's `runtimepath`.
`kiri.nvim` must support targets in `pick()`, and disk preview needs a `kiri`
worker that allows file previews for custom items. Configure Chronicle as
usual to start recording history.

```lua
local history = require("kiri_source_chronicle")
vim.keymap.set("n", "mr", history.read, { desc = "Recent reads" })
vim.keymap.set("n", "mw", history.write, { desc = "Recent writes" })
```

`history.read(opts)` and `history.write(opts)` accept the standard kiri
picker options (for example, `{ preview = false }`).

## Test

Set `KIRI_NVIM_RTP` and `CHRONICLE_NVIM_RTP` to the absolute paths of the two
Neovim checkouts, and put the updated `kiri` worker on `PATH` or set `KIRI_BIN`
to its absolute path. From the adapter repository:

```sh
stylua --check .
nvim --headless -u NONE -l tests/smoke.lua
```
