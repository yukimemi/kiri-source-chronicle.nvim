vim.opt.runtimepath:prepend(vim.fn.getcwd())
vim.opt.runtimepath:append(assert(vim.env.KIRI_NVIM_RTP, "set KIRI_NVIM_RTP"))
vim.opt.runtimepath:append(assert(vim.env.CHRONICLE_NVIM_RTP, "set CHRONICLE_NVIM_RTP"))

local api = vim.api
local kiri = require("kiri")
local history = require("kiri_source_chronicle")
local root = vim.fn.tempname()
vim.fn.mkdir(root, "p")

local function wait_for(label, predicate)
  assert(vim.wait(3000, predicate, 10), "timed out waiting for " .. label)
end

local function wait_for_results(...)
  local expected = { ... }
  wait_for(vim.inspect(expected), function()
    for _, win in ipairs(api.nvim_list_wins()) do
      local buf = api.nvim_win_get_buf(win)
      if vim.bo[buf].filetype == "kiri_results" then
        return vim.deep_equal(api.nvim_buf_get_lines(buf, 0, -1, false), expected)
      end
    end
  end)
end

local function wait_for_preview(line)
  wait_for("preview containing " .. line, function()
    for _, win in ipairs(api.nvim_list_wins()) do
      local buf = api.nvim_win_get_buf(win)
      if vim.b[buf].kiri_preview and api.nvim_buf_get_lines(buf, 0, 1, false)[1] == line then
        return true
      end
    end
  end)
end

local function press(key)
  for _, map in ipairs(api.nvim_buf_get_keymap(0, "n")) do
    if map.lhs:lower() == key:lower() then
      map.callback()
      return
    end
  end
  error("missing picker mapping " .. key)
end

local ok, err = xpcall(function()
  vim.o.columns, vim.o.lines = 140, 40
  local config = root .. "/kiri.toml"
  vim.fn.writefile({ "[history]", "enabled = false" }, config)
  kiri.setup({ bin = vim.env.KIRI_BIN or "kiri", config = config, initial_mode = "normal" })
  local reads, writes = root .. "/reads", root .. "/writes"
  require("chronicle").setup({ enabled = false, read_path = reads, write_path = writes })

  local recent = root .. "/日本語 recent.txt"
  local saved = root .. "/saved.txt"
  local missing = root .. "/missing.txt"
  vim.fn.writefile({ "recent read" }, recent)
  vim.fn.writefile({ "recent write" }, saved)
  vim.fn.writefile({ "", recent, saved }, reads)
  vim.fn.writefile({ saved, missing }, writes)

  history.read()
  wait_for_results(recent, saved)
  wait_for_preview("recent read")
  press("<CR>")
  assert(vim.fn.expand("%:t") == "日本語 recent.txt")

  history.write()
  wait_for_results(saved, missing)
  wait_for_preview("recent write")
  press("<CR>")
  assert(vim.fn.expand("%:t") == "saved.txt")

  vim.fn.writefile({}, writes)
  history.write()
  wait_for_results("No matches")
  press("<C-c>")
end, debug.traceback)
kiri.shutdown()
vim.fn.delete(root, "rf")
assert(ok, err)
print("Chronicle read/write smoke passed")
