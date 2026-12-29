-- LazyVim-style keymaps on top of NvChad's UI/plugins.
-- NvChad's default mappings (nvchad.mappings) are intentionally NOT loaded,
-- so <leader>x, <leader>h, <leader>v, <tab> etc. don't clash with LazyVim's layout.

local map = vim.keymap.set
local tb = function() return require "nvchad.tabufline" end
local tele = function(cmd, opts)
  return function() require("telescope.builtin")[cmd](opts or {}) end
end

-- better up/down on wrapped lines
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { desc = "Down", expr = true, silent = true })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { desc = "Up", expr = true, silent = true })

-- windows
map("n", "<C-h>", "<C-w>h", { desc = "Go to Left Window" })
map("n", "<C-j>", "<C-w>j", { desc = "Go to Lower Window" })
map("n", "<C-k>", "<C-w>k", { desc = "Go to Upper Window" })
map("n", "<C-l>", "<C-w>l", { desc = "Go to Right Window" })
-- resize: Ctrl+arrows are taken by macOS (Mission Control/Spaces) and every ⌥+hjkl combo by OmniWM,
-- so direct resize lives on Shift+arrows and hjkl goes through a resize mode.
map("n", "<S-Up>", "<cmd>resize +2<cr>", { desc = "Increase Window Height" })
map("n", "<S-Down>", "<cmd>resize -2<cr>", { desc = "Decrease Window Height" })
map("n", "<S-Left>", "<cmd>vertical resize -2<cr>", { desc = "Decrease Window Width" })
map("n", "<S-Right>", "<cmd>vertical resize +2<cr>", { desc = "Increase Window Width" })
-- same directions as OmniWM's ⌃⌥ hjkl: l/h grow/shrink width, j/k grow/shrink height
map("n", "<leader>wr", function()
  local steps = { h = "vertical resize -2", l = "vertical resize +2", j = "resize +2", k = "resize -2" }
  while true do
    vim.api.nvim_echo({ { "-- RESIZE --  h/l width, j/k height, any other key exits" } }, false, {})
    vim.cmd "redraw"
    local cmd = steps[vim.fn.getcharstr()]
    if not cmd then break end
    vim.cmd(cmd)
  end
  vim.api.nvim_echo({ { "" } }, false, {})
end, { desc = "Resize Mode (hjkl)" })
map("n", "<leader>-", "<C-W>s", { desc = "Split Window Below" })
map("n", "<leader>|", "<C-W>v", { desc = "Split Window Right" })
map("n", "<leader>wd", "<C-W>c", { desc = "Delete Window" })

-- move lines
map("n", "<A-j>", "<cmd>execute 'move .+' . v:count1<cr>==", { desc = "Move Down" })
map("n", "<A-k>", "<cmd>execute 'move .-' . (v:count1 + 1)<cr>==", { desc = "Move Up" })
map("i", "<A-j>", "<esc><cmd>m .+1<cr>==gi", { desc = "Move Down" })
map("i", "<A-k>", "<esc><cmd>m .-2<cr>==gi", { desc = "Move Up" })
map("v", "<A-j>", ":<C-u>execute \"'<,'>move '>+\" . v:count1<cr>gv=gv", { desc = "Move Down" })
map("v", "<A-k>", ":<C-u>execute \"'<,'>move '<-\" . (v:count1 + 1)<cr>gv=gv", { desc = "Move Up" })

-- buffers (NvChad tabufline)
map("n", "<S-h>", function() tb().prev() end, { desc = "Prev Buffer" })
map("n", "<S-l>", function() tb().next() end, { desc = "Next Buffer" })
map("n", "[b", function() tb().prev() end, { desc = "Prev Buffer" })
map("n", "]b", function() tb().next() end, { desc = "Next Buffer" })
map("n", "<leader>bb", "<cmd>e #<cr>", { desc = "Switch to Other Buffer" })
map("n", "<leader>`", "<cmd>e #<cr>", { desc = "Switch to Other Buffer" })
map("n", "<leader>bd", function() tb().close_buffer() end, { desc = "Delete Buffer" })
map("n", "<leader>bo", function() tb().closeAllBufs(false) end, { desc = "Delete Other Buffers" })
map("n", "<leader>bD", "<cmd>bd<cr>", { desc = "Delete Buffer and Window" })

