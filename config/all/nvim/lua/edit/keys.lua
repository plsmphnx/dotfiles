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
