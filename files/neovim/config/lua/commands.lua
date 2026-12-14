vim.api.nvim_create_user_command(
  "Focus",
  (function()
    local enabled = true

    return function()
      enabled = not enabled
      vim.diagnostic.enable(enabled)
      vim.notify(enabled and "Focus: diagnostics enabled" or "Focus: diagnostics disabled", vim.log.levels.INFO)
    end
  end)(),
  { desc = "Toggle diagnostics" }
)