-- general
map("i", "jk", "<Esc>", { desc = "Exit Insert Mode" })
map({ "i", "n", "s" }, "<esc>", function()
  vim.cmd "noh"
  return "<esc>"
end, { expr = true, desc = "Escape and Clear hlsearch" })
map("n", "n", "'Nn'[v:searchforward].'zv'", { expr = true, desc = "Next Search Result" })
map({ "x", "o" }, "n", "'Nn'[v:searchforward]", { expr = true, desc = "Next Search Result" })
map("n", "N", "'nN'[v:searchforward].'zv'", { expr = true, desc = "Prev Search Result" })
map({ "x", "o" }, "N", "'nN'[v:searchforward]", { expr = true, desc = "Prev Search Result" })
map({ "i", "x", "n", "s" }, "<C-s>", "<cmd>w<cr><esc>", { desc = "Save File" })
map("x", "<", "<gv")
map("x", ">", ">gv")
map("n", "gco", "o<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>", { desc = "Add Comment Below" })
map("n", "gcO", "O<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>", { desc = "Add Comment Above" })
map("n", "<leader>l", "<cmd>Lazy<cr>", { desc = "Lazy" })
map("n", "<leader>fn", "<cmd>enew<cr>", { desc = "New File" })
map("n", "<leader>qq", "<cmd>qa<cr>", { desc = "Quit All" })
map("n", "<leader>ui", vim.show_pos, { desc = "Inspect Pos" })
map("n", "<leader>cm", "<cmd>Mason<cr>", { desc = "Mason" })
map({ "n", "x" }, "<leader>cf", function()
  require("conform").format { lsp_fallback = true }
end, { desc = "Format" })

-- quickfix / location list
map("n", "<leader>xl", "<cmd>lopen<cr>", { desc = "Location List" })
map("n", "<leader>xq", "<cmd>copen<cr>", { desc = "Quickfix List" })
map("n", "[q", "<cmd>cprev<cr>", { desc = "Previous Quickfix" })
map("n", "]q", "<cmd>cnext<cr>", { desc = "Next Quickfix" })

-- diagnostics
local diag = function(next, severity)
  return function()
    vim.diagnostic.jump { count = next and 1 or -1, float = true, severity = severity and vim.diagnostic.severity[severity] }
  end
end
map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Line Diagnostics" })
-- every diagnostic in a list you can scroll and <cr> to jump (full messages, wrapped)
map("n", "<leader>xx", function() vim.diagnostic.setloclist { title = "Buffer Diagnostics" } end, { desc = "Buffer Diagnostics (list)" })
map("n", "<leader>xX", function() vim.diagnostic.setqflist { title = "All Diagnostics" } end, { desc = "All Diagnostics (list)" })
map("n", "]d", diag(true), { desc = "Next Diagnostic" })
map("n", "[d", diag(false), { desc = "Prev Diagnostic" })
map("n", "]e", diag(true, "ERROR"), { desc = "Next Error" })
map("n", "[e", diag(false, "ERROR"), { desc = "Prev Error" })
map("n", "]w", diag(true, "WARN"), { desc = "Next Warning" })
map("n", "[w", diag(false, "WARN"), { desc = "Prev Warning" })

-- explorer (nvim-tree)
map("n", "<leader>e", "<cmd>NvimTreeToggle<cr>", { desc = "Explorer" })
map("n", "<leader>E", "<cmd>NvimTreeFindFileToggle<cr>", { desc = "Explorer (reveal file)" })

