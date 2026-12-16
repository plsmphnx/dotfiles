local M = {}

local util = require 'edit.util'

local function save(buf)
  if buf and buf ~= vim.api.nvim_get_current_buf() then
    vim.api.nvim_buf_call(buf, save)
  else
    vim.cmd.update { mods = { silent = true } }
  end
end

M.save = function(buf, next, ...)
  if vim.api.nvim_buf_get_name(buf or 0) == '' then
    M.save_as(buf, next, ...)
  else
    save(buf)
    if next then next(...) end
  end
end

M.save_as = function(buf, next, ...)
  local args = { ... }
  local default = vim.api.nvim_buf_get_name(buf or 0)
  if default == '' then default = vim.fn.getcwd() .. '/' end
  vim.ui.input({ prompt = 'Save As', default = default }, function(input)
    if input then
      vim.api.nvim_buf_set_name(buf or 0, input)
      save(buf)
      if next then next(unpack(args)) end
    end
  end)
end

M.confirm = function(buf, next, ...)
  local args = { ... }
  local name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(buf or 0), ':.')
  if name == '' then name = vim.fn.gettext 'Untitled' end
  local opts = vim.split(vim.fn.gettext '&Yes\n&No':gsub('&', ''), '\n')
  vim.ui.select(opts, {
    prompt = vim.fn.gettext 'Save changes to "%s"?':format(name),
  }, function(item)
    if item == opts[1] then
      M.save(buf, next, unpack(args))
    elseif item == opts[2] and next then
      next(unpack(args))
    end
  end)
end

M.quit = function()
  local unsaved = vim.tbl_filter(function(buf)
    return vim.bo[buf].buflisted and vim.bo[buf].modified
  end, vim.api.nvim_list_bufs())
  if #unsaved == 0 then return vim.cmd.quitall { bang = true } end
  local first = table.remove(unsaved, 1)
  local function next(tail, ...)
    if not tail then return vim.cmd.quitall { bang = true } end
    M.confirm(tail, next, ...)
  end
  M.confirm(first, next, unpack(unsaved))
end

local smart_home = {
  [true] = { 'g^', 'g0', '^', '0' },
  [false] = { '^', '0' },
}
M.smart_home = function()
  local col = vim.api.nvim_win_get_cursor(0)[2]
  for _, cmd in ipairs(smart_home[vim.wo.wrap]) do
    vim.cmd.normal { cmd, bang = true }
    local new = vim.api.nvim_win_get_cursor(0)[2]
    if new < col then return end
    col = new
  end
end

local smart_end = {
  [true] = {
    [true] = { 'g$', 'g_l', '$', 'l' },
    [false] = { 'g$', 'g_', '$' },
  },
  [false] = {
    [true] = { 'g_l', '$', 'l' },
    [false] = { 'g_', '$' },
  },
}
M.smart_end = function()
  local col = vim.api.nvim_win_get_cursor(0)[2]
  for _, cmd in ipairs(smart_end[vim.wo.wrap][vim.fn.mode() == 'i']) do
    vim.cmd.normal { cmd, bang = true }
    local new = vim.api.nvim_win_get_cursor(0)[2]
    if new > col then return end
    col = new
  end
end

M.copy = function() vim.fn.setreg('+', util.sel() or '') end

return M
