# kiri-source-chronicle.nvim

Browse [chronicle.nvim](https://github.com/yukimemi/chronicle.nvim) read and
write history in [kiri.nvim](https://github.com/yukimemi/kiri.nvim). The empty
query lists the most recent paths first. Select with `<CR>` to open a file.

## Migration to Kiri named sources

This adapter is retired. [Kiri v0.13.0](https://github.com/yukimemi/kiri/releases/tag/v0.13.0)
and [kiri.nvim v0.4.0](https://github.com/yukimemi/kiri.nvim/releases/tag/v0.4.0)
can browse Chronicle history without it. Upgrade the Kiri executable before
adding `[sources]`: older workers cannot load the new configuration.

Keep `chronicle.nvim` installed and configured to record history. In Kiri's
`config.toml`, register the two files Chronicle already writes:

```toml
[sources.chronicle_read]
kind = "path_list"
file = "~/.local/state/nvim/chronicle/read"

[sources.chronicle_write]
kind = "path_list"
file = "~/.local/state/nvim/chronicle/write"

[pickers.chronicle_read.sorter]
empty_query_order = "index:asc"

[pickers.chronicle_write.sorter]
empty_query_order = "index:asc"
```

Replace `file` with your Chronicle `read_path` and `write_path`. The paths
above are typical Linux defaults; Chronicle's default directory is
`vim.fn.stdpath("state") .. "/chronicle"`.

Run `kiri pick chronicle_read` or `kiri pick chronicle_write` in a terminal.
In Neovim, run `:KiriPick chronicle_read` or `:KiriPick chronicle_write`, or
replace the old adapter mappings with:

```lua
vim.keymap.set("n", "mr", "<Cmd>KiriPick chronicle_read<CR>", { desc = "Recent reads" })
vim.keymap.set("n", "mw", "<Cmd>KiriPick chronicle_write<CR>", { desc = "Recent writes" })
```

After confirming both pickers work, remove `kiri-source-chronicle.nvim` from
your plugin manager. Existing history files do not need to be migrated.

## Legacy setup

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
