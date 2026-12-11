return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false, -- the main branch doesn't support lazy-loading
    build = ":TSUpdate",
    config = function()
      -- Parsers neotest needs to find tests in TypeScript/JavaScript files.
      -- Installing them requires the `tree-sitter` CLI to be on the PATH.
      require("nvim-treesitter").install({ "typescript", "tsx", "javascript" })
    end,
  },
}
