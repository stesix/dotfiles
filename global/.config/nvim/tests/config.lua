-- Run from the config directory: nvim --headless -u NONE -l tests/config.lua
-- Stub plugin entry points so checks never install tools or start language servers.
package.path = './lua/?.lua;./lua/?/init.lua;' .. package.path

local servers = require('config.lsp.servers')
local mason_calls = 0
package.loaded['mason-lspconfig'] = {
  setup = function(opts)
    mason_calls = mason_calls + 1
    assert(vim.deep_equal(vim.lsp.config.lua_ls.settings, servers.lua_ls.settings))
    assert(vim.deep_equal(vim.lsp.config.lua_ls.root_markers, servers.lua_ls.root_markers))
    assert(vim.deep_equal(vim.lsp.config.pyright.settings, servers.pyright.settings))
    table.sort(opts.ensure_installed)
    table.sort(opts.automatic_enable)
    local names = vim.tbl_keys(servers)
    table.sort(names)
    assert(vim.deep_equal(opts.ensure_installed, names))
    assert(vim.deep_equal(opts.automatic_enable, names))
  end,
}
package.loaded['mason-tool-installer'] = { setup = function() end }
dofile('lua/plugins/lsp-config.lua').config()
assert(mason_calls == 1)

dofile('lua/basic_settings.lua')
assert(vim.tbl_contains(vim.opt.complete:get(), 'o'))

local installs, starts = 0, 0
package.loaded['nvim-treesitter'] = {
  install = function(parsers)
    installs = installs + 1
    assert(vim.tbl_contains(parsers, 'json'))
    assert(vim.tbl_contains(parsers, 'terraform'))
  end,
}
local executable = vim.fn.executable
local cli_installed = false
vim.fn.executable = function(name)
  assert(name == 'tree-sitter')
  return cli_installed and 1 or 0
end
local start = vim.treesitter.start
vim.treesitter.start = function()
  starts = starts + 1
end
local treesitter = dofile('lua/plugins/treesitter.lua')
treesitter.config()
assert(installs == 0)
cli_installed = true
vim.api.nvim_exec_autocmds('User', { pattern = 'MasonToolsUpdateCompleted' })
assert(installs == 1)
vim.api.nvim_exec_autocmds('User', { pattern = 'MasonToolsUpdateCompleted' })
assert(installs == 1, 'installer event must only be handled once')
treesitter.config()
assert(installs == 2, 'install parsers when the CLI already exists')
vim.b.bigfile_detected = 1
vim.api.nvim_exec_autocmds('FileType', { buffer = 0 })
assert(starts == 0, 'skip Tree-sitter for big files')
vim.b.bigfile_detected = 0
vim.api.nvim_exec_autocmds('FileType', { buffer = 0 })
assert(starts == 1)
vim.fn.executable = executable
vim.treesitter.start = start

dofile('lua/config/filetypes.lua')
for filename, expected in pairs({
  ['example.tfstate'] = 'json',
  ['example.tfstate.backup'] = 'json',
  ['example.tfvars'] = 'terraform',
  ['example.tfstack.hcl'] = 'terraform',
  ['example.tfdeploy.hcl'] = 'terraform',
}) do
  assert(vim.filetype.match({ filename = filename }) == expected, filename)
end

local fs_stat = vim.uv.fs_stat
vim.uv.fs_stat = function()
  return { type = 'directory' }
end
local lazy_calls = 0
package.loaded.lazy = {
  setup = function(opts, extra)
    lazy_calls = lazy_calls + 1
    assert(extra == nil, 'Lazy options must be in a single table')
    assert(opts.spec == 'plugins')
    assert(opts.change_detection.notify == false)
    assert(type(opts.ui.icons) == 'table')
  end,
}
dofile('lua/lazy_init.lua')
vim.uv.fs_stat = fs_stat
assert(lazy_calls == 1)

local container_calls = 0
package.loaded.devcontainer = {
  setup = function(opts)
    container_calls = container_calls + 1
    assert(opts.attach_mounts.neovim_config.enabled == false)
    assert(opts.attach_mounts.neovim_data.enabled == false)
    assert(opts.attach_mounts.neovim_state.enabled == false)
  end,
}
dofile('lua/plugins/nvim-dev-container.lua').config()
assert(container_calls == 1)

print('Config checks passed')
