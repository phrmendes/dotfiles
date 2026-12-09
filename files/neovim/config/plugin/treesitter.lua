local version = "v0.27.1"
local bin = vim.fs.joinpath(vim.fn.stdpath("data"), "bin")
local archs = { x86_64 = "x64", aarch64 = "arm64" }
local missing = require("helpers").missing
local parsers = {
  "bash",
  "bibtex",
  "c",
  "cpp",
  "css",
  "diff",
  "dockerfile",
  "dot",
  "go",
  "hcl",
  "helm",
  "html",
  "hurl",
  "java",
  "javascript",
  "json",
  "latex",
  "lua",
  "make",
  "markdown",
  "markdown_inline",
  "nix",
  "nu",
  "python",
  "ron",
  "ruby",
  "rust",
  "sql",
  "terraform",
  "toml",
  "tsx",
  "typescript",
  "xml",
  "yaml",
}

safely("now", function()
  local treesitter = require("nvim-treesitter")
  local installed = treesitter.get_installed()
  local pending = vim.iter(parsers):filter(function(lang) return not vim.list_contains(installed, lang) end):totable()

  if #pending == 0 or missing("cc") then return end

  vim.env.PATH = vim.env.PATH .. ":" .. bin

  if not missing("tree-sitter") then return treesitter.install(pending) end

  local uname = vim.uv.os_uname()
  if not uname then return end
  local arch = archs[uname.machine]

  if uname.sysname ~= "Linux" or not arch or missing("curl", "gzip") then return end

  local archive = vim.fs.joinpath(bin, "tree-sitter.gz")
  local url = ("https://github.com/tree-sitter/tree-sitter/releases/download/%s/tree-sitter-linux-%s.gz"):format(version, arch)

  vim.fn.mkdir(bin, "p")

  ---@param message string
  ---@return nil
  local function warn(message) vim.notify("tree-sitter download failed: " .. vim.trim(message), vim.log.levels.WARN) end

  vim
    .async
    ---@async
    ---@return nil
    .run(function()
      local err = vim.async.await(
        ---@param callback fun(err?: string, response?: vim.net.request.Response)
        ---@return vim.async.Closable
        function(callback) return vim.net.request("GET", url, { outpath = archive }, callback) end
      )

      if err then
        warn(tostring(err))
        return nil
      end

      local result ---@type vim.SystemCompleted

      vim.async.await(
        ---@param callback fun()
        ---@return vim.SystemObj
        function(callback)
          return vim.system({ "gzip", "-df", archive }, {}, function(completed)
            result = completed
            callback()
          end)
        end
      )

      if result.code ~= 0 then
        vim.fs.rm(archive, { force = true })
        warn(result.stderr or ("gzip failed with exit code " .. result.code))
        return nil
      end

      vim.uv.fs_chmod(vim.fs.joinpath(bin, "tree-sitter"), tonumber("755", 8))
      treesitter.install(pending)
      return nil
    end)
    :raise_on_error()
end)
