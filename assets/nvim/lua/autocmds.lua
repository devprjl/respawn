require "nvchad.autocmds"

-- Reload buffers changed on disk by other programs (e.g. Claude Code in another terminal),
-- even while nvim is unfocused. Gitsigns updates its signs when the buffer reloads.
-- Buffers with unsaved edits are not overwritten: nvim asks first.
vim.o.autoread = true
local reload_timer = vim.uv.new_timer()
reload_timer:start(1000, 1000, vim.schedule_wrap(function()
  -- :checktime is not allowed in the command-line window or while typing a command
  if vim.fn.mode() ~= "c" and vim.fn.getcmdwintype() == "" then
    vim.cmd "checktime"
  end
end))

-- Quickfix / location lists: wrap long lines (wrap is off globally) so diagnostics read in full.
vim.api.nvim_create_autocmd("FileType", {
  pattern = "qf",
  callback = function() vim.opt_local.wrap = true end,
})
