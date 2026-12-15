local group = vim.api.nvim_create_augroup('LocalAuto', { clear = true })

vim.api.nvim_create_autocmd('LspProgress', {
  group = group,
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
  group = group,
  callback = Snacks.util.debounce(function()
    local buf = vim.api.nvim_get_current_buf()
    if vim.api.nvim_buf_is_valid(buf) then vim.diagnostic.show(nil, buf) end
  end, { ms = 100 })
})

vim.api.nvim_create_autocmd('FileType', {
  group = group,
  callback = function(ev) pcall(vim.treesitter.start, ev.buf) end
})

vim.api.nvim_create_autocmd('CmdlineEnter', {
  group = group,
  callback = function() vim.o.cmdheight = 1 end
})
vim.api.nvim_create_autocmd('CmdlineLeave', {
  group = group,
  callback = function() vim.o.cmdheight = 0 end
})

vim.api.nvim_create_autocmd('VimEnter', {
  group = group,
  once = true,
  callback = function()
    for _, g in ipairs {
      'gzip',
      'MiniIndentscope',
      'Network',
      'nvim.dir',
      'nvim.net.remotefile',
      'nvim.shada',
      'nvim.zip',
      'snacks_history',
      'tar',
    } do vim.api.nvim_clear_autocmds { group = g } end
  end
})
