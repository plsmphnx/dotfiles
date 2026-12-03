local mini = require 'mini.statusline'

local filename = ' %t%m%r '
local location = ' %3l:%-2c '
local function close_win(_, _, b)
  if b == 'r' then vim.api.nvim_win_close(vim.fn.getmousepos().winid, false) end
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
    event = { User = 'MiniDiffUpdated' },
    value = function(buf)
      local summary = vim.b[buf].minidiff_summary
      local status = ''
      if summary then
        for hl, sign in pairs { Add = '+', Change = '~', Delete = '-' } do
          local key = hl:lower()
          if summary[key] and summary[key] > 0 then
            status = status .. '%#MiniDiffSign' .. hl .. '# '
                .. sign .. summary[key]
          end
        end
      end
      return status
    end,
    mouse = function() MiniDiff.toggle_overlay() end,
  },
  {
    event = 'DiagnosticChanged',
    value = function(buf)
      local status = vim.diagnostic.status(buf):gsub(':', ' ')
      return status ~= '' and (' ' .. status)
    end,
    mouse = function() Snacks.picker.diagnostics_buffer { enter = false } end,
  },
  {
    value = '%#Normal#' .. filename,
    mouse = close_win,
  },
  '%= ',
  {
    event = { 'LspAttach', 'LspDetach' },
    value = function(buf)
      local clients = table.concat(vim.tbl_map(
        function(client) return client.name end,
        vim.lsp.get_clients { bufnr = buf }
      ), ' ')
      return clients ~= '' and ('%#Normal#\u{f013} ' .. clients .. ' ')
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
    event = { OptionSet = '*tab*' },
    value = function(buf)
      local tab = vim.bo[buf].expandtab and vim.bo[buf].tabstop or '\u{00bb}'
      return '%#MiniIconsGrey#\u{f0312} %#Normal#' .. tab .. ' '
    end,
    mouse = function()
      Snacks.input.input({
        prompt = 'Indentation',
        default = tostring(vim.bo.tabstop or ''),
        win = { relative = 'win' },
      }, function(input)
        if input then
          vim.bo.expandtab = input ~= ''
          vim.bo.tabstop = tonumber(input)
          vim.bo.shiftwidth = tonumber(input)
          vim.bo.softtabstop = tonumber(input)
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
    mouse = close_win,
  },
  '%= ',
  location,
})
