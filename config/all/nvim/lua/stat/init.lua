local M = {}

local function _a(g, e, p, c)
  vim.api.nvim_create_autocmd(e, { group = g, pattern = p, callback = c })
end

local function _b(t, b) for k, v in pairs(t) do vim.b[b][k] = v(b) or '' end end
local function _g(t) for k, v in pairs(t) do vim.g[k] = v() or '' end end

local function _l(c, n, b)
  if c and vim.bo.buflisted then _b(c, b) end
  if n then _b(n, b) end
end

local function _s(e, t, n, f, s)
  local k, v = '__stat_' .. t .. n, e.value or e
  if type(v) == 'function' then
    local i = debug.getinfo(v, 'u')
    local l = i.nparams > 0 or i.isvararg
    local c = l and t or 'g'
    s[c][k] = v
    for a, p in pairs(type(e.event) == 'table' and e.event or { e.event }) do
      for _, q in ipairs(type(a) == 'number' and { p }
        or vim.tbl_map(function(q) return a .. '\n' .. q end,
          type(p) == 'table' and p or { p })
      ) do
        f[q] = f[q] or {}
        f[q][c] = f[q][c] or {}
        f[q][c][k] = v
      end
    end
    v = '%{%' .. (l and 'b' or 'g') .. ':' .. k .. '%}'
  end
  if e.mouse then
    _G[k] = vim.schedule_wrap(e.mouse)
    v = '%@v:lua.' .. k .. '@' .. v .. '%T'
  end
  return v .. (e.reset and '%*' or '')
end

M.setup = function(c, n)
  local sc, sn, f, s = '', '', {}, { g = {}, c = {}, n = {} }
  for i, e in ipairs(c) do sc = sc .. _s(e, 'c', i, f, s) end
  for i, e in ipairs(n) do sn = sn .. _s(e, 'n', i, f, s) end

  local g = vim.api.nvim_create_augroup('StatLine', { clear = true })

  _a(g, 'VimEnter', nil, function()
    _g(s.g)
    vim.go.statusline = sn
  end)
  _a(g, 'BufWinEnter', nil, function(ev)
    if not vim.b.__stat then
      _l(s.c, s.n, ev.buf)
      vim.b.__stat = true
    end
  end)
  _a(g, { 'BufEnter', 'WinEnter' }, nil, vim.schedule_wrap(function()
    if vim.bo.buflisted then
      if M.win and vim.api.nvim_win_is_valid(M.win) then
        vim.wo[M.win].statusline = nil
      end
      M.win = vim.api.nvim_get_current_win()
      vim.wo.statusline = sc
    end
  end))

  for a, e in pairs(f) do
    a = vim.split(a, '\n')
    if e.g then
      _a(g, a[1], a[2], vim.schedule_wrap(function()
        _g(e.g)
        vim.api.nvim__redraw { statusline = true }
      end))
    end
    if e.c or e.n then
      _a(g, a[1], a[2], vim.schedule_wrap(function(ev)
        if vim.api.nvim_buf_is_valid(ev.buf) then
          _l(e.c, e.n, ev.buf)
          vim.api.nvim__redraw { statusline = true, buf = ev.buf }
        end
      end))
    end
  end
end

return M
