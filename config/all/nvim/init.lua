local arg = vim.fn.argv(0)
if vim.fn.isdirectory(arg) == 1 then
  vim.g.project = arg
  vim.api.nvim_set_current_dir(arg)
end

vim.g.clipboard = 'osc52'

require 'vim._core.ui2'.enable { msg = { targets = 'msg' } }

require 'last'
require 'plug'
require 'edit'
require 'opts'
require 'keys'
require 'menu'
-- require 'line'

vim.diagnostic.config {
  severity_sort = true,
  update_in_insert = true,
  virtual_text = { current_line = true },
}
vim.api.nvim_create_autocmd('CursorMovedI', {
  group = vim.api.nvim_create_augroup('DiagCurrentLineInsert', { clear = true }),
  callback = Snacks.util.debounce(function()
    local buf = vim.api.nvim_get_current_buf()
    if vim.api.nvim_buf_is_valid(buf) then vim.diagnostic.show(nil, buf) end
  end, { ms = 100 })
})

vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('StartTreesitter', { clear = true }),
  callback = function(event) pcall(vim.treesitter.start, event.buf) end
})

pcall(require, 'local')
