local stat = require 'nano.statline'
function _G.title()
  return vim.api.nvim_eval_statusline('%t%m%r', {
    winid = vim.api.nvim_win_is_valid(stat.win or 0) and stat.win or nil
  }).str
end

require 'util'.opts {
  selection = 'exclusive',
  virtualedit = 'onemore',
  keymodel = 'startsel,stopsel',
  backspace = 'indent,eol,start',
  whichwrap = '<,>,[,]',

  title = not vim.g.present,
  titlestring = vim.g.present and '' or '%{v:lua.title()}',
  laststatus = vim.g.present and 0 or 2,

  cmdheight = 0,
  cursorline = vim.g.project ~= nil,
  colorcolumn = vim.g.project and '80,120' or '',
  shortmess = vim.opt.shortmess + 'Iu',
  fillchars = {
    eob = ' ',
    lastline = '\u{2026}',
    stl = '\u{2500}',
    stlnc = '\u{2500}',
  },

  modeline = false,
  swapfile = false,
  undofile = false,

  background = 'dark',
  pumborder = 'rounded',
  winborder = 'rounded',

  expandtab = true,
  tabstop = 4,
  shiftwidth = 4,
  softtabstop = 4,

  foldmethod = 'expr',
  foldexpr = vim.treesitter.foldexpr,
  foldtext = '',
  foldlevel = 99,
  foldlevelstart = 99,

  spell = not vim.g.present,
  spelllang = { 'en_us' },

  completeopt = 'menuone,noinsert',
}
