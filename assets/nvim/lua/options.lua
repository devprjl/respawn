require "nvchad.options"

-- LazyVim-flavoured defaults
local o = vim.o
o.relativenumber = true
o.scrolloff = 4
o.sidescrolloff = 8
o.confirm = true
o.wrap = false
o.timeoutlen = 300

-- Zed-like roomy gutter: signs, right-aligned number, then a gap before the code.
-- Built by hand because the builtin %l left-aligns the cursor line's number.
-- Empty when line numbers are off, so the file tree, terminals etc. are unaffected.
function _G.gutter_number()
  local nu, rnu = vim.wo.number, vim.wo.relativenumber
  if not (nu or rnu) then return "" end
  if vim.v.virtnum ~= 0 then return "   " end -- wrapped / virtual lines
  local n = (rnu and (vim.v.relnum > 0 or not nu)) and vim.v.relnum or vim.v.lnum
  return n .. "   "
end
o.numberwidth = 5
o.statuscolumn = "%C%s%=%{v:lua.gutter_number()}"

-- Hide the empty command-line row so the statusline sits on the last terminal row.
-- ui2 (experimental) shows messages in a small floating window instead, which avoids
-- the "Press ENTER" prompts that cmdheight=0 otherwise causes.
o.cmdheight = 0
require("vim._core.ui2").enable { msg = { targets = "msg" } }
