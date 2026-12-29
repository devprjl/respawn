local options = {
  formatters_by_ft = {
    lua = { "stylua" },
    prisma = { lsp_format = "prefer" }, -- prismals formats via prisma-fmt
    -- css = { "prettier" },
    -- html = { "prettier" },
  },

  -- format_on_save = {
  --   -- These options will be passed to conform.format()
  --   timeout_ms = 500,
  --   lsp_fallback = true,
  -- },
}

return options
