local M = {}

local function _s(e, k, g, b)
  local v = e.value or e
  local s = v
  if type(v) == 'function' then
    local i = debug.getinfo(v, 'u')
    local l = i.nparams > 0 or i.isvararg

    if l then b[k] = v else vim.g[k] = v() or '' end
    s = '%{%' .. (l and 'b' or 'g') .. ':' .. k .. '%}'

    for a, p in pairs(type(e.event) == 'table' and e.event or { e.event }) do
      vim.api.nvim_create_autocmd(type(a) == 'number' and p or a, {
        group = g,
        pattern = type(a) ~= 'number' and p or nil,
        callback = vim.schedule_wrap(l and function(ev)
          vim.b[ev.buf][k] = v(ev.buf) or ''
          vim.api.nvim__redraw { statusline = true, valid = true, buf = ev.buf }
        end or function()
          vim.g[k] = v() or ''
          vim.api.nvim__redraw { statusline = true, valid = true }
        end)
      })
    end
  end

  if e.mouse then
    _G[k] = vim.schedule_wrap(e.mouse)
    s = '%@v:lua.' .. k .. '@' .. s .. '%T'
  end
  return s .. '%*'
end

M.setup = function(c, n)
  local g = vim.api.nvim_create_augroup('StatLine', { clear = true })

  local sc, sn, b = '', '', {}
  for i, e in ipairs(c) do sc = sc .. _s(e, '__stat_c' .. i, g, b) end
  for i, e in ipairs(n) do sn = sn .. _s(e, '__stat_n' .. i, g, b) end

  vim.api.nvim_create_autocmd({ 'BufEnter', 'WinEnter' }, {
    group = g,
    callback = vim.schedule_wrap(function()
      if vim.bo.buflisted then
        if M.win and vim.api.nvim_win_is_valid(M.win) then
          vim.wo[M.win].statusline = nil
        end
        M.win = vim.api.nvim_get_current_win()
        vim.wo.statusline = sc
      end
    end)
  })

  vim.api.nvim_create_autocmd('BufWinEnter', {
    group = g,
    callback = function(ev)
      if vim.bo.buflisted then
        for k, v in pairs(b) do vim.b[k] = vim.b[k] or v(ev.buf) or '' end
      end
    end
  })

  vim.go.statusline = sn
end

return M
