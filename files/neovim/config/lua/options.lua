local has_nix, nix = pcall(require, "nix.neovim")

if has_nix and nix.bash then vim.env.PATH = vim.fs.dirname(nix.bash) .. ":" .. vim.env.PATH end

-- leader keys (must be set before any <leader> mappings)
vim.g.mapleader = " "
vim.g.maplocalleader = ","
vim.g.terminalleader = "<c-;>"
vim.opt.exrc = true

-- treesitter language mappings
vim.treesitter.language.register("bash", "sh")

-- enable true color support unconditionally (needed for correct remote-ui colors)
vim.opt.termguicolors = true
vim.opt.background = "dark"

-- confirm before operations in files with unsaved changes
vim.opt.confirm = true

-- overrides for mini.basics defaults
vim.opt.wrap = true
vim.opt.completeopt = { "menuone", "noselect", "fuzzy" }
vim.opt.complete = { ".", "u", "t" }
vim.opt.cursorlineopt = "screenline"
vim.opt.listchars:append({ tab = "▏ " })

-- tabs and indentation
vim.opt.expandtab = true
vim.opt.shiftwidth = 4
vim.opt.tabstop = 4

-- disable swap files
vim.opt.swapfile = false

-- decrease update time
vim.opt.updatetime = 200
vim.opt.timeoutlen = 300

vim.opt.shell = "bash"
vim.opt.splitbelow = true
vim.opt.splitright = true

-- set log level
vim.lsp.log.set_level("error")

-- fold
vim.opt.foldenable = false

-- clipboard
vim.schedule(function() vim.opt.clipboard = "unnamedplus" end)

if vim.env.SSH_TTY then
  vim.g.clipboard = {
    name = "OSC 52",
    copy = {
      ["+"] = require("vim.ui.clipboard.osc52").copy("+"),
      ["*"] = require("vim.ui.clipboard.osc52").copy("*"),
    },
    paste = {
      ["+"] = require("vim.ui.clipboard.osc52").paste("+"),
      ["*"] = require("vim.ui.clipboard.osc52").paste("*"),
    },
  }
end

-- treat '-' as part of a word
vim.opt.iskeyword:append("-")

-- add filetypes (also registers filetype names used by nvim-lspconfig)
vim.filetype.add({
  filename = {
    ["todo.txt"] = "todotxt",
    ["done.txt"] = "todotxt",
    ["Caddyfile"] = "caddy",
    ["kubeconfig"] = "yaml",
    [".envrc"] = "sh",
    [".env"] = "dosini",
  },
  pattern = {
    ["Caddyfile.*"] = "caddy",
    ["*/.kube/config"] = "yaml",
    ["docker%-compose.*%.ya?ml"] = "yaml.docker-compose",
    ["%.gitlab%-ci%.ya?ml"] = "yaml.gitlab",
    ["%.tfvars"] = "opentofu-vars",
  },
  extension = {
    dump = "log",
    http = "http",
    mdx = "markdown.mdx",
    nuon = "nu",
    tf = "terraform",
    tofu = "opentofu",
  },
})

-- border
vim.g.border = "rounded"
vim.opt.winborder = vim.g.border

-- diagnostics
vim.diagnostic.config({
  severity_sort = true,
  virtual_lines = { current_line = true },
  underline = false,
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = "󰅚 ",
      [vim.diagnostic.severity.WARN] = "󰀪 ",
      [vim.diagnostic.severity.INFO] = "󰋽 ",
      [vim.diagnostic.severity.HINT] = "󰌶 ",
    },
  },
})

-- popup menu
vim.opt.pumborder = vim.g.border

-- incremental command preview
vim.opt.inccommand = "split"

-- disable builtin plugins
local plugins = {
  "gzip",
  "matchit",
  "netrw",
  "netrwFileHandlers",
  "netrwPlugin",
  "netrwSettings",
  "spellfile_plugin",
  "tar",
  "tarPlugin",
  "zip",
  "zipPlugin",
  "tutor",
}

vim.iter(plugins):each(function(plugin) vim.g["loaded_" .. plugin] = true end)

-- autoscroll terminal
vim.api.nvim_create_autocmd({ "WinLeave", "BufWinEnter" }, {
  desc = "Keep terminal windows on the last line so they follow output",
  callback = function(event)
    if vim.bo[event.buf].buftype ~= "terminal" then return end

    local last = vim.api.nvim_buf_line_count(event.buf)

    vim.iter(vim.fn.win_findbuf(event.buf)):each(function(win) vim.api.nvim_win_set_cursor(win, { last, 0 }) end)
  end,
})
