-- LSP document highlight configuration
-- Highlights references of the symbol under cursor

local M = {}

function M.setup(event, client)
  if not client or not client.server_capabilities.documentHighlightProvider then
    return
  end

  local highlight_group = vim.api.nvim_create_augroup('lsp-highlight', { clear = false })
  if #vim.api.nvim_get_autocmds({ group = highlight_group, buffer = event.buf }) > 0 then
    return
  end

  vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
    buffer = event.buf,
    group = highlight_group,
    callback = vim.lsp.buf.document_highlight,
  })

  vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
    buffer = event.buf,
    group = highlight_group,
    callback = vim.lsp.buf.clear_references,
  })

  -- Clean up on LSP detach
  vim.api.nvim_create_autocmd('LspDetach', {
    buffer = event.buf,
    group = highlight_group,
    callback = function(detach)
      for _, remaining in ipairs(vim.lsp.get_clients({ bufnr = detach.buf, method = 'textDocument/documentHighlight' })) do
        if remaining.id ~= detach.data.client_id then
          return
        end
      end
      vim.api.nvim_buf_call(detach.buf, vim.lsp.buf.clear_references)
      vim.api.nvim_clear_autocmds({ group = highlight_group, buffer = detach.buf })
    end,
  })
end

return M
