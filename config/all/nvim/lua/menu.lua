local M = {}

local function vimcmd(cmd) return '<Cmd>lua vim.' .. cmd .. '()<CR>' end
local function picker(cmd)
  return '<C-\\><C-N><Cmd>lua Snacks.picker.' .. cmd .. '()<CR>'
end

M.default = function(ev)
  local entries = {}

  if vim.lsp.get_clients { bufnr = ev.buf }[1] then
    vim.list_extend(entries, {
      { 'a', '\u{ec40} \u{2502}Actions',     vimcmd 'lsp.buf.code_action' },
      { 'a', '\u{ec5e} \u{2502}Definitions', picker 'lsp_definitions' },
      { 'a', '\u{eb36} \u{2502}References',  picker 'lsp_references' },
      { 'a', '\u{ebb9} \u{2502}Types',       picker 'lsp_type_definitions' },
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
    { 'v', '\u{f0ea} \u{2502}Paste',       '"+P' },
    { 'n', '\u{f0ea} \u{2502}Paste',       '"+gP' },
    { 'i', '\u{f0ea} \u{2502}Paste',       '<C-R>+' },
    { 'v', '\u{ee23} \u{2502}Delete',      '"_d' },
    { 'v', '\u{f0489} \u{2502}Select All', 'gg0oG$<C-G>' },
    { 'n', '\u{f0489} \u{2502}Select All', 'gg0VG$<C-G>' },
    { 'i', '\u{f0489} \u{2502}Select All', '<Esc>gg0VG$<C-G>' },
  })

  return entries
end

vim.api.nvim_del_augroup_by_name 'nvim.popupmenu'

vim.api.nvim_create_autocmd('MenuPopup', {
  group = vim.api.nvim_create_augroup('MenuPopup', { clear = true }),
  callback = function(ev)
    vim.cmd.aunmenu 'PopUp'
    for _, e in ipairs((vim.b[ev.buf].menu or M.default)(ev) or {}) do
      vim.cmd {
        cmd = e[1] .. (e[4] and '' or 'nore') .. 'menu',
        args = { 'PopUp.' .. e[2]:gsub(' ', [[\ ]]), e[3] },
      }
    end
  end
})

return M