-- finder (telescope, LazyVim telescope-extra layout)
map("n", "<leader><space>", tele "find_files", { desc = "Find Files" })
map("n", "<leader>,", tele("buffers", { sort_mru = true, sort_lastused = true }), { desc = "Switch Buffer" })
map("n", "<leader>/", tele "live_grep", { desc = "Grep" })
map("n", "<leader>:", tele "command_history", { desc = "Command History" })
map("n", "<leader>fb", tele("buffers", { sort_mru = true, sort_lastused = true }), { desc = "Buffers" })
map("n", "<leader>fc", tele("find_files", { cwd = vim.fn.stdpath "config" }), { desc = "Find Config File" })
map("n", "<leader>ff", tele "find_files", { desc = "Find Files" })
map("n", "<leader>fF", tele("find_files", { hidden = true, no_ignore = true, find_command = { "rg", "--files", "--color=never" } }), { desc = "Find Files (all)" })
map("n", "<leader>fg", tele "git_files", { desc = "Find Files (git-files)" })
map("n", "<leader>fr", tele "oldfiles", { desc = "Recent" })
map("n", "<leader>gc", tele "git_commits", { desc = "Commits" })
map("n", "<leader>gs", tele "git_status", { desc = "Status" })
map("n", '<leader>s"', tele "registers", { desc = "Registers" })
map("n", "<leader>sa", tele "autocommands", { desc = "Auto Commands" })
map("n", "<leader>sb", tele "current_buffer_fuzzy_find", { desc = "Buffer" })
map("n", "<leader>sc", tele "command_history", { desc = "Command History" })
map("n", "<leader>sC", tele "commands", { desc = "Commands" })
map("n", "<leader>sd", tele("diagnostics", { bufnr = 0 }), { desc = "Document Diagnostics" })
map("n", "<leader>sD", tele "diagnostics", { desc = "Workspace Diagnostics" })
map("n", "<leader>sg", tele "live_grep", { desc = "Grep" })
map("n", "<leader>sh", tele "help_tags", { desc = "Help Pages" })
map("n", "<leader>sH", tele "highlights", { desc = "Search Highlight Groups" })
map("n", "<leader>sk", tele "keymaps", { desc = "Key Maps" })
map("n", "<leader>sM", tele "man_pages", { desc = "Man Pages" })
map("n", "<leader>sm", tele "marks", { desc = "Jump to Mark" })
map("n", "<leader>so", tele "vim_options", { desc = "Options" })
map("n", "<leader>sR", tele "resume", { desc = "Resume" })
map("n", "<leader>sw", tele("grep_string", { word_match = "-w" }), { desc = "Word" })
map("x", "<leader>sw", tele "grep_string", { desc = "Selection" })
map("n", "<leader>ss", tele "lsp_document_symbols", { desc = "Goto Symbol" })
map("n", "<leader>sS", tele "lsp_dynamic_workspace_symbols", { desc = "Goto Symbol (Workspace)" })

-- LSP (buffer-local, on attach)
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local function bmap(mode, lhs, rhs, desc)
      map(mode, lhs, rhs, { buffer = args.buf, desc = desc })
    end
    bmap("n", "gd", tele "lsp_definitions", "Goto Definition")
    bmap("n", "gr", tele "lsp_references", "References")
    bmap("n", "gI", tele "lsp_implementations", "Goto Implementation")
    bmap("n", "gy", tele "lsp_type_definitions", "Goto T[y]pe Definition")
    bmap("n", "gD", vim.lsp.buf.declaration, "Goto Declaration")
    bmap("n", "K", vim.lsp.buf.hover, "Hover")
    bmap("n", "gK", vim.lsp.buf.signature_help, "Signature Help")
    bmap("i", "<C-k>", vim.lsp.buf.signature_help, "Signature Help")
    bmap({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "Code Action")
    bmap("n", "<leader>cr", require "nvchad.lsp.renamer", "Rename")
    bmap("n", "<leader>cl", "<cmd>checkhealth vim.lsp<cr>", "Lsp Info")
  end,
})

