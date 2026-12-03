local mini = require 'mini.statusline'

local filename = ' %t%m%r '
local location = ' %3l:%-2c '

vim.g.status_mode = ''
vim.g.status_mode_nc = ''
vim.g.status_location = ''

vim.go.statusline = ' %{%g:status_mode_nc%} ' .. filename .. '%= ' .. location

local group = vim.api.nvim_create_augroup('StatusLine', { clear = false })

vim.api.nvim_create_autocmd('User', {
  group = group,
  pattern = 'LastListEnter',
  callback = function(event)
    for _, s in ipairs { 'diagnostic', 'diff' } do
      local key = 'status_' .. s
      vim.b[event.data.buf][key] = vim.b[event.data.buf][key] or ''
    end
    vim.wo[event.data.win].statusline =
        '%{%g:status_mode%}'
        .. '%{%b:status_diff%}%*'
        .. '%{%b:status_diagnostic%}%*'
        .. '%#Normal#' .. filename .. '%*'
        .. '%= '
        .. '%{%g:status_location%}%*'
  end
})

vim.api.nvim_create_autocmd('User', {
  group = group,
  pattern = 'LastListLeave',
  callback = function(event)
    if vim.api.nvim_win_is_valid(event.data.win) then
      vim.wo[event.data.win].statusline = nil
    end
  end
})

vim.api.nvim_create_autocmd({ 'VimEnter', 'ModeChanged' }, {
  group = group,
  callback = function()
    local mode, hl = mini.section_mode {}
    vim.g.status_mode = '%#' .. hl .. '# ' .. mode .. ' '
    vim.g.status_mode_nc = mode
    vim.g.status_location = '%#' .. hl .. '#' .. location
    vim.cmd.redrawstatus { bang = true }
  end
})

vim.api.nvim_create_autocmd('User', {
  group = group,
  pattern = 'MiniDiffUpdated',
  callback = function(event)
    local summary = vim.b[event.buf].minidiff_summary
    local status = ''
    for _, group in ipairs { 'Add', 'Change', 'Delete' } do
      local key = group:lower()
      if summary[key] > 0 then
        status = status .. '%#MiniDiffSign' .. group .. '# ' .. summary[key]
      end
    end
    vim.b[event.buf].status_diff = status
    vim.cmd.redrawstatus { bang = true }
  end
})

vim.api.nvim_create_autocmd('DiagnosticChanged', {
  group = group,
  callback = function(event)
    local status = vim.diagnostic.status(event.buf):gsub(':', ' ')
    vim.b[event.buf].status_diagnostic = status == '' and '' or (' ' .. status)
    vim.cmd.redrawstatus { bang = true }
  end
})
