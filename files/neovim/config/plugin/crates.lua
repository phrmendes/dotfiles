if vim.g.ssh then return end

safely("later", function() require("crates").setup() end)
