return {
  'nvim-treesitter/nvim-treesitter',
  build = ':TSUpdate',
  lazy = false,
  branch = 'main',
  dependencies = { 'neovim/nvim-lspconfig' },

  config = function()
    -- Make Mason-managed binaries (including tree-sitter-cli) visible to Neovim's
    -- vim.system() calls, which use $PATH from the Neovim process environment.
    local mason_bin = vim.fn.stdpath('data') .. '/mason/bin'
    if not vim.env.PATH:find(mason_bin, 1, true) then
      vim.env.PATH = mason_bin .. ':' .. vim.env.PATH
    end

    local parsers_to_install = {
      'vimdoc',
      'javascript',
      'typescript',
      'c',
      'lua',
      'rust',
      'jsdoc',
      'bash',
      'hcl',
      'terraform',
      'gitcommit',
      'diff',
      'git_rebase',
      'json',
      'markdown',
      'markdown_inline',
      'python',
      'templ',
    }

    require('nvim-treesitter').setup {
      ensure_installed = parsers_to_install,
      sync_install = true,
      highlight = { enable = true },
      indent = { enable = true },
    }

  local pending = {}
  local function start(buf)
    if vim.b[buf].bigfile_detected == 1 then
      return
    end
    if not pcall(vim.treesitter.start, buf) then
      if pending then
        pending[buf] = true
      end
      vim.bo[buf].syntax = 'ON'
      return
    end
    vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end

  local group = vim.api.nvim_create_augroup('treesitter-setup', { clear = true })
  if vim.fn.executable('tree-sitter') == 1 then
    -- Parsers already installed via ensure_installed above
  else
    vim.api.nvim_create_autocmd('User', {
      group = group,
      pattern = 'MasonToolsUpdateCompleted',
      once = true,
      callback = function()
        if vim.fn.executable('tree-sitter') == 1 then
          require('nvim-treesitter.install').ensure_installed(parsers_to_install)
        end
      end,
    })
  end

  vim.api.nvim_create_autocmd('FileType', {
    group = group,
    pattern = '*',
    callback = function(ev)
      start(ev.buf)
    end,
  })
end,
}
