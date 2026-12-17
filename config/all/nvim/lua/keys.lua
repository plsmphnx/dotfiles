local cmds = require 'cmds'
local util = require 'util'
local pick = require 'plug.pick'

util.keys {
  [{ '', 'i' }] = {
    c_s = cmds.save,
    c_s_s = cmds.save_as,
    c_f = function() pick.win { source = 'lines', pattern = util.sel() } end,
    c_s_f = function() Snacks.picker.grep { search = util.sel() } end,
    c_s_i = function() vim.lsp.buf.format() end,
    c_tab = function() Snacks.picker.buffers() end,
    c_s_tab = function() Snacks.picker.explorer() end,
    f1 = function() Snacks.picker.help { pattern = util.sel() } end,
    f2 = function() Snacks.picker.pickers() end,
    a_g = function() Snacks.lazygit.open() end,
    a_f = function() Snacks.picker.files() end
  },
  [{ '', '!', 't' }] = {
    c_q = cmds.quit,
    a_scrollwheelup = '<ScrollWheelLeft>',
    a_scrollwheeldown = '<ScrollWheelRight>',
  },
  [{ 'v' }] = {
    tab = '>gv',
    s_tab = '<gv',
  },
  [{ '' }] = {
    c_z = '<Nop>',
  },
  [{ 'i' }] = {
    esc = '<C-O>',
    c_v = '<C-R>+',
    c_a = '<Esc>gg0VG$',
    c_z = '<Cmd>undo<CR>',
    c_y = '<Cmd>redo<CR>',
    ['2-LeftMouse'] = '<C-O>viw',
  },
  [{ 's' }] = {
    esc = '<C-O>',
    c_x = '<C-O>"+x',
    c_c = cmds.copy,
    c_v = '<C-O>"+P',
    c_a = '<Esc>gg0VG$',
    c_z = '<Esc>u',
    c_y = '<Esc><C-R>',
  },
  [{ 'c' }] = {
    c_v = '<C-R>+',
  }
}

for _, c in ipairs { ',', '.', ';', ':', '!', '?', '=', '<CR>' } do
  vim.keymap.set('i', c, c .. '<C-G>u', { silent = true, nowait = true })
end

require 'nano.movement'.setup()
require 'nano.textedit'.setup {
  i = '<S-Esc>',
  n = '<Esc>',
  s = '<S-Esc>',
  x = '<Esc>',
}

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
    and '<Cmd>lua Snacks.picker.lsp_' .. val .. '()<CR>'
    or '<Cmd>lua vim.lsp.buf.' .. val .. '()<CR>',
    { silent = true, desc = val:gsub('_', ' ') })
end

vim.keymap.set('n', 'grx',
  '<Cmd>lua vim.lsp.codelens.run()<CR>',
  { silent = true, desc = 'codelens' })

--------------------------------------------------------------------------------

local dedent = {
  condition = function() return true end,
  action = function() return '<C-D>' end,
}
MiniKeymap.map_multistep('i', '<Tab>', { 'pmenu_accept', 'vimsnippet_next' })
MiniKeymap.map_multistep('i', '<S-Tab>', { 'vimsnippet_prev', dedent })
MiniKeymap.map_multistep('i', '<CR>', { 'pmenu_accept', 'minipairs_cr' })

local function mini_sel_map(key, cmd)
  cmd = '<Esc>' .. cmd .. '<Esc>'
  vim.keymap.set('s', key, cmd, { remap = true, silent = true })
end

mini_sel_map('/', 'gc')

local lr = '()[]{}<>\'\'""``'
for i = 1, #lr, 2 do mini_sel_map(lr:sub(i, i), 'sa' .. lr:sub(i, i + 1)) end

vim.keymap.set('', '<S-CR>', function()
  MiniJump2d.start {
    hooks = {
      before_start = function() vim.cmd '%foldclose' end,
      after_jump = function() vim.cmd '%foldopen' end,
    }
  }
end, { silent = true })

--------------------------------------------------------------------------------

local timer = vim.uv.new_timer()

vim.keymap.set({ 'i', 'n', 's', 'x' }, '<LeftMouse>', function()
  if timer:is_active() then timer:stop() end
  local winid = vim.fn.getmousepos().winid
  timer:start(500, 0, vim.schedule_wrap(function()
    if vim.api.nvim_get_current_win() == winid then vim.lsp.buf.hover() end
  end))
  return '<LeftMouse>'
end, { expr = true, silent = true })

vim.keymap.set({ 'i', 'n', 's', 'x' }, '<LeftDrag>', function()
  if timer:is_active() then timer:stop() end
  return '<LeftDrag>'
end, { expr = true, silent = true })

vim.keymap.set({ 'i', 'n', 's', 'x' }, '<LeftRelease>', function()
  if timer:is_active() then timer:stop() end
  return '<LeftRelease>'
end, { expr = true, silent = true })
