if vim.g.core_only then return end

safely("later", function()
  require("conform").setup({
    notify_on_error = false,
    formatters = {
      kdlfmt = { append_args = { "--kdl-version", "v1" } },
      nu_lint = {
        command = "nu-lint",
        args = function(_, ctx)
          local args = { "--fix", "--stdin" }
          local root = vim.fs.root(ctx.buf, ".nu-lint.toml")
          if root then vim.list_extend(args, { "--config", vim.fs.joinpath(root, ".nu-lint.toml") }) end
          return args
        end,
        stdin = true,
        cwd = function(_, ctx) return ctx.dirname end,
      },
      tofu_fmt = {
        command = "tofu",
        args = { "fmt", "-" },
        stdin = true,
      },
    },
    formatters_by_ft = {
      bash = { "shellharden", "shfmt" },
      go = { "gofumpt" },
      nix = { "nixfmt" },
      python = { "ruff_fix", "ruff_format", "ruff_organize_imports" },
      sh = { "shellharden", "shfmt" },
      terraform = { "tofu_fmt" },
      tex = { "tex-fmt" },
      toml = { "taplo" },
      kdl = { "kdlfmt" },
      nu = { "nu_lint", "nufmt" },
      rust = { "rustfmt" },
    },
    format_on_save = {
      timeout_ms = 500,
      lsp_format = "fallback",
    },
  })
end)
