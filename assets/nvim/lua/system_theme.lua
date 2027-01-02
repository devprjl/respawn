-- Follow the terminal's light/dark background: theme_toggle in chadrc.lua is { dark, light }.
-- nvim's own detection stops once base46 sets 'background', so the terminal's replies are read here.
-- nvim asks the terminal again whenever its colours change (mode 2031), so no polling is needed.
-- Each mode has its own compiled cache, so a switch only loads files: many open nvims can switch at
-- once without rewriting each other's cache. If one looks stale after a base46 update, delete
-- ~/.local/share/nvim/base46-{dark,light}.
-- chadrc.lua is never rewritten by this; <leader>ub still flips by hand until the next system switch.
local M = {}
local STAMP = "stamp" -- which theme a cache was compiled from

local function read(path)
  local f = io.open(path)
  if not f then return end
  local s = f:read "*a"
  f:close()
  return s
end

local function describe(base46) return base46.theme .. " " .. tostring(base46.transparency) end

-- Point base46 at this mode's cache and theme. Returns true if the cache is already compiled.
local function select(background)
  package.loaded.chadrc = nil -- the theme picker edits it on disk
  local base46 = require("nvconfig").base46
  base46.theme = require("chadrc").base46.theme_toggle[background == "light" and 2 or 1]
  vim.g.base46_cache = vim.fn.stdpath "data" .. "/base46-" .. background .. "/"
  package.loaded.base46 = nil -- it remembers the cache path from when it was loaded
  return read(vim.g.base46_cache .. STAMP) == describe(base46)
end

local function write_stamp()
  local path, now = vim.g.base46_cache .. STAMP, describe(require("nvconfig").base46)
  if read(path) == now then return end
  local f = assert(io.open(path, "w"))
  f:write(now)
  f:close()
end

local function luminance(resp)
  local r, g, b = resp:match "^\027%]11;rgba?:(%x+)/(%x+)/(%x+)"
  if not r then return end
  local function scale(c) return tonumber(c, 16) / (16 ^ #c - 1) end
  return 0.299 * scale(r) + 0.587 * scale(g) + 0.114 * scale(b)
end

local function switch(background)
  if not select(background) then
    require("base46").load_all_highlights() -- compiles, applies and fires NvThemeReload
    return
  end
  for name in vim.fs.dir(vim.g.base46_cache) do
    if name ~= STAMP and name ~= "colors" and name ~= "term" then dofile(vim.g.base46_cache .. name) end
  end
  pcall(function() require("ibl").update() end) -- same as base46: indent-blankline may not be loaded
  vim.api.nvim_exec_autocmds("User", { pattern = "NvThemeReload" })
end

function M.setup()
  local current = vim.o.background -- detected by nvim just before this config runs
  if not select(current) then
    require("base46").compile()
    write_stamp()
  end

  local group = vim.api.nvim_create_augroup("system_theme", { clear = true })
  -- Also covers the theme picker, <leader>ub and <leader>uT, which recompile the current cache.
  vim.api.nvim_create_autocmd("User", { group = group, pattern = "NvThemeReload", callback = write_stamp })
  -- Windows Terminal doesn't report a change by itself: theme.exe sends this signal, and nvim asks again.
  vim.api.nvim_create_autocmd("Signal", {
    group = group,
    pattern = "SIGUSR1",
    callback = function() vim.api.nvim_ui_send "\027]11;?\027\\" end,
  })
  vim.api.nvim_create_autocmd("TermResponse", {
    group = group,
    callback = function(ev)
      local lum = luminance(type(ev.data) == "table" and ev.data.sequence or "")
      if not lum then return end
      local background = lum < 0.5 and "dark" or "light"
      if background == current then return end
      current = background
      vim.schedule(function() switch(background) end)
    end,
  })
end

return M
