local group = vim.api.nvim_create_augroup('LastList', { clear = false })

local function user(pattern)
  vim.api.nvim_exec_autocmds('User', {
    pattern = 'LastList' .. pattern,
    data = { buf = vim.g.lastlistbuf, win = vim.g.lastlistwin }
  })
end

vim.api.nvim_create_autocmd({ 'BufEnter', 'WinEnter' }, {
  group = group,
  callback = function(event)
    if vim.bo[event.buf].buflisted then
      if vim.g.lastlistbuf and vim.g.lastlistwin then user 'Leave' end
      vim.g.lastlistbuf = event.buf
      vim.g.lastlistwin = vim.api.nvim_get_current_win()
      user 'Enter'
    end
  end
})

vim.api.nvim_create_autocmd({ 'BufDelete', 'BufWipeout' }, {
  group = group,
  callback = function(event)
    if event.buf == vim.g.lastlistbuf then
      user 'Leave'
      vim.g.lastlistbuf = nil
      vim.g.lastlistwin = nil
    end
  end
})
