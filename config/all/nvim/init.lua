vim.opt.shadafile = 'NONE'
vim.g.clipboard = 'osc52'
vim.g.mapleader = ' '

local arg = vim.fn.argv(0)
if vim.fn.isdirectory(arg) == 1 then
  vim.g.project = arg
  vim.api.nvim_set_current_dir(arg)
end

vim.lsp.log.set_level(vim.log.levels.OFF)
vim.diagnostic.config {
  severity_sort = true,
  update_in_insert = true,
  virtual_text = { current_line = true },
}

require 'vim._core.ui2'.enable { msg = { targets = 'msg' } }

require 'plug'
require 'edit'
require 'opts'
require 'keys'
require 'menu'
require 'line'
require 'auto'

pcall(require, 'local')
