-- LSP Configuration & Plugins
return {
  'neovim/nvim-lspconfig',
  dependencies = {
    { 'williamboman/mason.nvim', config = true },
    'williamboman/mason-lspconfig.nvim',
    'WhoIsSethDaniel/mason-tool-installer.nvim',
    { 'j-hui/fidget.nvim', opts = {} },
    {
      'folke/lazydev.nvim',
      ft = 'lua',
      opts = {
        library = {
          { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
        },
      },
    },
  },
  config = function()
    local keymaps = require('config.lsp.keymaps')
    local highlight = require('config.lsp.highlight')
    local servers = require('config.lsp.servers')

    -- Setup LSP attach behavior
    vim.api.nvim_create_autocmd('LspAttach', {
      group = vim.api.nvim_create_augroup('lsp-attach', { clear = true }),
      callback = function(event)
        local client = vim.lsp.get_client_by_id(event.data.client_id)
        keymaps.setup(event)
        highlight.setup(event, client)
      end,
    })

    -- Register overrides before Mason automatically enables the servers.
    for name, config in pairs(servers) do
      vim.lsp.config(name, config)
    end

    require('mason-lspconfig').setup({
      ensure_installed = vim.tbl_keys(servers),
      automatic_enable = vim.tbl_keys(servers),
    })

    -- Install non-LSP tools (formatters, linters) by Mason package name.
    -- mason-lspconfig handles LSP servers above via ensure_installed.
    -- Add entries here when needed, e.g. 'stylua', 'black', 'prettier'.
    -- tree-sitter-cli is required by nvim-treesitter (main branch) to build parsers
    require('mason-tool-installer').setup({ ensure_installed = { 'tree-sitter-cli' } })
  end,
}
