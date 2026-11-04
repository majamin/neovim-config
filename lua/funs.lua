local M = {}

-- Fold text: the first folded line with its treesitter highlighting, followed by
-- the number of folded lines. Returns a list of { text, hl_group } chunks, as
-- described in `:h fold-foldtext`.
function M.foldtext()
  local row = vim.v.foldstart - 1
  local line = vim.api.nvim_buf_get_lines(0, row, row + 1, false)[1] or ""
  local count = { ("  ⋯ %d lines"):format(vim.v.foldend - vim.v.foldstart + 1), "Comment" }

  -- highlight group for every byte of the line, later captures win
  local hl = {}
  local ok, parser = pcall(vim.treesitter.get_parser, 0)
  local query = ok and parser and vim.treesitter.query.get(parser:lang(), "highlights")
  if query then
    local tree = parser:parse({ row, row + 1 })[1]
    for id, node in query:iter_captures(tree:root(), 0, row, row + 1) do
      local name = query.captures[id]
      if not name:find("^_") and name ~= "spell" and name ~= "nospell" then
        local sr, sc, er, ec = node:range()
        local from = sr < row and 0 or sc
        local to = er > row and #line or ec
        for col = from + 1, to do
          hl[col] = "@" .. name
        end
      end
    end
  end

  -- join runs of bytes with the same highlight into chunks, expanding tabs
  local chunks = {}
  local tab = string.rep(" ", vim.bo.tabstop)
  for col = 1, #line do
    local char = line:sub(col, col)
    char = char == "\t" and tab or char
    local last = chunks[#chunks]
    if last and last[2] == hl[col] then
      last[1] = last[1] .. char
    else
      chunks[#chunks + 1] = { char, hl[col] }
    end
  end
  chunks[#chunks + 1] = count
  return chunks
end

-- Is the location list of the current window open?
function M.loclist_is_open()
  return vim.fn.getloclist(0, { winid = 0 }).winid ~= 0
end

-- Save and run ~/.local/bin/compiler on the current file in the background.
-- Errors go to the quickfix list so :cnext jumps through them.
function M.compile()
  vim.cmd("silent write")
  local file = vim.api.nvim_buf_get_name(0)
  local start = vim.uv.hrtime()
  vim.system({ "compiler", file }, { text = true }, function(res)
    vim.schedule(function()
      local secs = (vim.uv.hrtime() - start) / 1e9
      if res.code == 0 then
        vim.notify(("Compiled in %.1fs"):format(secs))
        return
      end
      local lines = vim.split(res.stderr .. res.stdout, "\n", { trimempty = true })
      vim.fn.setqflist({}, " ", { title = "compiler", lines = lines })
      vim.cmd("copen")
      vim.notify("Compile failed", vim.log.levels.ERROR)
    end)
  end)
end

-- One entr watcher per file, so <leader>cw toggles it on and off.
local watchers = {}

-- Recompile the current file whenever it, or any file of the same type in the
-- project, changes. Watching the siblings catches edits to imported files.
function M.compile_watch()
  local file = vim.api.nvim_buf_get_name(0)
  if watchers[file] then
    watchers[file]:kill("sigterm")
    watchers[file] = nil
    vim.notify("Stopped watching " .. vim.fs.basename(file))
    return
  end

  local dir = vim.fs.dirname(file)
  local root = vim.fs.root(file, ".git") or dir
  local ext = file:match("%.([^.]+)$") or ""
  local deps = vim.fs.find(function(name, path)
    return name:match("%." .. vim.pesc(ext) .. "$") and not path:match("/build")
  end, { path = root, type = "file", limit = math.huge })

  vim.cmd("silent write")
  local function report(_, data)
    if data and data ~= "" then
      vim.schedule(function() vim.notify(vim.trim(data), vim.log.levels.WARN) end)
    end
  end
  -- -n because entr has no terminal here
  watchers[file] = vim.system({ "entr", "-n", "compiler", file }, {
    stdin = table.concat(deps, "\n") .. "\n",
    stderr = report,
  }, function()
    watchers[file] = nil
  end)
  vim.notify(("Watching %d .%s file(s) for %s"):format(#deps, ext, vim.fs.basename(file)))
end

vim.api.nvim_create_autocmd("VimLeavePre", {
  callback = function()
    for _, w in pairs(watchers) do
      w:kill("sigterm")
    end
  end,
})

return M
