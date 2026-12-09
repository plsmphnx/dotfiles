local M = {}

M.keys = function(map)
  for mode, keys in pairs(map) do
    for key, cmd in pairs(keys) do
      key = '<' .. key:gsub('_', '-') .. '>'
      vim.keymap.set(mode, key, cmd, { silent = true })
    end
  end
end

M.opts = function(map)
  for opt, val in pairs(map) do vim.opt[opt] = val end
end

M.eol = { unix = '\n', dos = '\r\n', mac = '\r' }
M.visual = {
  v = 'v',
  V = 'V',
  ['\22'] = '\22',
  s = 'v',
  S = 'V',
  ['\19'] = '\22',
}

M.sel = function()
  local mode = M.visual[vim.fn.mode()]
  return mode and table.concat(vim.fn.getregion(
    vim.fn.getpos 'v',
    vim.fn.getpos '.',
    { type = mode }
  ), M.eol[vim.bo.fileformat])
end

return M
