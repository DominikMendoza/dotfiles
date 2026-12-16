return {
  {
    "mason-org/mason.nvim",
    opts = {},
  },
  {
    "mason-org/mason-lspconfig.nvim",
    dependencies = { "mason-org/mason.nvim", "neovim/nvim-lspconfig", "saghen/blink.cmp" },
    config = function()
      vim.lsp.config("*", {
        capabilities = require("blink.cmp").get_lsp_capabilities(),
      })

      require("mason-lspconfig").setup({
        ensure_installed = { "ts_ls", "cssls", "jsonls", "html", "gopls", "pyright", "clangd" },
        automatic_enable = true,
      })

      vim.diagnostic.config({
        virtual_text = true,
        severity_sort = true,
        float = { border = "rounded" },
      })

      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(event)
          local map = function(keys, action, desc)
            vim.keymap.set("n", keys, action, { buffer = event.buf, desc = desc })
          end
          local fzf = require("fzf-lua")
          map("gd", fzf.lsp_definitions, "Go to definition")
          map("gr", fzf.lsp_references, "References")
          map("gi", fzf.lsp_implementations, "Implementations")
          map("K", vim.lsp.buf.hover, "Hover docs")
          map("<leader>rn", vim.lsp.buf.rename, "Rename symbol")
          map("<leader>ca", vim.lsp.buf.code_action, "Code action")
          map("<leader>d", vim.diagnostic.open_float, "Line diagnostics")
          map("<leader>fd", fzf.diagnostics_document, "File diagnostics")
          map("<leader>fs", fzf.lsp_document_symbols, "File symbols")
        end,
      })
    end,
  },
}
