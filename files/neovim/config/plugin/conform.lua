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
      astro = { "oxfmt" },
      bash = { "shellharden", "shfmt" },
      css = { "oxfmt" },
      go = { "gofumpt" },
      graphql = { "oxfmt" },
      handlebars = { "oxfmt" },
      html = { "oxfmt" },
      htmlangular = { "oxfmt" },
      javascript = { "oxfmt" },
      javascriptreact = { "oxfmt" },
      jinja2 = { "djlint" },
      json = { "oxfmt" },
      json5 = { "oxfmt" },
      jsonc = { "oxfmt" },
      less = { "oxfmt" },
      lua = { "stylua" },
      markdown = { "oxfmt" },
      mdx = { "oxfmt" },
      mjml = { "oxfmt" },
      nix = { "nixfmt" },
      postcss = { "oxfmt" },
      python = { "ruff_fix", "ruff_format", "ruff_organize_imports" },
      scss = { "oxfmt" },
      sh = { "shellharden", "shfmt" },
      svelte = { "oxfmt" },
      terraform = { "tofu_fmt" },
      tex = { "tex-fmt" },
      toml = { "oxfmt" },
      typescript = { "oxfmt" },
      typescriptreact = { "oxfmt" },
      vue = { "oxfmt" },
      yaml = { "oxfmt" },
      kdl = { "kdlfmt" },
      nu = { "nu_lint", "nufmt" },
      rust = { "rustfmt" },
      ["markdown.mdx"] = { "oxfmt" },
      ["yaml.ansible"] = { "oxfmt" },
    },
    format_on_save = {
      timeout_ms = 500,
      lsp_format = "fallback",
    },
  })
end)
