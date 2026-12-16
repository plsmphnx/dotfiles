local clue = require 'mini.clue'

for plug, config in pairs {
  ai = { mappings = {
    around_next = 'a.',
    inside_next = 'i.',
    around_last = 'a,',
    inside_last = 'i,',
  }, silent = true },
  basics = { mappings = { basic = false }, silent = true },
  bracketed = {},
  clue = {
    triggers = {
      { mode = 'n',          keys = '[' },
      { mode = 'n',          keys = ']' },
      { mode = { 'n', 'x' }, keys = 'g' },
      { mode = { 'n', 'x' }, keys = "'" },
      { mode = { 'n', 'x' }, keys = '`' },
      { mode = { 'n', 'x' }, keys = '"' },
      { mode = { 'i', 'c' }, keys = '<C-r>' },
      { mode = 'n',          keys = '<C-w>' },
      { mode = { 'n', 'x' }, keys = 'z' },
    },
    clues = vim.tbl_map(function(c) return clue.gen_clues[c]() end,
      { 'square_brackets', 'g', 'marks', 'registers', 'windows', 'z' }),
    window = {
      config = { width = 50 },
      scroll_down = '<Down>',
      scroll_up = '<Up>',
    },
  },
  cmdline = {},
  colors = {},
  comment = {},
  completion = { delay = { signature = 10 ^ 8 } },
  diff = { view = {
    style = 'sign',
    signs = { add = '\u{2590}', change = '\u{2590}', delete = '\u{2582}' },
  } },
  hipatterns = { highlighters = {
    trailspace = { pattern = '%f[%s]%s*$', group = 'Error' },
  } },
  icons = { default = { directory = { hl = 'MiniIconsGrey' } } },
  indentscope = {},
  jump2d = {
    spotter = require 'mini.jump2d'.builtin_opts.word_start.spotter,
    view = { n_steps_ahead = 8 },
    silent = true,
  },
  keymap = {},
  pairs = {},
  splitjoin = {},
  surround = { silent = true },
} do require('mini.' .. plug).setup(config) end

local pairs_open = MiniPairs.open
MiniPairs.open = function(ps, pat)
  return '\7u' .. pairs_open(ps, pat .. '[%p%s]')
end
local pairs_close = MiniPairs.close
MiniPairs.close = function(ps, pat)
  return pairs_close(ps, pat) .. '\7u'
end
local pairs_closeopen = MiniPairs.closeopen
MiniPairs.closeopen = function(ps, pat)
  local res = pairs_closeopen(ps, pat)
  return res:find('\7u', 1, true) and res or (res .. '\7u')
end

vim.g.miniindentscope_disable = true
