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

    local function install_parsers()
      require('nvim-treesitter').install(parsers_to_install)
    end

    local group = vim.api.nvim_create_augroup('treesitter-setup', { clear = true })
    if vim.fn.executable('tree-sitter') == 1 then
      install_parsers()
    else
      vim.api.nvim_create_autocmd('User', {
        group = group,
        pattern = 'MasonToolsUpdateCompleted',
        once = true,
        callback = function()
          if vim.fn.executable('tree-sitter') == 1 then
            install_parsers()
          end
        end,
      })
    end

    vim.api.nvim_create_autocmd('FileType', {
      group = group,
      pattern = '*',
      callback = function(ev)
        if vim.b[ev.buf].bigfile_detected == 1 then
          return
        end
        local ok = pcall(vim.treesitter.start, ev.buf)
        if not ok then
          -- No parser available for this filetype — fall back to syntax
          vim.bo[ev.buf].syntax = 'ON'
          return
        end

        -- Enable treesitter-based indentation (experimental)
        pcall(function()
          vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end)
      end,
    })
  end,
}
