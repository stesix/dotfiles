-- Run from the WezTerm config directory: lua tests/tuios.lua
local handlers = {}
local action = setmetatable({}, {
  __call = function(_, value)
    return value
  end,
  __index = function(_, name)
    return function(value)
      return { [name] = value }
    end
  end,
})
local resurrect = {
  window_state = {
    save_window_action = function()
      return {}
    end,
  },
  tab_state = {
    save_tab_action = function()
      return {}
    end,
  },
}
package.preload.wezterm = function()
  return {
    action = action,
    action_callback = function(callback)
      return callback
    end,
    plugin = {
      require = function()
        return resurrect
      end,
    },
    on = function(event, callback)
      handlers[event] = callback
    end,
  }
end
local config = {}
require('keys').apply(config)
local launch
for _, binding in ipairs(config.keys) do
  if binding.key == 't' and binding.mods == 'LEADER' then
    launch = binding.action.SpawnCommandInNewTab
  end
end
assert(launch)
assert(
  table.concat(launch.args, ' ') == '/opt/homebrew/bin/tuios attach work --create --terminal-mode'
)

require('events.window-resized').setup()
local fullscreen, width, updates = true, 1800, 0
local overrides = { font_size = 18 }
local window = {
  get_dimensions = function()
    return { is_full_screen = fullscreen, pixel_width = width }
  end,
  get_config_overrides = function()
    return overrides
  end,
  set_config_overrides = function(_, value)
    overrides = value
    updates = updates + 1
  end,
}
handlers['window-resized'](window)
assert(overrides.window_padding.left == 300 and overrides.window_padding.right == 300)
assert(overrides.font_size == 18 and updates == 1)
handlers['window-config-reloaded'](window)
assert(updates == 1)
width = 1200
handlers['window-resized'](window)
assert(overrides.window_padding.left == 200 and updates == 2)
fullscreen = false
handlers['window-resized'](window)
assert(overrides.window_padding == nil and overrides.font_size == 18 and updates == 3)
handlers['window-resized'](window)
assert(updates == 3)
print('Tuios launcher and fullscreen padding checks passed')
