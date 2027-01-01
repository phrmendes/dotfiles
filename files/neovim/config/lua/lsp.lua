vim.lsp.config("*", {
  capabilities = { workspace = { didChangeWatchedFiles = { dynamicRegistration = true } } },
})

vim.lsp.enable({
  "ansiblels",
  "basedpyright",
  "bashls",
  "cssls",
  "djlint",
  "docker_language_server",
  "emmet_language_server",
  "gitlab_ci_ls",
  "golangci_lint_ls",
  "gopls",
  "helm_ls",
  "html",
  "jsonls",
  "lua_ls",
  "nixd",
  "nushell",
  "oxfmt",
  "oxlint",
  "oxlint",
  "pyrefly",
  "ruff",
  "rust_analyzer",
  "stylua",
  "taplo",
  "texlab",
  "tflint",
  "tofu_ls",
  "tsc",
  "yamlls",
})

vim.api.nvim_create_autocmd("LspAttach", {
  desc = "Configure LSP buffer settings and keymaps",
  group = vim.api.nvim_create_augroup("UserLspAttach", {}),
  callback = function(event)
    local client = vim.lsp.get_client_by_id(event.data.client_id)

    if not client then return end

    local omnifunc

    if vim.bo[event.buf].filetype == "sql" then
      omnifunc = "vim_dadbod_completion#omni"
    else
      omnifunc = "v:lua.MiniCompletion.completefunc_lsp"
    end

    vim.bo[event.buf].omnifunc = omnifunc

    require("keymaps.lsp")(client, event.buf)
  end,
})
