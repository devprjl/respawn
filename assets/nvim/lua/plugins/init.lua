return {
  {
    "stevearc/conform.nvim",
    -- event = 'BufWritePre', -- uncomment for format on save
    opts = require "configs.conform",
  },

  {
    "neovim/nvim-lspconfig",
    config = function()
      require "configs.lspconfig"
    end,
  },

  -- nvim-treesitter `main` branch: parsers are installed explicitly and highlighting
  -- is started per filetype (it no longer does either on its own).
  {
    "nvim-treesitter/nvim-treesitter",
    config = function(_, opts)
      require("nvim-treesitter").setup(opts)
      local function start(buf)
        -- fails only while the parser is not installed yet; install's callback retries
        pcall(vim.treesitter.start, buf)
      end
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("PrismaTreesitter", { clear = true }),
        pattern = "prisma",
        callback = function(args) start(args.buf) end,
      })
      -- no-op once installed; on first install, highlight buffers already open
      require("nvim-treesitter").install({ "prisma" }):await(vim.schedule_wrap(function()
        for _, buf in ipairs(vim.api.nvim_list_bufs()) do
          if vim.bo[buf].filetype == "prisma" then start(buf) end
        end
      end))
    end,
  },

  -- Keep dependency/build/cache dirs of every ecosystem out of find_files and grep,
  -- even outside git repos or when they aren't in .gitignore. Excluded in ripgrep
  -- itself, so they're never walked. <leader>fF still searches everything.
  {
    "nvim-telescope/telescope.nvim",
    opts = function()
      local opts = require "nvchad.configs.telescope"
      local dirs = {
        ".git", ".cache", ".direnv", ".idea", ".vscode-test",
        -- JS/TS
        "node_modules", "bower_components", ".next", ".nuxt", ".svelte-kit", ".turbo",
        ".parcel-cache", ".yarn", ".pnpm-store", ".angular", ".expo", "dist", "build", "coverage", "out",
        -- Python
        "__pycache__", ".venv", "venv", ".tox", ".nox", ".mypy_cache", ".pytest_cache",
        ".ruff_cache", "*.egg-info", "site-packages",
        -- Rust / Java / Kotlin / Scala
        "target", ".gradle", ".bsp", ".metals", ".bloop",
        -- Go / PHP / Ruby
        "vendor", ".bundle",
        -- .NET / C / C++ / Swift / iOS
        "obj", "cmake-build-*", ".build", "Pods", "DerivedData",
        -- Elixir / Erlang / Haskell / Dart / Zig / Terraform
        "_build", "deps", ".elixir_ls", ".stack-work", "dist-newstyle", ".dart_tool",
        ".zig-cache", "zig-cache", "zig-out", ".terraform",
      }
      local globs = {}
      for _, d in ipairs(dirs) do
        vim.list_extend(globs, { "--glob", "!**/" .. d .. "/" })
      end

      opts.defaults.vimgrep_arguments = vim.list_extend({
        "rg", "--color=never", "--no-heading", "--with-filename",
        "--line-number", "--column", "--smart-case",
      }, globs)
      opts.pickers = vim.tbl_deep_extend("force", opts.pickers or {}, {
        find_files = { find_command = vim.list_extend({ "rg", "--files", "--color=never" }, globs) },
      })
      return opts
    end,
  },

  -- Install language servers with Mason and enable each installed one automatically
  -- (LazyVim does the same). Add more with :Mason or to ensure_installed.
  {
    "mason-org/mason-lspconfig.nvim",
    event = "User FilePost",
    dependencies = { "mason-org/mason.nvim", "neovim/nvim-lspconfig" },
    opts = {
      ensure_installed = { "lua_ls", "pyright", "ts_ls", "rust_analyzer", "html", "cssls", "prismals" },
    },
  },

  -- LazyVim-style leader groups in which-key
  {
    "folke/which-key.nvim",
    opts = function(_, opts)
      opts.spec = {
        { "<leader><tab>", group = "tabs" },
        { "<leader>b", group = "buffer" },
        { "<leader>c", group = "code" },
        { "<leader>f", group = "file/find" },
        { "<leader>g", group = "git" },
        { "<leader>gh", group = "hunks" },
        { "<leader>q", group = "quit/session" },
        { "<leader>s", group = "search" },
        { "<leader>u", group = "ui" },
        { "<leader>w", group = "windows" },
        { "<leader>x", group = "diagnostics/quickfix" },
        { "[", group = "prev" },
        { "]", group = "next" },
        { "g", group = "goto" },
      }
      return opts
    end,
  },

  -- LazyVim's jump motions (s / S)
  {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = {},
    keys = {
      { "s", mode = { "n", "x", "o" }, function() require("flash").jump() end, desc = "Flash" },
      { "S", mode = { "n", "o", "x" }, function() require("flash").treesitter() end, desc = "Flash Treesitter" },
      { "r", mode = "o", function() require("flash").remote() end, desc = "Remote Flash" },
      { "R", mode = { "o", "x" }, function() require("flash").treesitter_search() end, desc = "Treesitter Search" },
      { "<c-s>", mode = { "c" }, function() require("flash").toggle() end, desc = "Toggle Flash Search" },
    },
  },

  -- Remember the file tree's width across toggles and restarts.
  -- File/git changes made outside nvim show up via nvim-tree's filesystem watchers (on by default).
  {
    "nvim-tree/nvim-tree.lua",
    opts = function()
      local opts = require "nvchad.configs.nvimtree"
      local file = vim.fn.stdpath "state" .. "/nvimtree_width"
      local f = io.open(file, "r")
      local width = f and tonumber(f:read "*l") or opts.view.width
      if f then f:close() end

      opts.view.width = function() return width end

      vim.api.nvim_create_autocmd("WinResized", {
        group = vim.api.nvim_create_augroup("NvimTreeRememberWidth", { clear = true }),
        callback = function()
          for _, win in ipairs(vim.v.event.windows) do
            if vim.api.nvim_win_is_valid(win) and vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "NvimTree" then
              local w = vim.api.nvim_win_get_width(win)
              -- ignore the tree filling the screen (e.g. it is the last window left)
              if w ~= width and w < vim.o.columns then
                width = w
                local out = assert(io.open(file, "w"))
                out:write(w)
                out:close()
              end
            end
          end
        end,
      })
      return opts
    end,
  },

  {
    "kdheepak/lazygit.nvim",
    cmd = "LazyGit",
    dependencies = { "nvim-lua/plenary.nvim" },
  },

  -- View images in the buffer: `nvim photo.jpg`, or open one from the file tree.
  -- Fitted to the window, never cropped. Non-PNG formats need `brew install imagemagick`.
  {
    "folke/snacks.nvim",
    lazy = false, -- must be registered before the first image is read
    priority = 1000,
    init = function()
      -- Rex uses Ghostty's terminal engine, but snacks doesn't recognise it by name
      if vim.env.TERM_PROGRAM == "rex" then vim.env.SNACKS_GHOSTTY = "1" end
    end,
    opts = {
      image = {
        formats = { "png", "jpg", "jpeg", "gif", "bmp", "webp", "tiff", "tif", "heic", "avif", "icns" },
        doc = { enabled = false }, -- only image files, not images linked in markdown etc.
        convert = {
          -- keep every pixel (snacks downsizes to 1920x1080 by default) and honour photo rotation
          magick = { default = { "{src}[0]", "-auto-orient" } },
        },
      },
    },
  },
}
