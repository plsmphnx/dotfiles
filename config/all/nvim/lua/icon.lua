local M = {}

M.diagnostics = {
  error = '\u{ea87}',
  warn  = '\u{ea6c}',
  hint  = '\u{ec40}',
  info  = '\u{ea74}',
}

vim.diagnostic.config { signs = { text = {
  [vim.diagnostic.severity.ERROR] = M.diagnostics.error,
  [vim.diagnostic.severity.WARN]  = M.diagnostics.warn,
  [vim.diagnostic.severity.HINT]  = M.diagnostics.hint,
  [vim.diagnostic.severity.INFO]  = M.diagnostics.info,
} } }

return M
