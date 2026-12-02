safely("later", function()
  local gf = require("grug-far")

  gf.setup({ transient = true })

  vim.keymap.set({ "n", "x" }, "<leader>G", function() gf.open({ visualSelectionUsage = "auto-detect" }) end, { desc = "grug-far" })
end)
