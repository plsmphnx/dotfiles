local M = {}

local function vimcmd(cmd) return '<Cmd>lua vim.' .. cmd .. '()<CR>' end
local function picker(cmd)
  return '<C-\\><C-N><Cmd>lua Snacks.picker.' .. cmd .. '()<CR>'
end

M.default = function(event)
  local entries = {}

  if vim.lsp.get_clients { bufnr = event.buf }[1] then
    vim.list_extend(entries, {
      { 'a', '\u{ec40} \u{2502}Actions',     vimcmd 'lsp.buf.code_action' },
      { 'a', '\u{ea6c} \u{2502}Diagnostics', vimcmd 'diagnostic.open_float' },
      { 'a', '\u{ec5e} \u{2502}Definitions', picker 'lsp_definitions' },
      { 'a', '\u{eb36} \u{2502}References',  picker 'lsp_references' },
      { 'a', '-1-',                          '<Nop>' },
    })
  end

  if vim.wo.spell and #vim.spell.check(vim.fn.expand '<cword>') > 0 then
    vim.list_extend(entries, {
      { 'a', '\u{efb3} \u{2502}Spelling', picker 'spelling' },
      { 'a', '-2-',                       '<Nop>' },
    })
  end

  vim.list_extend(entries, {
    { 'v', '\u{f0c4} \u{2502}Cut',         '"+x' },
    { 'v', '\u{f0c5} \u{2502}Copy',        '"+y' },
    { 'a', '\u{f0ea} \u{2502}Paste',       '"+gP' },
    { 'v', '\u{f0ea} \u{2502}Paste',       '"+P' },
    { 'v', '\u{ee23} \u{2502}Delete',      '"_x' },
    { 'n', '\u{f0489} \u{2502}Select All', 'ggVG' },
    { 'v', '\u{f0489} \u{2502}Select All', 'gg0oG$' },
    { 'i', '\u{f0489} \u{2502}Select All', '<C-Home><C-O>VG' },
  })

  return entries
end

vim.api.nvim_del_augroup_by_name 'nvim.popupmenu'

vim.api.nvim_create_autocmd('MenuPopup', {
  group = vim.api.nvim_create_augroup('MenuPopup', { clear = true }),
  callback = function(event)
    vim.cmd.aunmenu 'PopUp'
    for _, e in ipairs((vim.b[event.buf].menu or M.default)(event) or {}) do
      vim.cmd {
        cmd = e[1] .. (e[4] and '' or 'nore') .. 'menu',
        args = { 'PopUp.' .. e[2]:gsub(' ', [[\ ]]), e[3] },
      }
    end
  end
})

return M
