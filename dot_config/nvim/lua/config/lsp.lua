-- Reference: :h lsp, :h lsp-defaults, :h vim.lsp.config(), :h vim.lsp.enable()

require("mason").setup({
  PATH = "append",
})

-- Server map: { lsp_config_name, executable_name, mason_package_name }
local servers = {
  { config = "lua_ls",        bin = "lua-language-server",        mason = "lua-language-server" },
  { config = "ts_ls",         bin = "typescript-language-server", mason = "typescript-language-server" },
  { config = "basedpyright",  bin = "basedpyright-langserver",    mason = "basedpyright" },
  { config = "clangd",        bin = "clangd",                     mason = "clangd" },
  { config = "rust_analyzer",  bin = "rust-analyzer",              mason = "rust-analyzer" },
  { config = "gopls",          bin = "gopls",                      mason = "gopls" },
  { config = "marksman",       bin = "marksman",                    mason = "marksman" },
  { config = "markdown_oxide", bin = "markdown-oxide",              mason = "markdown-oxide" },
  { config = "jsonls",         bin = "vscode-json-language-server", mason = "json-lsp" },
  { config = "yamlls",         bin = "yaml-language-server",        mason = "yaml-language-server" },
}

-- Auto-install missing servers via Mason only when not present in system PATH
local mr = require("mason-registry")
mr.refresh(function()
  for _, srv in ipairs(servers) do
    if vim.fn.executable(srv.bin) == 0 then
      local ok, pkg = pcall(mr.get_package, srv.mason)
      if ok and not pkg:is_installed() and not pkg:is_installing() then
        pkg:install()
      end
    end
  end
end)

vim.lsp.config("*", {
  root_markers = { ".git" },
})

local enabled_configs = {}
for _, srv in ipairs(servers) do
  table.insert(enabled_configs, srv.config)
end
vim.lsp.enable(enabled_configs)

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("native_lsp_attach", { clear = true }),
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if not client then
      return
    end

    -- Go to definition / declaration (Neovim only maps <C-]> via tagfunc by default)
    if client:supports_method("textDocument/definition") then
      vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = ev.buf, desc = "LSP: Go to definition" })
    end
    if client:supports_method("textDocument/declaration") then
      vim.keymap.set("n", "gD", vim.lsp.buf.declaration, { buffer = ev.buf, desc = "LSP: Go to declaration" })
    end
    if client:supports_method("textDocument/hover") then
      vim.keymap.set("n", "K", function()
        vim.lsp.buf.hover({ max_width = 80, max_height = 20 })
      end, { buffer = ev.buf, desc = "LSP: Hover documentation" })
    end

    -- Enable native LSP auto-completion (:h vim.lsp.completion)
    -- Use <C-n>/<C-p> to cycle items and <C-y> to confirm selection.
    if client:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
      vim.keymap.set("i", "<C-x><C-o>", vim.lsp.completion.get, { buffer = ev.buf, desc = "LSP: Trigger completion" })
    end

    -- Enable native Inlay Hints if supported by the server (:h vim.lsp.inlay_hint)
    if client:supports_method("textDocument/inlayHint") then
      -- vim.lsp.inlay_hint.enable(true, { bufnr = ev.buf })

      -- Toggle Inlay Hints for the current buffer with `grh` (matches native `gr*` prefix)
      vim.keymap.set("n", "grh", function()
        local enabled = vim.lsp.inlay_hint.is_enabled({ bufnr = ev.buf })
        vim.lsp.inlay_hint.enable(not enabled, { bufnr = ev.buf })
      end, { buffer = ev.buf, desc = "LSP: Toggle inlay hints" })
    end
  end,
})
