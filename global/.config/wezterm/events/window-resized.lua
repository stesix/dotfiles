local wezterm = require('wezterm')
local mmath = require('utils.math')

local M = {}

-- In full-screen mode, constrain content to the middle two-thirds of the screen
-- width using symmetric left/right padding. Clears the override when not
-- full-screen so the normal config value is restored.
local recompute_padding = function(window)
  local window_dims = window:get_dimensions()
  local overrides = window:get_config_overrides() or {}

  if not window_dims.is_full_screen then
    if not overrides.window_padding then
      -- not changing anything
      return
    end
    overrides.window_padding = nil
  else
    local padding = mmath.round(window_dims.pixel_width / 6)
    local new_padding = {
      left = padding,
      right = padding,
      top = 0,
      bottom = 0,
    }
    if overrides.window_padding and new_padding.left == overrides.window_padding.left then
      -- padding is the same, avoid triggering further changes
      return
    end
    overrides.window_padding = new_padding
  end

  window:set_config_overrides(overrides)
end

M.setup = function()
  wezterm.on('window-resized', function(window, pane)
    recompute_padding(window)
  end)

  wezterm.on('window-config-reloaded', function(window)
    recompute_padding(window)
  end)
end

return M
