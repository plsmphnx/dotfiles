local M = {}

local function _a(a, g, c)
  a, c = vim.split(a, '\n'), vim.schedule_wrap(c)
  vim.api.nvim_create_autocmd(a[1], { group = g, pattern = a[2], callback = c })
end

local function _s(e, t, n, f)
  local k, v = '__stat_' .. t .. n, e.value or e
  local s = v
  if type(v) == 'function' then
    local i = debug.getinfo(v, 'u')
    local l = i.nparams > 0 or i.isvararg
    s = '%{%' .. (l and 'b' or 'g') .. ':' .. k .. '%}'

    for a, p in pairs(type(e.event) == 'table' and e.event or { e.event }) do
      local c = l and t or 'g'
      for _, q in ipairs(type(a) == 'number' and { p }
        or vim.tbl_map(function(q) return a .. '\n' .. q end,
          type(p) == 'table' and p or { p })
      ) do
        f[q] = f[q] or {}
        f[q][c] = f[q][c] or {}
        f[q][c][k] = v
      end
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

  local sc, sn, f = '', '', {}
  for i, e in ipairs(c) do sc = sc .. _s(e, 'c', i, f) end
  for i, e in ipairs(n) do sn = sn .. _s(e, 'n', i, f) end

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
    end),
  })

  vim.api.nvim_create_autocmd('BufWinEnter', {
    group = g,
    callback = function(ev)
      for _, e in pairs(f) do
        if e.n then
          for k, v in pairs(e.n) do vim.b[k] = vim.b[k] or v(ev.buf) or '' end
        end
        if e.c and vim.bo.buflisted then
          for k, v in pairs(e.c) do vim.b[k] = vim.b[k] or v(ev.buf) or '' end
        end
      end
    end,
  })

  for a, e in pairs(f) do
    if e.g then
      for k, v in pairs(e.g) do vim.g[k] = v() or '' end
      _a(a, g, function()
        for k, v in pairs(e.g) do vim.g[k] = v() or '' end
        vim.api.nvim__redraw { statusline = true }
      end)
    end
    if e.c or e.n then
      _a(a, g, function(ev)
        if vim.api.nvim_buf_is_valid(ev.buf) then
          if e.n then
            for k, v in pairs(e.n) do vim.b[ev.buf][k] = v(ev.buf) or '' end
          end
          if e.c and vim.bo[ev.buf].buflisted then
            for k, v in pairs(e.c) do vim.b[ev.buf][k] = v(ev.buf) or '' end
          end
          vim.api.nvim__redraw { statusline = true, buf = ev.buf }
        end
      end)
    end
  end

  vim.go.statusline = sn
end

return M
