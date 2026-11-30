local clue = require 'mini.clue'

for plug, config in pairs {
  ai = { silent = true },
  basics = { mappings = { enable = false }, silent = true },
  clue = {
    triggers = {
      { mode = { 'n', 'x' }, keys = '<Leader>' },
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
      config = { width = 'auto' },
      scroll_down = '<C-Down>',
      scroll_up = '<C-Up>',
    },
  },
  cmdline = {},
  colors = {},
  comment = {},
  completion = {},
  diff = { view = {
    style = 'sign',
    signs = { add = '\u{2590}', change = '\u{2590}', delete = '\u{2582}' },
  } },
  hipatterns = { highlighters = {
    trailspace = { pattern = '%f[%s]%s*$', group = 'MiniTrailspace' },
  } },
  icons = { default = { directory = { hl = 'MiniIconsGrey' } } },
  jump2d = { silent = true },
  move = {},
  surround = { silent = true },
  trailspace = {},
} do require('mini.' .. plug).setup(config) end

MiniIcons.mock_nvim_web_devicons()

MiniColors.get_colorscheme():add_transparency {
  float = true,
  statuscolumn = true,
  statusline = true,
}:apply()

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'snacks_*',
  callback = function() vim.b.minicompletion_disable = true end
})

vim.api.nvim_create_autocmd('ModeChanged', {
  group = vim.api.nvim_create_augroup('SnippetSelection', { clear = true }),
  pattern = '*:[vV\22sS\19]',
  callback = function()
    vim.o.selection = vim.snippet and vim.snippet.active()
        and 'inclusive' or 'exclusive'
  end
})

vim.keymap.set('s', '/', '<Esc>gc', { remap = true, silent = true })

for l, r in pairs {
  ['('] = ')',
  ['['] = ']',
  ['{'] = '}',
  ['<'] = '>',
  ["'"] = "'",
  ['"'] = '"',
} do
  vim.keymap.set('s', l, '<Esc>sa' .. r, { remap = true, silent = true })
end
