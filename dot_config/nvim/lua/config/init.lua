-- Base configuration module
-- Load globals (mapleader, netrw, etc.) first before options, keymaps, or plugins
require("config.globals")
require("config.options")
require("config.find")
require("config.keymaps")
require("config.ui")
require("config.image")
require("plugins")
require("config.colorscheme")
require("config.lsp")
