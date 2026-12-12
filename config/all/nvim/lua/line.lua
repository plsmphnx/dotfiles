local mini = require 'mini.statusline'
local pick = require 'plug.pick'

local filename = ' %t%m%r '
local location = ' %3l:%-2c '
local function win_mouse(_, _, b)
  vim.api.nvim_win_call(vim.fn.getmousepos().winid, function()
    if b == 'l' then
      pick.win { source = 'buffers', enter = false }
    elseif b == 'r' then
      vim.api.nvim_win_close(0, false)
    end
  end)
end

require 'stat'.setup({
  {
    event = 'ModeChanged',
    value = function()
      local mode, hl = mini.section_mode {}
      return '%#' .. hl .. '# ' .. mode .. ' '
    end,
  },
  {
    value = '%#Normal#' .. filename,
    mouse = win_mouse,
  },
  {
    event = { User = 'MiniDiffUpdated' },
    value = function(buf)
      local summary = vim.b[buf].minidiff_summary
      return summary and table.concat(vim.tbl_map(function(def)
        local key = def[1]:lower()
        return summary[key] and summary[key] > 0 and (
          '%#MiniDiffSign' .. def[1] .. '#' .. def[2] .. summary[key] .. ' '
        ) or ''
      end, { { 'Add', '+' }, { 'Change', '~' }, { 'Delete', '-' } }))
    end,
    mouse = function() MiniDiff.toggle_overlay() end,
  },
  {
    event = 'DiagnosticChanged',
    value = function(buf)
      local status = vim.diagnostic.status(buf):gsub(':', ' ')
      return status ~= '' and (status .. ' ')
    end,
    mouse = function()
      pick.win { source = 'diagnostics_buffer', enter = false }
    end,
  },
  '%= ',
  {
    event = { 'LspAttach', 'LspDetach' },
    value = function(buf)
      local clients = ''
      for _, client in ipairs(vim.lsp.get_clients { bufnr = buf }) do
        clients = clients .. client.name .. ' '
      end
      return clients ~= '' and ('%#Normal#\u{f013} ' .. clients)
    end,
  },
  {
    event = { OptionSet = 'filetype' },
    value = function(buf)
      local ico, hl = MiniIcons.get('filetype', vim.bo[buf].filetype)
      return '%#' .. hl .. '#' .. ico .. ' %#Normal#' .. vim.bo.filetype .. ' '
    end,
    mouse = function() Snacks.picker.filetype() end,
  },
  {
    event = { OptionSet = { 'expandtab', 'tabstop' } },
    value = function(buf)
      local tab = vim.bo[buf].expandtab and vim.bo[buf].tabstop or ''
      return '%#MiniIconsGrey#\u{f0312} %#Normal#' .. tab .. ' '
    end,
    mouse = function()
      Snacks.input.input({
        prompt = 'Indentation',
        default = tostring(vim.bo.tabstop or ''),
        win = { relative = 'win' },
      }, function(input)
        if input then
          input = tonumber(input)
          vim.bo.expandtab = input ~= nil
          vim.bo.tabstop = input
          vim.bo.shiftwidth = input
          vim.bo.softtabstop = input
        end
      end)
    end,
  },
  {
    event = 'ModeChanged',
    value = function()
      local _, hl = mini.section_mode {}
      return '%#' .. hl .. '#' .. location
    end,
  },
}, {
  {
    event = 'ModeChanged',
    value = function()
      return '\u{00A0}' .. mini.section_mode {} .. '\u{00A0}'
    end,
  },
  {
    value = filename,
    mouse = win_mouse,
  },
  '%= ',
  location,
})
