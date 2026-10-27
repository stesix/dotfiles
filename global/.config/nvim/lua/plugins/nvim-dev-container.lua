return {
  'esensar/nvim-dev-container',
  cmd = {
    'DevcontainerStart',
    'DevcontainerAttach',
    'DevcontainerExec',
    'DevcontainerStop',
    'DevcontainerStopAll',
    'DevcontainerRemoveAll',
    'DevcontainerLogs',
    'DevcontainerEditNearestConfig',
  },
  dependencies = {
    'nvim-treesitter/nvim-treesitter',
  },
  config = function()
    require('devcontainer').setup({
      attach_mounts = {
        neovim_config = {
          -- enables mounting local config to /root/.config/nvim in container
          enabled = false,
          options = { 'readonly' },
        },
        -- Keep platform-specific binaries and writable state inside the container.
        neovim_data = {
          enabled = false,
          options = {},
        },
        neovim_state = {
          enabled = false,
          options = {},
        },
      },
    })
  end,
}
