local util = require 'edit.util'

local text = true
local function cg() vim.api.nvim_feedkeys('\7', 'nx', false) end
local cmds = {
  [true] = { n = vim.cmd.startinsert, v = cg, V = cg, ['\22'] = cg, x = cg },
  [false] = { i = vim.cmd.stopinsert, s = cg, S = cg, ['\19'] = cg },
}

vim.api.nvim_create_autocmd({ 'BufEnter', 'ModeChanged' }, {
  group = vim.api.nvim_create_augroup('TextEditLock', { clear = true }),
  callback = vim.schedule_wrap(function()
    local cmd = cmds[vim.bo.modifiable and text][vim.api.nvim_get_mode().mode]
    if cmd then cmd() end
  end)
})

util.keys { i = { esc = '<C-O>' }, s = { esc = '<C-O>' } }

for mode, into in pairs { i = false, n = true, s = false, x = true } do
  local key, cmd = '<' .. (into and '' or 'S-') .. 'Esc>', cmds[into][mode]
  vim.keymap.set(mode, key, function()
    text = into
    cmd()
  end, { silent = true })
end

local vis = { char = 'v', line = 'V', block = '\22' }
local sel = { inclusive = '', exclusive = 'l' }
_G.visual_operator = function(mode)
  local cmd = '`[' .. vis[mode] .. '`]' .. sel[vim.o.selection]
  vim.cmd.normal { cmd, bang = true }
end
for _, key in ipairs { 'v', 'V', '\22' } do
  vim.keymap.set('n', key, function ()
    if #vim.api.nvim_get_mode().mode == 1 then return key end
    vim.o.operatorfunc = 'v:lua.visual_operator'
    return 'g@'
  end, { expr = true, silent = true })
end
