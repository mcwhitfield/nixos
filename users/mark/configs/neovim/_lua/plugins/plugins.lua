local nix = vim.g.nix_plugin_paths or {}

return {
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        nix = { "alejandra" },
        lua = { "stylua" },
      },
    },
  },

  {
    "nvim-neo-tree/neo-tree.nvim",
    opts = {
      window = {
        mappings = {
          ["Z"] = "expand_all_nodes",
        },
      },
    },
  },

  -- Disable Mason on NixOS; LSPs and formatters are provided via programs.neovim.extraPackages.
  { "mason-org/mason.nvim", enabled = false },
  { "mason-org/mason-lspconfig.nvim", enabled = false },

  {
    "folke/tokyonight.nvim",
    opts = {
      style = "night",
      dim_inactive = true,
      transparent = true,
    },
  },

  -- Use prebuilt Nix blink.cmp (includes native Rust fuzzy matcher) with super-tab keymap.
  {
    "saghen/blink.cmp",
    dir = nix.blink_cmp,
    opts = {
      keymap = {
        preset = "super-tab",
      },
    },
  },

  -- Configure snacks picker (LazyVim default) to exclude encrypted agenix secret binaries.
  {
    "folke/snacks.nvim",
    keys = {
      {
        "<leader>fp",
        function()
          Snacks.picker.files({ cwd = require("lazy.core.config").options.root })
        end,
        desc = "Find Plugin File",
      },
    },
    opts = {
      picker = {
        sources = {
          files = {
            exclude = { "secrets/*" },
          },
          grep = {
            exclude = { "secrets/*" },
          },
        },
      },
    },
  },

  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        lua_ls = {},
        nil_ls = {},
      },
    },
  },

  {
    url = "https://gitlab.com/HiPhish/rainbow-delimiters.nvim",
  },

  -- Parsers are pre-compiled and supplied via Nix in programs.neovim.plugins.
  {
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, opts)
      opts.ensure_installed = {}
      opts.auto_install = false
    end,
  },
}
