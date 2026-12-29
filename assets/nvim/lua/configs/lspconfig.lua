require("nvchad.configs.lspconfig").defaults()

-- Popup (<leader>cd, ]d, [d) wraps the full message and names its source (e.g. "ts").
vim.diagnostic.config { float = { border = "single", source = true } }

-- Servers installed through Mason are enabled automatically by mason-lspconfig
-- (see plugins/init.lua). List here only servers that come from outside Mason.
vim.lsp.enable { "clangd" } -- Apple's clangd from Xcode tools

-- read :h vim.lsp.config for changing options of lsp servers
