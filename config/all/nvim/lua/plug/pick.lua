local M = {}

local icon = require 'icon'

local function focused(self, win)
  return not self.closed and self[win].win.win == vim.api.nvim_get_current_win()
end

local function refresh(self, buf, always)
  if always or self.input.filter.current_buf ~= buf then
    self.opts.buf = buf
    self.input.filter.current_buf = buf
    self.input.filter.file = vim.api.nvim_buf_get_name(buf)
    self:find()
  end
end

local function with_cb(name, defs, opts)
  return vim.tbl_deep_extend('force', defs, opts or {}, {
    [name] = function(...)
      defs[name](...)
      if opts[name] then opts[name](...) end
    end
  })
end

local function add_mouse(action, opts)
  local keys, actions = {}, {}
  for key, act in pairs(action) do
    local k, a = '<' .. key .. 'Mouse>', 'mouse_' .. key
    keys[k] = { a .. '_down', expr = true }
    keys['<' .. key .. 'Release>'] = a .. '_up'
    actions[a .. '_down'] = function(self)
      self.touched = true
      return k
    end
    actions[a .. '_up'] = function(self)
      if self.touched then self:action(act) end
    end
  end
  return with_cb('on_show', {
    win = { list = { keys = keys } },
    actions = actions,
    on_show = vim.schedule_wrap(function(self)
      if focused(self, 'input') then self.touched = true end
    end),
  }, opts)
end

local function single_click(opts)
  return add_mouse({ Left = 'confirm' }, opts)
end

local function persist(opts)
  return add_mouse({ Left = { 'jump', 'focus_list' } }, with_cb('on_change', {
    auto_close = false,
    jump = { close = false },
    on_change = function(self, item)
      if item and focused(self, 'list') and self.touched then
        vim.schedule(function()
          if self:current() == item and focused(self, 'list') then
            self:action { 'jump', 'focus_list' }
          end
        end)
      end
    end,
    actions = { confirm = { 'jump', 'close' } },
  }, opts))
end

local function persist_global(opts)
  return persist(with_cb('on_show', {
    layout = { preset = 'bottom', preview = false },
    on_show = function(self)
      self.list.win:on('WinEnter', function()
        if not self.closed then self._main:update() end
      end)
    end,
  }, opts))
end

local function win_local(opts)
  return with_cb('on_show', {
    layout = {
      preset = 'ivy',
      preview = false,
      layout = { relative = 'win', row = -2 ^ -1024 },
    },
    on_show = function(self)
      self.layout.root:on('WinResized', function()
        if vim.list_contains(vim.v.event.windows, self.main) then
          self.layout:update()
        end
      end)
      self.layout.root:on('BufWinEnter', function(_, ev)
        if vim.list_contains(vim.fn.win_findbuf(ev.buf), self.main) then
          refresh(self, ev.buf)
        end
      end)
    end,
  }, opts)
end

local function persist_local(opts) return persist(win_local(opts)) end

local explorer_menu = {}
for mode, prefix in pairs { [''] = '', i = '<Esc>' } do
  vim.list_extend(explorer_menu, {
    { mode, '\u{f0214}', 'Create', prefix .. 'a',     true },
    { mode, false,       '-1-',    '<Nop>' },
    { mode, '\u{eb57}',  'HSplit', prefix .. '<C-S>', true },
    { mode, '\u{eb56}',  'VSplit', prefix .. '<C-V>', true },
    { mode, false,       '-2-',    '<Nop>' },
    { mode, '\u{f0455}', 'Rename', prefix .. 'r',     true },
    { mode, '\u{f01b4}', 'Delete', prefix .. 'd',     true },
  })
end

local delta = setmetatable({}, {
  __concat = function(str)
    return str ..
        'command: delta --paging=never --syntax-theme="Visual Studio Dark+"'
  end
})

local cua_actions = {
  quit = require 'edit.cmds'.quit,
  copy = require 'edit.cmds'.copy,
  paste = function()
    local keys = ({ i = '\18+', s = '\15"+P' })[vim.fn.mode()]
    if keys then vim.api.nvim_feedkeys(keys, 'n', false) end
  end,
}

