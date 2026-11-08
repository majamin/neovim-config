vim.api.nvim_create_autocmd("TextYankPost", {
  group = vim.api.nvim_create_augroup("highlight-yank", { clear = true }),
  callback = function() vim.hl.hl_op() end,
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "qf" },
  callback = function()
    vim.opt_local.wrap = true
  end,
})

-- save and restore folds and cursor per file
local function is_file_buffer(buf)
  return vim.bo[buf].buftype == "" and vim.api.nvim_buf_get_name(buf) ~= ""
end
local views = vim.api.nvim_create_augroup("remember-views", { clear = true })
vim.api.nvim_create_autocmd("BufWinLeave", {
  group = views,
  callback = function(args)
    if is_file_buffer(args.buf) then
      vim.cmd("silent! mkview")
    end
  end,
})
vim.api.nvim_create_autocmd("BufWinEnter", {
  group = views,
  callback = function(args)
    if is_file_buffer(args.buf) then
      vim.cmd("silent! loadview")
    end
  end,
})

-- builtin <CR> in list buffers
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "qf", "nvim-undotree" },
  callback = function(args)
    vim.keymap.set("n", "<CR>", "<CR>", { buf = args.buf })
  end,
})

-- Set `>>` to `%>%` in R and Rmd files
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "r", "rmd" },
  callback = function(args)
    vim.schedule(function()
      if vim.api.nvim_buf_is_valid(args.buf) then
        vim.keymap.set("i", ">>", "%>%", { buf = args.buf })
      end
    end)
  end,
})

-- wrap in prose filetypes
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "markdown", "typst", "asciidoc" },
  callback = function()
    vim.opt_local.wrap = true
  end,
})
