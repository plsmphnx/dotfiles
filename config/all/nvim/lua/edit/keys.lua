local cmds = require 'edit.cmds'
local util = require 'edit.util'

util.keys {
  i = {
    esc = '<C-O>',
    s_esc = '<Esc>',
    c_v = '<C-R>+',
    c_z = '<Cmd>undo<CR>',
    c_y = '<Cmd>redo<CR>',
    ['2-LeftMouse'] = '<C-O>viw<C-G>',
    ['2-LeftRelease'] = '<Nop>',
  },
  v = {
    c_x = '"+x',
    c_c = cmds.copy,
    c_v = '"+P',
  },
  n = {
    esc = 'i',
    c_v = '"+gP',
    c_z = 'u',
    c_y = '<C-R>',
  },
  s = {
    esc = '<C-O>',
    s_esc = '<C-G>',
    c_z = '<Esc>ui',
    c_y = '<Esc><C-R>i',
  },
  x = {
    esc = '<C-G>',
    c_z = '<Esc>u',
    c_y = '<Esc><C-R>',
  },
  c = {
    c_v = '<C-R>+',
  },
}

for mode, cmd in pairs {
  i = {
    function(k) return '<Cmd>normal! ' .. k .. '<CR>' end,
    function(k)
      local move = vim.api.nvim_win_get_cursor(0)[2] == 0 and '' or 'l'
      return '<Esc>' .. move .. 'v<Cmd>silent! normal! ' .. k .. '<CR><C-G>'
    end,
  },
  n = {
    function(k) return k end,
    function(k) return 'v' .. k end,
  },
  x = {
    function(k) return '<Esc>' .. k end,
    function(k) return k end,
  },
  s = {
    function(k) return '<Esc>' .. k .. 'i' end,
    function(k) return '<C-G><Cmd>silent! normal! ' .. k .. '<CR><C-G>' end,
  },
} do
  for key, map in pairs {
    Down = { 'gj', '<C-N>', '$l', vim.api.nvim_buf_line_count },
    Up = { 'gk', '<C-P>', '0', function(_) return 1 end },
  } do
    for idx, mod in ipairs { '', 'S-' } do
      vim.keymap.set(mode, '<' .. mod .. key .. '>', function()
        if vim.fn.pumvisible() == 1 then return map[2] end
        if vim.api.nvim_win_get_cursor(0)[1] == map[4](0) then
          return cmd[idx](map[3])
        end
        return cmd[idx](map[1])
      end, { silent = true, expr = true })
    end
  end
end