require 'snacks'.setup {
  bigfile = { enabled = true },
  explorer = { enabled = true },
  indent = {
    enabled = true,
    animate = { enabled = false },
    scope = { enabled = true },
  },
  input = {
    enabled = true,
    win = {
      relative = 'cursor',
      keys = {
        i_esc = { '<Esc>', 'cancel', mode = { 'i', 'v' } },
        c_c = { '<C-C>', 'copy', mode = { 's' } },
        c_v = { '<C-V>', 'paste', mode = { 'i', 's' } },
      },
      actions = cua_actions,
      on_win = function(win)
        win:on('WinLeave', function()
          if win:valid() then win:execute 'cancel' end
        end)
      end,
    },
  },
  lazygit = {
    enabled = true,
    config = { git = { diffRenderers = { delta } } },
  },
  picker = {
    enabled = true,
    hidden = true,
    ignored = true,
    icons = { diagnostics = {
      Error = icon.diagnostics.error .. ' ',
      Warn = icon.diagnostics.warn .. ' ',
      Hint = icon.diagnostics.hint .. ' ',
      Info = icon.diagnostics.info .. ' ',
    } },
    layouts = {
      ivy = { layout = { height = 1 / 4 } },
      sidebar = { layout = { width = 1 / 5 } },
    },
    sources = {
      buffers = win_local(add_mouse({ Left = 'confirm', Right = 'bufdelete' }, {
        layout = { hidden = { 'input' } },
        sort_lastused = false,
        matcher = { sort_empty = true },
        sort = { fields = { 'file:asc' } },
        win = { list = {
          on_buf = function(win) vim.b[win.buf].menu = function() end end
        } },
        on_show = function(self)
          local buf = vim.api.nvim_win_get_buf(self.main)
          for _, item in ipairs(self:items()) do
            if item.buf == buf then return end
            self.list:move(1)
          end
        end,
      })),
      diagnostics_buffer = persist_local { layout = { hidden = { 'input' } } },
      explorer = single_click {
        layout = { hidden = { 'input' } },
        win = { list = {
          keys = { ['<Esc>'] = false },
          on_buf = function(win)
            vim.b[win.buf].menu = function() return explorer_menu end
          end,
        } },
      },
      filetype = single_click {
        title = 'File Type',
        finder = function()
          return vim.tbl_map(function(ft)
            return { text = ft }
          end, vim.fn.getcompletion('', 'filetype'))
        end,
        layout = { preset = 'vscode', layout = { relative = 'win' } },
        format = function(item)
          return {
            { MiniIcons.get('filetype', item.text) },
            { ' ',                                 virtual = true },
            { item.text,                           'Normal' },
          }
        end,
        confirm = function(picker, item)
          picker:close()
          if item then vim.bo.filetype = item.text end
        end,
      },
      grep = persist_global {
        follow = true,
        matcher = { fuzzy = false },
        args = { '--sort=path' },
      },
      lines = persist_local {
        matcher = { fuzzy = false },
        sort = { fields = { 'idx' } },
      },
      lsp_definitions = persist_global { layout = { hidden = { 'input' } } },
      lsp_references = persist_global { layout = { hidden = { 'input' } } },
      lsp_symbols = persist_global { layout = {
        preset = 'right',
        hidden = { 'input' },
      } },
      pickers = single_click { layout = 'vscode' },
      select = single_click { layout = {
        hidden = { 'input' },
        preview = false,
        layout = { relative = 'cursor' },
      } },
      spelling = single_click { layout = { layout = { relative = 'win' } } },
    },
    win = {
      input = { keys = {
        ['<Esc>'] = { 'cancel', mode = { 'i', 'n', 'v' } },
        ['<C-Q>'] = { 'quit', mode = { 'i', 'n', 'v' } },
        ['<C-C>'] = { 'copy', mode = { 's' } },
        ['<C-V>'] = { 'paste', mode = { 'i', 's' } },
      } },
      list = { keys = {
        ['<Esc>'] = { 'cancel', mode = { 'i', 'n', 'v' } },
        ['<C-Q>'] = { 'quit', mode = { 'i', 'n', 'v' } },
      } },
      preview = { keys = {
        ['<Esc>'] = { 'cancel', mode = { 'i', 'n', 'v' } },
        ['<C-Q>'] = { 'quit', mode = { 'i', 'n', 'v' } },
      } },
    },
    actions = cua_actions,
  },
  quickfile = { enabled = true },
  statuscolumn = {
    enabled = true,
    folds = { open = true, git_hl = true },
  },
  styles = {
    minimal = { wo = {
      fillchars = 'eob: ,lastline:\u{2026},stl:\u{2500},stlnc:\u{2500}',
    } },
    split = { wo = {
      statusline = '%@v:lua.snacks_picker_close@%=%T',
    } }
  },
  words = { enabled = true },
}

_G.snacks_picker_close = function()
  local winid = vim.fn.getmousepos().winid
  for _, picker in ipairs(Snacks.picker.get()) do
    if picker.layout.root.win == winid then picker:close() end
  end
end

local group = vim.api.nvim_create_augroup('SnacksRefresh', { clear = true })
local function refresh_pickers(source, buf, always)
  for _, picker in ipairs(Snacks.picker.get { source = source }) do
    if not picker.closed and buf == vim.api.nvim_win_get_buf(picker.main) then
      refresh(picker, buf, always)
    end
  end
end

vim.api.nvim_create_autocmd('DiagnosticChanged', {
  group = group,
  callback = vim.schedule_wrap(function(ev)
    if vim.api.nvim_buf_is_valid(ev.buf) then
      refresh_pickers('diagnostics_buffer', ev.buf, true)
    end
  end)
})

vim.api.nvim_create_autocmd('BufEnter', {
  group = group,
  callback = vim.schedule_wrap(function(ev)
    if vim.api.nvim_buf_is_valid(ev.buf) and vim.bo[ev.buf].buflisted then
      refresh_pickers('lsp_symbols', ev.buf)
    end
  end)
})

vim.api.nvim_create_autocmd('VimEnter', {
  group = group,
  callback = function()
    require 'snacks.picker.util.history'
    vim.api.nvim_clear_autocmds { group = 'snacks_history' }
  end
})

M.win = function(opts)
  local win = vim.api.nvim_get_current_win()
  for _, pick in ipairs(Snacks.picker.get { source = opts.source }) do
    if pick.main == win then return pick:close() end
  end
  return require 'snacks.picker.core.picker'.new(opts)
end

local actions = require 'snacks.picker.actions'
local jump = actions.jump
actions.jump = function(...)
  if vim.fn.mode() == 'i' then
    local args = { ... }
    vim.api.nvim_create_autocmd('InsertLeave', {
      once = true,
      nested = true,
      callback = function() jump(unpack(args)) end
    })
    vim.cmd.stopinsert()
  else
    jump(...)
  end
end

return M
