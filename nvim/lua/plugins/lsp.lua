return {
  {
    "mason-org/mason-lspconfig.nvim",
    dependencies = {
      { "mason-org/mason.nvim", opts = {} },
      "neovim/nvim-lspconfig",
    },
    -- Installs these servers and enables every installed server with `vim.lsp.enable`
    opts = {
      ensure_installed = { "vtsls" },
    },
  },
}
