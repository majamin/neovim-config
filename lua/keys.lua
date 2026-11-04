local M = {}

local loclist_is_open = require("funs").loclist_is_open

M.non_plugin_maps = {
  -- stylua: ignore start
  { "j", "gj" },
  { "k", "gk" },
  -- incremental selection uses the builtin an/in (treesitter, with LSP fallback)
  -- (]n and [n select the next and previous sibling node in visual mode)
  { "<CR>", "van", desc = "Start incremental selection", mode = "n", remap = true },
  { "<CR>", "an",  desc = "Expand selection",            mode = "x", remap = true },
  { "<BS>", "in",  desc = "Shrink selection",            mode = "x", remap = true },
  { "<Esc>", "<cmd>nohlsearch<CR>", desc = "Clear search highlight" },
  { "<F2>", function () vim.cmd(":wa|mksession!|mkview") end, desc = "Save session and files", },
  { "<F3>", function () vim.cmd(":so Session.vim|loadview") end, desc = "Load session", },
  { "<F4>", ":setlocal spell!<CR>", desc = "Toggle spellcheck" },
  { "<", "<gv", desc = "Outdent with reselection", mode = "x" },
  { ">", ">gv", desc = "Indent with reselection",  mode = "x" },
  { "<C-w>b", "<cmd>bdelete<CR>", desc = "Close buffer" },
  -- buffy maps <Tab>, which alone also captures <C-i>, so map <C-i> to itself to keep jumping forward.
  -- This needs a terminal that sends Ctrl+I separately (Ghostty, foot, tmux 3.5+ with extended-keys)
  { "<C-i>", "<C-i>", desc = "Jump forward" },
  { "<leader>d", function()
    if loclist_is_open() then
      vim.cmd("lclose")
    else
      vim.diagnostic.setloclist({ open = true })
    end
  end, desc = "Toggle location list diagnostics", icon = "", },
  { "<leader>D", function()
    vim.diagnostic.enable(not vim.diagnostic.is_enabled())
  end, desc = "Toggle diagnostics visibility" },
  { "U", "<cmd>Undotree<CR>", desc = "Toggle undo tree", icon = "⎌" },
  { "<leader>e", function() vim.ui.open(vim.fn.getcwd()) end, desc = "Open file explorer", icon = "󱢴" },
  { "<leader>c", group = "Compile", icon = "" },
  { "<leader>cc", function() require("funs").compile() end, desc = "Compile document" },
  { "<leader>cw", function() require("funs").compile_watch() end, desc = "Toggle compile on change (entr)" },
  { "<leader>co", function()
    vim.system({ "compiler", "-o", vim.api.nvim_buf_get_name(0) })
  end, desc = "Open compiled document" },
  { "<leader>i", icon = "", group = "Paste images" },
  { "gl", group = "LSP", mode = { "n", "x" } },
  { "gh", group = "Git", mode = { "n", "x" } },
  -- fugitive, alongside the gitsigns hunk maps under gh (g? lists the keys in the status window)
  { "ghg", "<cmd>Git<CR>",               desc = "Status (fugitive, g? for keys)" },
  { "ghc", "<cmd>Git commit<CR>",        desc = "Commit" },
  { "ghl", "<cmd>Git log --oneline<CR>", desc = "Log" },
  { "gha", "<cmd>Git blame<CR>",         desc = "Blame file" },
  { "ghP", "<cmd>Git push<CR>",          desc = "Push" },
  { "<leader>ii", ':r!imaging.sh . <CR><CR>', desc = "Images in current project", },
  { "<leader>ip", ':r!imaging.sh ${SCREENSHOT_DIR} ${HOME}/Downloads ${HOME}/Pictures <CR><CR>', desc = "Screenshots", },
  -- stylua: ignore end
}

-- Descriptions for the builtin fold commands under z. The which-key popup lists
-- them in this order, so the open, close and toggle commands sit together.
M.fold_maps = {
  -- stylua: ignore start
  { "za", desc = "Toggle fold" },
  { "zA", desc = "Toggle fold recursively" },
  { "zi", desc = "Toggle folding on/off" },
  { "zo", desc = "Open fold" },
  { "zO", desc = "Open fold recursively" },
  { "zv", desc = "Open folds to show cursor line" },
  { "zr", desc = "Open one more level everywhere" },
  { "zR", desc = "Open all folds" },
  { "zc", desc = "Close fold" },
  { "zC", desc = "Close fold recursively" },
  { "zm", desc = "Close one more level everywhere" },
  { "zM", desc = "Close all folds" },
  { "zx", desc = "Reset folds and show cursor line" },
  { "zj", desc = "Move to start of next fold" },
  { "zk", desc = "Move to end of previous fold" },
  { "zf", desc = "Create fold (manual/marker)" },
  { "zd", desc = "Delete fold (manual/marker)" },
  { "zD", desc = "Delete folds recursively (manual/marker)" },
  { "zE", desc = "Delete all folds (manual/marker)" },
  -- stylua: ignore end
}

-- Do not remove - it ensures custom snippet jump binds hold
pcall(vim.keymap.del, { "i", "s" }, "<Tab>")
pcall(vim.keymap.del, { "i", "s" }, "<S-Tab>")

return M
