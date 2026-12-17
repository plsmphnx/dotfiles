local M = {}

M.setup = function()
  local smart_home = {
    [true] = { 'g^', 'g0', '^', '0' },
    [false] = { '^', '0' },
    cmp = function(old, new) return old > new end
  }
  local smart_end = {
    [true] = { vim.keycode 'g<End>l', 'g$l', 'g_l', '$l' },
    [false] = { 'g_l', '$l' },
    cmp = function(old, new) return old < new end
  }
  for mode, defn in pairs {
    i = { nil, '\15v', nil, nil },
    n = { nil, 'v', nil, nil },
    s = { '\27', '\7', nil, '\7' },
    x = { '\27', nil, nil, nil },
  } do
    for key, map in pairs {
      End = { smart_end },
      Home = { smart_home },
      Down = { smart_end, 'gj', '\14' },
      Up = { smart_home, 'gk', '\16' },
    } do
      for idx, mod in ipairs { '', 'S-' } do
        local pre, post = defn[idx], defn[idx + 2]
        local last, move, pum = map[1], map[2], map[3]
        vim.keymap.set(mode, '<' .. mod .. key .. '>', function()
          if pum and vim.fn.pumvisible() == 1 then
            return vim.api.nvim_feedkeys(pum, 'n', false)
          end
          if pre then vim.api.nvim_feedkeys(pre, 'n', false) end
          vim.schedule(function()
            local old = vim.api.nvim_win_get_cursor(0)
            if move then vim.cmd.normal { move, bang = true } end
            local new = vim.api.nvim_win_get_cursor(0)
            if old[1] == new[1] and old[2] == new[2] then
              for _, cmd in ipairs(last[vim.wo.wrap]) do
                vim.cmd.normal { cmd, bang = true }
                new = vim.api.nvim_win_get_cursor(0)
                if last.cmp(old[2], new[2]) then break end
                vim.api.nvim_win_set_cursor(0, old)
              end
            end
            if post then vim.api.nvim_feedkeys(post, 'nx', false) end
          end)
        end, { silent = true })
      end
    end
  end
end

return M
