-- ESLint import-sort on save
-- When the ESLint LSP attaches to a buffer, register a BufWritePre autocmd
-- that runs `eslint.applyAllFixes` synchronously before the file is written.
-- This fires ESLint's fixable rules (e.g. simple-import-sort, import/order)
-- so imports are organised before conform runs prettierd for style formatting.

---@type LazySpec
return {
  "AstroNvim/astrolsp",
  optional = true,
  opts = {
    autocmds = {
      eslint_fix_on_save = {
        {
          event = "BufWritePre",
          desc = "Run ESLint fix-all (import sort + fixable rules) before save",
          callback = function(args)
            local clients = vim.lsp.get_clients({ bufnr = args.buf, name = "eslint" })
            if #clients == 0 then return end

            clients[1]:request_sync("workspace/executeCommand", {
              command = "eslint.applyAllFixes",
              arguments = {
                {
                  uri = vim.uri_from_bufnr(args.buf),
                  version = vim.lsp.util.buf_versions[args.buf],
                },
              },
            }, 1500, args.buf)
          end,
        },
      },
    },
  },
}