-- git
map("n", "<leader>gg", "<cmd>LazyGit<cr>", { desc = "Lazygit" })
map("n", "<leader>gb", "<cmd>Gitsigns blame_line<cr>", { desc = "Git Blame Line" })
map("n", "<leader>gl", tele "git_bcommits", { desc = "Git Log (file)" })
map("n", "]h", "<cmd>Gitsigns next_hunk<cr>", { desc = "Next Hunk" })
map("n", "[h", "<cmd>Gitsigns prev_hunk<cr>", { desc = "Prev Hunk" })
map({ "n", "x" }, "<leader>ghs", "<cmd>Gitsigns stage_hunk<cr>", { desc = "Stage Hunk" })
map({ "n", "x" }, "<leader>ghr", "<cmd>Gitsigns reset_hunk<cr>", { desc = "Reset Hunk" })
map("n", "<leader>ghp", "<cmd>Gitsigns preview_hunk_inline<cr>", { desc = "Preview Hunk Inline" })
-- every change in a list you can scroll and <cr> to jump, like <leader>xx / xX
map("n", "<leader>ghl", "<cmd>Gitsigns setloclist<cr>", { desc = "Buffer Hunks (list)" })
map("n", "<leader>ghL", "<cmd>Gitsigns setqflist all<cr>", { desc = "All Hunks (list)" })

-- terminal (NvChad term)
local term = function()
  require("nvchad.term").toggle { pos = "sp", id = "lazyTerm" }
end
-- Cmd+J on macOS; Ctrl+J elsewhere, where it replaces "Go to Lower Window" (use <C-w>j)
map({ "n", "t" }, vim.fn.has "mac" == 1 and "<D-j>" or "<C-j>", term, { desc = "Terminal" })
map("n", "<leader>ft", term, { desc = "Terminal" })
map("n", "<leader>fT", function()
  require("nvchad.term").toggle { pos = "float", id = "floatTerm" }
end, { desc = "Terminal (float)" })

-- tabs
map("n", "<leader><tab><tab>", "<cmd>tabnew<cr>", { desc = "New Tab" })
map("n", "<leader><tab>]", "<cmd>tabnext<cr>", { desc = "Next Tab" })
map("n", "<leader><tab>[", "<cmd>tabprevious<cr>", { desc = "Previous Tab" })
map("n", "<leader><tab>d", "<cmd>tabclose<cr>", { desc = "Close Tab" })
map("n", "<leader><tab>o", "<cmd>tabonly<cr>", { desc = "Close Other Tabs" })

-- UI toggles (LazyVim <leader>u*)
local toggle = function(opt)
  return function()
    vim.opt_local[opt] = not vim.opt_local[opt]:get()
    vim.notify(opt .. " " .. (vim.opt_local[opt]:get() and "on" or "off"))
  end
end
map("n", "<leader>us", toggle "spell", { desc = "Toggle Spelling" })
map("n", "<leader>uw", toggle "wrap", { desc = "Toggle Wrap" })
map("n", "<leader>ul", toggle "number", { desc = "Toggle Line Numbers" })
map("n", "<leader>uL", toggle "relativenumber", { desc = "Toggle Relative Numbers" })
map("n", "<leader>ud", function()
  vim.diagnostic.enable(not vim.diagnostic.is_enabled())
end, { desc = "Toggle Diagnostics" })
map("n", "<leader>uh", function()
  vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = 0 }, { bufnr = 0 })
end, { desc = "Toggle Inlay Hints" })

-- Themes: both write the choice into lua/chadrc.lua, so it persists across restarts.
map("n", "<leader>uC", function() require("nvchad.themes").open() end, { desc = "Colorscheme (theme picker)" })
map("n", "<leader>ub", function()
  -- the picker rewrites the active slot of theme_toggle on disk; re-read it so toggling works without a restart
  package.loaded.chadrc = nil
  require("nvconfig").base46.theme_toggle = require("chadrc").base46.theme_toggle
  require("base46").toggle_theme()
end, { desc = "Toggle Dark/Light Theme" })
map("n", "<leader>uT", function() require("base46").toggle_transparency() end, { desc = "Toggle Transparency" })
