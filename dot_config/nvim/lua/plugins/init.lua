-- Reference: :h vim.pack, :h vim.pack.add()

vim.pack.add({
  -- Official collection of LSP server configurations (provides runtime lsp/*.lua)
  "https://github.com/neovim/nvim-lspconfig",
  -- Portable package manager for LSP servers, DAP servers, linters, and formatters
  "https://github.com/mason-org/mason.nvim",
  { src = 'https://github.com/code-2026-theme/nvim', name = 'code-2026' },
})
