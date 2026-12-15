local M = {}

local function pick(paths, title, opts)
  local items = {}
  for _, path in ipairs(paths) do
    if path ~= "" then
      items[#items + 1] = { text = path, target = { path = path } }
    end
  end
  require("kiri").pick(items, vim.tbl_extend("keep", opts or {}, { title = title, empty_query_sort = "index:asc" }))
end

function M.read(opts)
  pick(require("chronicle").read(), "Chronicle reads", opts)
end

function M.write(opts)
  pick(require("chronicle").write(), "Chronicle writes", opts)
end

return M
