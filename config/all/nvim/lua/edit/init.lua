local M = {}

local util = require 'edit.util'

util.opts {
  selection = 'exclusive',
  virtualedit = 'onemore',
  keymodel = 'startsel,stopsel',
  backspace = 'indent,eol,start',
  whichwrap = '<,>,[,]',
}

require 'edit.mode'
require 'edit.keys'
require 'edit.move'

return M
