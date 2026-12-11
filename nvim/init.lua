-- Settings shared with vim (numbers, indentation, mapleader...) live in vim/vimrc.
-- Loaded first so mapleader is set before lazy.nvim registers plugin mappings.
local vimrc = vim.fn.expand("~/.vimrc")
if vim.fn.filereadable(vimrc) == 1 then
  vim.cmd.source(vimrc)
end

require("config.lazy")

-- Neovim-only settings
vim.opt.signcolumn = "number"
vim.diagnostic.config({ virtual_text = true }) -- Show LSP errors inline at the end of the line
