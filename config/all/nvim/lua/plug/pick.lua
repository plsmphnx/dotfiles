local M = {}

local icon = require 'icon'

local function list_focused(self)
  return not self.closed and self.list.win.win == vim.api.nvim_get_current_win()
end

local function list_mouse(action)
  return function(self)
    if vim.fn.getmousepos().winid == self.list.win.win then
      self:action(action)
    end
  end
end

local function single_click(...)
  return vim.tbl_deep_extend('force', {
    win = { list = { keys = { ['<LeftRelease>'] = 'mouse_confirm' } } },
    actions = { mouse_confirm = list_mouse 'confirm' },
  }, ...)
end

local function persist(...)
  return vim.tbl_deep_extend('force', {
    auto_close = false,
    jump = { close = false },
    on_change = function(self, item)
      if item and list_focused(self) then
        vim.schedule(function()
          if self:current() == item and list_focused(self) then
            self:action { 'jump', 'focus_list' }
          end
        end)
      end
    end,
    win = { list = { keys = { ['<LeftRelease>'] = 'mouse_jump' } } },
    actions = {
      confirm = { 'jump', 'close' },
      mouse_jump = list_mouse { 'jump', 'focus_list' },
    },
  }, ...)
end

local function persist_global(...)
  return persist({
    layout = { preset = 'bottom', preview = false },
    on_show = function(self)
      self.list.win:on('WinEnter', function()
        if not self.closed then self._main:update() end
      end)
    end,
  }, ...)
end

local function win_local(opts)
  return vim.tbl_deep_extend('force', {
    layout = {
      preset = 'ivy',
      preview = false,
      layout = { relative = 'win', row = -2 ^ -1024 },
    },
  }, opts or {}, {
    on_show = function(self)
      self.layout.root:on('WinResized', function()
        if vim.list_contains(vim.v.event.windows, self.main) then
          self.layout:update()
        end
      end)
      self.layout.root:on('BufWinEnter', function(_, ev)
        if vim.list_contains(vim.fn.win_findbuf(ev.buf), self.main) then
          self.opts.buf = ev.buf
          self:find { refresh = true }
        end
      end)
      if opts.on_show then opts.on_show(self) end
    end,
  })
end

local function persist_local(opts) return persist(win_local(opts)) end

local explorer_menu = {}
for mode, prefix in pairs { [''] = '', i = '<Esc>' } do
  vim.list_extend(explorer_menu, {
    { mode, '\u{f0214} \u{2502}Create', prefix .. 'a',     true },
    { mode, '-1-',                      '<Nop>' },
    { mode, '\u{eb57} \u{2502}HSplit',  prefix .. '<C-S>', true },
    { mode, '\u{eb56} \u{2502}VSplit',  prefix .. '<C-V>', true },
    { mode, '-2-',                      '<Nop>' },
    { mode, '\u{f0455} \u{2502}Rename', prefix .. 'r',     true },
    { mode, '\u{f01b4} \u{2502}Delete', prefix .. 'd',     true },
  })
end

local delta = setmetatable({}, {
  __concat = function(str)
    return str ..
        'command: delta --paging=never --syntax-theme="Visual Studio Dark+"'
  end
})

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
      keys = {
        i_esc = { '<Esc>', 'cancel', mode = { 'i', 'v' } },
        a_c_q = { '<C-Q>', 'quit', mode = { 'i', 'n', 'v' } },
      },
      actions = { quit = require 'edit.cmds'.quit },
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
      buffers = win_local {
        layout = { hidden = { 'input' } },
        sort_lastused = false,
        matcher = { sort_empty = true },
        sort = { fields = { 'file:asc' } },
        win = { list = {
          keys = {
            ['<LeftRelease>'] = 'mouse_confirm',
            ['<RightRelease>'] = 'mouse_delete',
          },
          on_buf = function(win) vim.b[win.buf].menu = function() end end
        } },
        actions = {
          mouse_confirm = list_mouse 'confirm',
          mouse_delete = list_mouse 'bufdelete',
        },
        on_show = function(self)
          local buf = vim.api.nvim_win_get_buf(self.main)
          for _, item in ipairs(self:items()) do
            if item.buf == buf then return end
            self.list:move(1)
          end
        end,
      },
      diagnostics_buffer = persist_local { layout = { hidden = { 'input' } } },
      explorer = single_click {
        layout = { hidden = { 'input' } },
        win = { list = {
          keys = { ['<Esc>'] = false },
          on_buf = function(win)
            vim.b[win.buf].menu = function() return explorer_menu end
          end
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
      pickers = single_click { layout = 'vscode' },
      select = single_click { layout = {
        hidden = { 'input' },
        preview = false,
      } },
      spelling = single_click { layout = { layout = { relative = 'win' } } },
    },
    win = vim.tbl_map(function()
      return {
        keys = {
          ['<Esc>'] = { 'cancel', mode = { 'i', 'n', 'v' } },
          ['<C-Q>'] = { 'quit', mode = { 'i', 'n', 'v' } },
        }
      }
    end, { input = true, list = true, preview = true }),
    actions = { quit = require 'edit.cmds'.quit },
  },
  quickfile = { enabled = true },
  scope = { enabled = true },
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
local function refresh_pickers(source, buf)
  for _, picker in ipairs(Snacks.picker.get { source = source }) do
    if not picker.closed and buf == vim.api.nvim_win_get_buf(picker.main) then
      picker:find { refresh = true }
    end
  end
end

vim.api.nvim_create_autocmd('DiagnosticChanged', {
  group = group,
  callback = vim.schedule_wrap(function(ev)
    refresh_pickers('diagnostics_buffer', ev.buf)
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
      callback = function() jump(unpack(args)) end
    })
    vim.cmd.stopinsert()
  else
    jump(...)
  end
end

return M
