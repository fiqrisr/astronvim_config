-- Biome.js integration for conform.nvim
-- Biome is used for formatting when:
--   1. A biome config (biome.json / biome.jsonc) exists in the project tree.
--   2. No prettier config exists in the project tree.
-- Otherwise prettierd is used as the fallback.

local biome_config_files = { "biome.json", "biome.jsonc" }

-- All filename-based prettier configs (mirrors astrocommunity.pack.prettier)
local prettier_config_files = {
  ".prettierrc",
  ".prettierrc.cjs",
  ".prettierrc.cts",
  ".prettierrc.js",
  ".prettierrc.json",
  ".prettierrc.json5",
  ".prettierrc.mjs",
  ".prettierrc.mts",
  ".prettierrc.toml",
  ".prettierrc.ts",
  ".prettierrc.yaml",
  ".prettierrc.yml",
  "prettier.config.cjs",
  "prettier.config.js",
  "prettier.config.mjs",
  "prettier.config.mts",
  "prettier.config.ts",
}

---@param dir string
---@return boolean
local function has_biome_config(dir)
  return #vim.fs.find(biome_config_files, { path = dir, upward = true, type = "file" }) > 0
end

---@param dir string
---@return boolean
local function has_prettier_config(dir)
  return #vim.fs.find(prettier_config_files, { path = dir, upward = true, type = "file" }) > 0
end

---@param dir string
---@return boolean
local function use_biome(dir) return has_biome_config(dir) and not has_prettier_config(dir) end

-- Filetypes that both biome and prettierd handle
local shared_filetypes = {
  "astro",
  "css",
  "graphql",
  "javascript",
  "javascriptreact",
  "json",
  "jsonc",
  "svelte",
  "typescript",
  "typescriptreact",
  "vue",
}

---@type LazySpec
return {
  "stevearc/conform.nvim",
  optional = true,
  opts = function(_, opts)
    if not opts.formatters_by_ft then opts.formatters_by_ft = {} end

    -- Override shared filetypes: try biome-check first (format + lint + import sorting),
    -- fall back to prettierd. stop_after_first ensures only one formatter runs.
    for _, ft in ipairs(shared_filetypes) do
      opts.formatters_by_ft[ft] = { "biome-check", "prettierd", stop_after_first = true }
    end

    -- Condition on biome-check: only activate when a biome config exists
    -- and no prettier config exists in the project.
    if not opts.formatters then opts.formatters = {} end
    opts.formatters["biome-check"] = vim.tbl_deep_extend("force", opts.formatters["biome-check"] or {}, {
      condition = function(_, ctx) return use_biome(ctx.dirname) end,
    })
  end,
}
