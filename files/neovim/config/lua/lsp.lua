vim.lsp.config("*", {
  capabilities = { workspace = { didChangeWatchedFiles = { dynamicRegistration = true } } },
})

vim.lsp.enable({
  "ansiblels",
  "basedpyright",
  "bashls",
  "cssls",
  "docker_language_server",
  "dot",
  "emmet_language_server",
  "eslint",
  "gitlab_ci_ls",
  "golangci_lint_ls",
  "gopls",
  "helm_ls",
  "html",
  "jsonls",
  "lua_ls",
  "nixd",
  "nushell",
  "pyrefly",
  "ruff",
  "rust_analyzer",
  "taplo",
  "texlab",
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

    local enable_semantic_tokens = vim.tbl_contains({ "lua" }, vim.bo[event.buf].filetype)

    vim.lsp.semantic_tokens.enable(enable_semantic_tokens, { bufnr = event.buf })

    if vim.bo[event.buf].filetype == "sql" then
      omnifunc = "vim_dadbod_completion#omni"
    else
      omnifunc = "v:lua.MiniCompletion.completefunc_lsp"
    end

    vim.bo[event.buf].omnifunc = omnifunc

    require("keymaps.lsp")(client, event.buf)
  end,
})
