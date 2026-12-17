local M = {}

local text = true
local function cg() vim.api.nvim_feedkeys('\7', 'nx', false) end
local cmds = {
  [true] = { n = vim.cmd.startinsert, v = cg, V = cg, ['\22'] = cg, x = cg },
  [false] = { i = vim.cmd.stopinsert, s = cg, S = cg, ['\19'] = cg },
}

local vis = { char = 'v', line = 'V', block = '\22' }
local sel = { inclusive = '', exclusive = 'l' }
local function visual_operator(mode)
  local cmd = '`[' .. vis[mode] .. '`]' .. sel[vim.o.selection]
  vim.cmd.normal { cmd, bang = true }
end

M.setup = function(cfg)
  vim.api.nvim_create_autocmd({ 'BufEnter', 'ModeChanged' }, {
    group = vim.api.nvim_create_augroup('TextEdit', { clear = true }),
    callback = vim.schedule_wrap(function()
      local cmd = cmds[vim.bo.modifiable and text][vim.api.nvim_get_mode().mode]
      if cmd then cmd() end
    end)
  })

  for mode, key in pairs(cfg) do
    local set = not cmds[false][mode]
    local cmd = cmds[set][mode]
    if cmd then
      vim.keymap.set(mode, key, function()
        if vim.bo.modifiable then
          text = set
          cmd()
        end
      end, { silent = true })
    end
  end

  for _, key in pairs(vis) do
    vim.keymap.set('n', key, function()
      if #vim.api.nvim_get_mode().mode == 1 then return key end
      vim.o.operatorfunc = visual_operator
      return 'g@'
    end, { expr = true, silent = true })
  end
end

return M
