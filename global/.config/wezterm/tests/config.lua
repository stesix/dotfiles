-- Run from the WezTerm config directory: lua tests/config.lua
local handlers = {}
local wezterm = {
  home_dir = '/Users/test',
  hostname = function()
    return 'local-host'
  end,
  log_warn = function() end,
  on = function(event, callback)
    handlers[event] = callback
  end,
  url = {
    parse = function(uri)
      local host, path = uri:match('^file://([^/]*)(/.*)$')
      assert(path, 'Expected a file URI')
      return {
        host = host,
        file_path = path:gsub('%%(%x%x)', function(hex)
          return string.char(tonumber(hex, 16))
        end),
      }
    end,
  },
}
package.preload.wezterm = function()
  return wezterm
end
require('events.open-uri').setup()
local spawned
local window = {
  spawn_tab = function(_, args)
    spawned = args
  end,
}
local pane = {
  get_current_working_dir = function()
    return '/tmp'
  end,
}
local function check_uri(uri, path, line)
  spawned = nil
  assert(handlers['open-uri'](window, pane, uri) == false)
  if not path then
    assert(not spawned)
    return
  end
  assert(
    table.concat(spawned.args, '\0')
      == table.concat({ 'nvim', '+' .. (line or '1'), '--', path }, '\0')
  )
end
check_uri('file:///tmp/a%20b.txt:12:3', '/tmp/a b.txt', '12')
check_uri('file:///tmp/$(id).txt', '/tmp/$(id).txt')
check_uri('file://remote-host/tmp/test.txt')
check_uri('file://localhost/tmp/test.txt', '/tmp/test.txt')
check_uri('file://local-host/tmp/test.txt', '/tmp/test.txt')
check_uri('$EDITOR:dir/test.txt:42', '/tmp/dir/test.txt', '42')
check_uri('$EDITOR:/tmp/dir:123/test.txt', '/tmp/dir:123/test.txt')
print('File URI checks passed')

wezterm.nerdfonts = setmetatable({}, {
  __index = function()
    return '*'
  end,
})
wezterm.color = {
  get_builtin_schemes = function()
    return {
      ['Catppuccin Mocha'] = {
        foreground = '#ffffff',
        background = '#000000',
        ansi = { '', '', '', '', '#ff00ff' },
      },
    }
  end,
}
wezterm.format = function(cells)
  for _, cell in ipairs(cells) do
    if cell.Foreground then
      assert(cell.Foreground.Color ~= '')
    end
  end
  return cells
end
require('events.left-status').setup()
local left_status
handlers['update-right-status']({
  active_key_table = function()
    return 'test'
  end,
  leader_is_active = function()
    return true
  end,
  set_left_status = function(_, cells)
    left_status = wezterm.format(cells)
  end,
})
assert(#left_status > 0)

local truncated_title, available_width
wezterm.column_width = function(text)
  return #text
end
wezterm.truncate_right = function(text, width)
  truncated_title, available_width = text, width
  return 'cut'
end
require('events.tab-title').setup()
local tab = {
  tab_title = '日本語のタブ',
  tab_index = 9,
  panes = {},
  active_pane = { foreground_process_name = '/bin/bash', title = 'shell' },
}
handlers['format-tab-title'](tab, {}, {}, {}, false, 20)
assert(truncated_title == tab.tab_title and available_width == 11)
tab.tab_title = ''
handlers['format-tab-title'](tab, {}, {}, {}, false, 4)
assert(truncated_title == 'bash' and available_width == 0)
print('Status and tab title checks passed')
