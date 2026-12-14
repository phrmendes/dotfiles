if vim.g.core_only then return end

safely("later", function() require("crates").setup() end)
