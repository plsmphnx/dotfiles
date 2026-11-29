local M = {}

local util = require 'edit.util'

util.opts {
  selection = 'exclusive',
  selectmode = 'mouse,key',
  virtualedit = 'onemore',
  keymodel = 'startsel,stopsel',
  backspace = 'indent,eol,start',
  whichwrap = '<,>,[,]',
}

local group = vim.api.nvim_create_augroup('EditInsertLock', { clear = true })

M.insert = vim.schedule_wrap(function()
  local edit = vim.bo.modifiable or vim.bo.buftype == 'terminal'
  if edit then vim.cmd.startinsert() else vim.cmd.stopinsert() end
end)

vim.api.nvim_create_autocmd({ 'BufEnter', 'TermLeave' }, {
  group = group,
  callback = M.insert
})

vim.api.nvim_create_autocmd('ModeChanged', {
  group = group,
  pattern = '[vV\22sS\19]*:n',
  callback = M.insert
})

require 'edit.keys'

return M
