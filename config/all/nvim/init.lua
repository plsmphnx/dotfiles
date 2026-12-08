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

vim.api.nvim_create_autocmd('LspProgress', {
  group = vim.api.nvim_create_augroup('LspProgressEcho', { clear = true }),
  callback = function(ev)
    local value = ev.data.params.value
    vim.api.nvim_echo({ { value.message or '\u{f012c} ' } }, false, {
      id = 'lsp.' .. ev.data.params.token,
      kind = 'progress',
      source = 'vim.lsp',
      title = value.title,
      status = value.kind ~= 'end' and 'running' or 'success',
      percent = value.percentage,
    })
  end,
})

vim.api.nvim_create_autocmd('CursorMovedI', {
  group = vim.api.nvim_create_augroup('DiagLineInsert', { clear = true }),
  callback = Snacks.util.debounce(function()
    local buf = vim.api.nvim_get_current_buf()
    if vim.api.nvim_buf_is_valid(buf) then vim.diagnostic.show(nil, buf) end
  end, { ms = 100 })
})

vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('StartTreesitter', { clear = true }),
  callback = function(ev) pcall(vim.treesitter.start, ev.buf) end
})

pcall(require, 'local')
