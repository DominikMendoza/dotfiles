return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  build = ":TSUpdate",
  config = function()
    require("nvim-treesitter").install({
      "lua", "vim", "vimdoc",
      "javascript", "typescript", "tsx",
      "java",
      "python", "bash", "json", "yaml",
      "go",
      "cpp",
      "html", "css", "markdown", "markdown_inline",
    })

    vim.api.nvim_create_autocmd("FileType", {
      callback = function(event)
        pcall(vim.treesitter.start, event.buf)
      end,
    })
  end,
}
