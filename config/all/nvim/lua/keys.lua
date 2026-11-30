local cmds = require 'edit.cmds'
local util = require 'edit.util'

util.keys {
  [{ '', 'i' }] = {
    c_s = cmds.save,
    c_s_s = cmds.save_as,
    c_f = function() Snacks.picker.lines { pattern = util.sel() } end,
    c_s_f = function() Snacks.picker.grep { search = util.sel() } end,
    c_s_i = function() vim.lsp.buf.format() end,
    c_tab = function() Snacks.picker.buffers() end,
    c_s_tab = function() Snacks.picker.explorer() end,
    f1 = function() Snacks.picker.help { pattern = util.sel() } end,
    f2 = function() Snacks.picker.pickers() end,
    a_g = function() Snacks.lazygit.open() end,
  },
  [{ '', '!', 't' }] = {
    c_q = cmds.quit,
  },
  [{ 'i', 'n' }] = {
    home = cmds.home,
  },
  [{ 'i' }] = {
    s_tab = function() MiniMove.move_line 'left' end,
  },
  [{ 'v' }] = {
    tab = function() MiniMove.move_line 'right' end,
    s_tab = function() MiniMove.move_line 'left' end,
  },
}

vim.keymap.set('', 'gr', '<Nop>', { silent = true })

vim.keymap.set('i', '<Tab>', function()
  return vim.fn.pumvisible() == 1 and (
    vim.fn.complete_info { 'selected' }.selected == -1
    and '<C-N><C-Y>' or '<C-Y>'
  ) or '<Tab>'
end, { expr = true })

local timer = vim.uv.new_timer()
local function replay(key)
  if timer:is_active() then timer:stop() end
  key = vim.api.nvim_replace_termcodes(key, true, true, true)
  vim.api.nvim_feedkeys(key, 'n', false)
end

vim.keymap.set({ '', 'i' }, '<LeftMouse>', function()
  replay '<LeftMouse>'
  local winid = vim.fn.getmousepos().winid
  timer:start(500, 0, vim.schedule_wrap(function()
    if vim.api.nvim_get_current_win() == winid then vim.lsp.buf.hover() end
  end))
end, { silent = true })

vim.keymap.set({ '', 'i' }, '<LeftDrag>', function()
  replay '<LeftDrag>'
end, { silent = true })

vim.keymap.set({ '', 'i' }, '<LeftRelease>', function()
  replay '<LeftRelease>'
end, { silent = true })
