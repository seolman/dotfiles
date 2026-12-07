-- ============================================================================
-- Neovim General Keymaps
-- ============================================================================
-- Loaded after config.globals (mapleader) and config.options.
-- ============================================================================

local map = vim.keymap.set

-- Keep cursor centered when scrolling or jumping between search results
map("n", "<C-d>", "<C-d>zz", { desc = "Scroll half-page down and center" })
map("n", "<C-u>", "<C-u>zz", { desc = "Scroll half-page up and center" })
map("n", "<C-f>", "<C-f>zz", { desc = "Scroll page down and center" })
map("n", "<C-b>", "<C-b>zz", { desc = "Scroll page up and center" })

map("n", "n", "nzzzv", { desc = "Next search result and center" })
map("n", "N", "Nzzzv", { desc = "Previous search result and center" })
map("n", "*", "*zzzv", { desc = "Search word forward and center" })
map("n", "#", "#zzzv", { desc = "Search word backward and center" })
map("n", "G", "Gzz", { desc = "Go to last line and center" })

-- Stay in visual mode when indenting
map("x", "<", "<gv", { desc = "Indent left and keep selection" })
map("x", ">", ">gv", { desc = "Indent right and keep selection" })

-- System clipboard
map({ "n", "x" }, "<leader>y", '"+y', { desc = "Yank to system clipboard" })
map({ "n", "x" }, "<leader>p", '"+p', { desc = "Paste from system clipboard after cursor" })
map({ "n", "x" }, "<leader>P", '"+P', { desc = "Paste from system clipboard before cursor" })

-- Quickfix list
map("n", "<leader>q", function()
  local qf_open = vim.iter(vim.fn.getwininfo()):any(function(win)
    return win.quickfix == 1
  end)
  vim.cmd(qf_open and "cclose" or "copen")
end, { desc = "Toggle quickfix list" })

-- Native search & explorer
map("n", "<leader>e", "<Cmd>edit .<CR>", { desc = "Open directory explorer" })
map("n", "<leader>f", ":find ", { desc = "Find file (fuzzy)" })
map("n", "<leader>b", ":buffer ", { desc = "Switch buffer (fuzzy)" })
map("n", "<leader>/", ":grep! -- ", { desc = "Grep project into quickfix" })
