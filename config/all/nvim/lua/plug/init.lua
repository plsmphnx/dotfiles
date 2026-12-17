local c = require 'vscode.colors'.get_colors()

require 'vscode'.setup {
  transparent = true,
  group_overrides = {
    FloatBorder = { link = 'WinSeparator' },
    PmenuBorder = { link = 'FloatBorder' },
    StatusLine = { link = 'WinSeparator' },
    StatusLineNC = { link = 'StatusLine' },

    ['@variable'] = { fg = c.d_blue_110 },

    SnacksPickerBorder = { fg = c.d_gray_130 },

    SnacksInputBorder = { link = 'SnacksPickerBorder' },
    SnacksInputTitle = { link = 'SnacksPickerTitle' },
    SnacksInputIcon = { link = 'SnacksPickerIcon' },

    Added = { fg = c.d_green_30 },
    Removed = { fg = c.d_red_40 },
    Changed = { fg = c.d_blue_60 },

    MiniIconsAzure = { fg = c.d_blue_100 },
    MiniIconsBlue = { fg = c.d_blue_60 },
    MiniIconsCyan = { fg = c.d_green_50 },
    MiniIconsGreen = { fg = c.d_green_30 },
    MiniIconsGrey = { fg = c.d_gray_120 },
    MiniIconsOrange = { fg = c.d_orange_10 },
    MiniIconsPurple = { fg = c.d_blue_50 },
    MiniIconsRed = { fg = c.d_red_40 },
    MiniIconsYellow = { fg = c.d_yellow_30 },

    MiniJump2dSpot = { fg = c.d_gray_170 },
    MiniJump2dSpotAhead = { fg = c.d_gray_120 },

    MiniStatuslineModeNormal = { fg = '#000000', bg = c.d_blue_60 },
    MiniStatuslineModeInsert = { fg = '#000000', bg = c.d_green_30 },
    MiniStatuslineModeVisual = { fg = '#000000', bg = c.d_orange_10 },
    MiniStatuslineModeReplace = { fg = '#000000', bg = c.d_red_40 },
    MiniStatuslineModeCommand = { fg = '#000000', bg = c.d_blue_50 },
    MiniStatuslineModeOther = { fg = '#000000', bg = c.d_yellow_30 },
  },
}

vim.cmd.colorscheme 'vscode'

require 'guess-indent'.setup {}

require 'plug.mini'
require 'plug.pick'

MiniColors.get_colorscheme():add_transparency {
  float = true,
  statuscolumn = true,
  statusline = true,
}:apply()

local group = vim.api.nvim_create_augroup('PluginDisable', { clear = true })

vim.api.nvim_create_autocmd('FileType', {
  group = group,
  pattern = 'snacks_*',
  callback = function() vim.b.minicompletion_disable = true end
})

vim.api.nvim_create_autocmd('VimEnter', {
  group = group,
  once = true,
  callback = function()
    for g, r in pairs {
      MiniIndentscope = false,
      snacks_history = 'snacks.picker.util.history',
    } do
      if r then require(r) end
      vim.api.nvim_clear_autocmds { group = g }
    end
  end
})
