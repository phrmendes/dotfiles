vim.g.ssh = vim.env.SSH_CONNECTION ~= nil or vim.env.SSH_TTY ~= nil

local plugins = {
  external = vim.fs.joinpath(vim.fn.stdpath("data"), "site", "pack", "external", "start"),
  core = {
    "https://github.com/MagicDuck/grug-far.nvim",
    "https://github.com/NeogitOrg/neogit",
    "https://github.com/TheNoeTrevino/haunt.nvim",
    "https://github.com/esmuellert/codediff.nvim",
    "https://github.com/nvim-mini/mini.nvim",
    "https://github.com/neovim/nvim-lspconfig",
    "https://github.com/nvim-treesitter/nvim-treesitter",
    "https://github.com/nvim-treesitter/nvim-treesitter-context",
    "https://github.com/nvim-treesitter/nvim-treesitter-textobjects",
    "https://github.com/phrmendes/nsm",
    "https://github.com/rafamadriz/friendly-snippets",
    "https://github.com/stevearc/quicker.nvim",
    "https://github.com/tadmccorkle/markdown.nvim",
    "https://github.com/tpope/vim-abolish",
    "https://github.com/waiting-for-dev/ergoterm.nvim",
  },
  full = {
    "https://codeberg.org/mfussenegger/nvim-ansible",
    "https://codeberg.org/mfussenegger/nvim-dap",
    "https://codeberg.org/mfussenegger/nvim-dap-python",
    "https://github.com/Saecki/crates.nvim",
    "https://github.com/ThePrimeagen/refactoring.nvim",
    "https://github.com/b0o/SchemaStore.nvim",
    "https://github.com/folke/lazydev.nvim",
    "https://github.com/folke/sidekick.nvim",
    "https://github.com/igorlfs/nvim-dap-view",
    "https://github.com/jbyuki/one-small-step-for-vimkind",
    "https://github.com/jpalardy/vim-slime",
    "https://github.com/julianolf/nvim-dap-lldb",
    "https://github.com/kkharji/sqlite.lua",
    "https://github.com/kristijanhusak/vim-dadbod-completion",
    "https://github.com/kristijanhusak/vim-dadbod-ui",
    "https://github.com/leoluz/nvim-dap-go",
    "https://github.com/lewis6991/async.nvim",
    "https://github.com/mfussenegger/nvim-lint",
    "https://github.com/m00qek/baleia.nvim",
    "https://github.com/phrmendes/bib.nvim",
    "https://github.com/phrmendes/notes.nvim",
    "https://github.com/phrmendes/todotxt.nvim",
    "https://github.com/qvalentin/helm-ls.nvim",
    "https://github.com/stevearc/conform.nvim",
    "https://github.com/tpope/vim-dadbod",
  },
}

vim.pack.add(vim.g.ssh and plugins.core or vim.list_extend(vim.deepcopy(plugins.core), plugins.full), {
  load = function(plug)
    if vim.uv.fs_stat(vim.fs.joinpath(plugins.external, plug.spec.name)) then return end

    vim.cmd.packadd({ cmd = "packadd", args = { plug.spec.name }, bang = true })
  end,
})

require("mini.misc").setup()

_G.safely = require("mini.misc").safely

require("options")
require("autocmds")
require("commands")
require("lsp")
require("keymaps")
