-- This file needs to have same structure as nvconfig.lua
-- https://github.com/NvChad/ui/blob/v3.0/lua/nvconfig.lua

---@type ChadrcConfig
local M = {}

-- NOTE: `theme = "..."` and `transparency = ...` are rewritten in place by
-- <leader>uC (picker), <leader>ub (dark/light toggle) and <leader>uT (transparency).
-- Keep them as single lines in exactly this form.
M.base46 = {
  theme = "yoru",
  transparency = false,

  -- <leader>ub flips between these two. Picking a theme with <leader>uC replaces
  -- the currently active slot here, so the pair follows your latest pick.
  theme_toggle = { "yoru", "one_light" },
}

return M
