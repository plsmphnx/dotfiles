local cmds = require 'edit.cmds'
local util = require 'edit.util'

util.keys {
  i = {
    c_v = '<C-R>+',
    c_a = '<Esc>gg0VG$',
    c_z = '<Cmd>undo<CR>',
    c_y = '<Cmd>redo<CR>',
    ['2-LeftMouse'] = '<C-O>viw',
    ['2-LeftRelease'] = '<Nop>',
  },
  n = {
    ['2-LeftMouse'] = 'viw',
    ['2-LeftRelease'] = '<Nop>',
  },
  s = {
    c_x = '<C-O>"+x',
    c_c = cmds.copy,
    c_v = '<C-O>"+P',
    c_a = '<Esc>gg0VG$',
    c_z = '<Esc>u',
    c_y = '<Esc><C-R>',
  },
  c = { c_v = '<C-R>+' },
}

for mode, cmd in pairs {
  i = { '<Cmd>normal! %s<CR>', '<C-O>v%s' },
  n = { '%s', 'v%s' },
  x = { '<Esc>%s', '%s' },
  s = { '<Esc>%s', '<C-O>%s' },
} do
  for key, map in pairs {
    Down = { 'gj', '<C-N>', '$l', vim.api.nvim_buf_line_count },
    Up = { 'gk', '<C-P>', '0', function(_) return 1 end },
  } do
    for idx, mod in ipairs { '', 'S-' } do
      local move, jump = cmd[idx]:format(map[1]), cmd[idx]:format(map[3])
      vim.keymap.set(mode, '<' .. mod .. key .. '>', function()
        if vim.fn.pumvisible() == 1 then return map[2] end
        if vim.api.nvim_win_get_cursor(0)[1] == map[4](0) then return jump end
        return move
      end, { silent = true, expr = true })
    end
  end
end
