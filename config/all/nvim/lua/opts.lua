function _G.title()
  if not vim.g.lastlistbuf then return 'Nvim' end
  local file = vim.api.nvim_buf_get_name(vim.g.lastlistbuf)
  return (file == '' and '[No Name]' or vim.fn.fnamemodify(file, ':t')) ..
      (vim.bo[vim.g.lastlistbuf].modified and ' [+]' or '')
end

require 'edit.util'.opts {
  title = not vim.g.present,
  titlestring = vim.g.present and '' or '%{v:lua.title()}',
  laststatus = vim.g.present and 0 or 2,

  cmdheight = 0,
  cursorline = vim.g.project ~= nil,
  colorcolumn = vim.g.project and '80,120' or '',
  shortmess = vim.opt.shortmess + 'I',
  fillchars = { eob = ' ', lastline = '\u{2026}' },

  modeline = false,
  swapfile = false,

  background = 'dark',
  pumborder = 'rounded',
  winborder = 'rounded',

  expandtab = true,
  tabstop = 4,
  shiftwidth = 4,
  softtabstop = 4,

  foldmethod = 'expr',
  foldexpr = 'v:lua.vim.treesitter.foldexpr()',
  foldtext = '',
  foldlevel = 99,
  foldlevelstart = 99,

  spell = not vim.g.present,
  spelllang = { 'en_us' },

  completeopt = 'fuzzy,menuone,noselect,nosort',
}

local group = vim.api.nvim_create_augroup('LastList', { clear = false })

vim.api.nvim_create_autocmd({ 'BufEnter', 'WinEnter' }, {
  group = group,
  callback = function(event)
    if vim.bo[event.buf].buflisted then
      vim.g.lastlistbuf = event.buf
      vim.g.lastlistwin = vim.api.nvim_get_current_win()
    end
  end
})

vim.api.nvim_create_autocmd({ 'BufDelete', 'BufWipeout' }, {
  group = group,
  callback = function(event)
    if event.buf == vim.g.lastlistbuf then
      vim.g.lastlistbuf = nil
      vim.g.lastlistwin = nil
    end
  end
})
