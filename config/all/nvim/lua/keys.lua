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
    a_scrollwheelup = '<ScrollWheelLeft>',
    a_scrollwheeldown = '<ScrollWheelRight>',
  },
  [{ 'i', 'n' }] = {
    Home = cmds.smart_home,
    End = cmds.smart_end,
  },
  [{ 'i' }] = {
    s_tab = function() MiniMove.move_line 'left' end,
  },
  [{ 'v' }] = {
    tab = function() MiniMove.move_line 'right' end,
    s_tab = function() MiniMove.move_line 'left' end,
  },
}

--------------------------------------------------------------------------------

vim.keymap.set('i', '<Tab>', function()
  return vim.fn.pumvisible() == 1 and (
    vim.fn.complete_info { 'selected' }.selected == -1
    and '<C-N><C-Y>' or '<C-Y>'
  ) or '<Tab>'
end, { expr = true })

for _, c in ipairs { ',', '.', ';', ':', '!', '?', '=', '<CR>' } do
  vim.keymap.set('i', c, c .. '<C-G>u', { silent = true, nowait = true })
end

--------------------------------------------------------------------------------

vim.keymap.set('n', 'gr', '<Nop>', { silent = true, desc = '+LSP' })

for key, val in pairs {
  a = 'code_action',
  d = 'definitions',
  D = 'declarations',
  i = 'implementations',
  n = 'rename',
  r = 'references',
  t = 'type_definitions',
} do
  vim.keymap.set('n', 'gr' .. key, Snacks.picker['lsp_' .. val]
    and '<C-\\><C-N><Cmd>lua Snacks.picker.lsp_' .. val .. '()<CR>'
    or '<Cmd>lua vim.lsp.buf.' .. val .. '()<CR>',
    { silent = true, desc = val:gsub('_', ' ') })
end

vim.keymap.set('n', 'grx',
  '<Cmd>lua vim.lsp.codelens.run()<CR>',
  { silent = true, desc = 'codelens' })

--------------------------------------------------------------------------------

vim.keymap.set('s', '/', '<Esc>gc', { remap = true, silent = true })

for l, r in pairs {
  ['('] = ')',
  ['['] = ']',
  ['{'] = '}',
  ['<'] = '>',
  ["'"] = "'",
  ['"'] = '"',
  ['`'] = '`',
} do
  vim.keymap.set('s', l, '<Esc>sa' .. r, { remap = true, silent = true })
end

vim.keymap.set('', '<S-CR>', function()
  MiniJump2d.start({
    hooks = {
      before_start = function() vim.cmd '%foldclose' end,
      after_jump = function() vim.cmd '%foldopen' end,
    }
  })
end, { silent = true })

--------------------------------------------------------------------------------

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
