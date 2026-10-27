local wezterm = require('wezterm')
local M = {}

local function normalize_cwd(pane)
  local cwd = pane:get_current_working_dir()
  if not cwd then
    return nil
  end

  if type(cwd) == 'userdata' then
    return cwd.file_path or cwd.path
  end

  local path_only = cwd:match('^%w+://[^/]*(/.*)$')
  local path = path_only or cwd

  if path:match('^/[A-Za-z]:') then
    return path:sub(2)
  end

  return path
end

local function resolve_full_path(pwd, name)
  if not name or name == '' then
    return nil
  end

  if name:sub(1, 1) == '/' or name:match('^%a:[/\\]') then
    return name
  end

  if name:sub(1, 1) == '~' then
    return name:gsub('^~', wezterm.home_dir, 1)
  end

  local base = pwd or wezterm.home_dir
  local sep = package.config:sub(1, 1)
  local needs_sep = base:sub(-1) ~= '/' and base:sub(-1) ~= '\\'

  return base .. (needs_sep and sep or '') .. name
end

local function extract_filename(uri)
  local st, m_end = uri:find('$EDITOR:')
  if st == 1 then
    -- skip past the colon
    return uri:sub(m_end + 1)
  end

  if uri:match('^file:') then
    return wezterm.url.parse(uri).file_path
  end

  return nil
end

local function extract_line_and_name(uri)
  local name = extract_filename(uri)

  if name then
    local line = 1
    -- check if name has a line number (e.g. `file:.../file.txt:123 or file:.../file.txt:123:456`)
    local start = name:find(':%d+:?%d*$')
    if start then
      -- line number is 123
      line = name:match(':(%d+)', start)
      -- remove the line number from the filename
      name = name:sub(1, start - 1)
    end

    return line, name
  end

  return nil, nil
end

local function open_in_nvim(window, full_path, line)
  if not full_path then
    return
  end

  window:spawn_tab({ args = { 'nvim', '+' .. tostring(line), '--', full_path } })
end

M.setup = function()
  wezterm.on('open-uri', function(window, pane, uri)
    if uri:match('^file:') then
      local url = wezterm.url.parse(uri)
      if
        url.host
        and url.host ~= ''
        and url.host ~= 'localhost'
        and url.host ~= wezterm.hostname()
      then
        wezterm.log_warn('Not opening a remote file URI locally: ' .. uri)
        return false
      end
    end

    local line, name = extract_line_and_name(uri)

    if name then
      local pwd = normalize_cwd(pane)
      local full_path = resolve_full_path(pwd, name)
      open_in_nvim(window, full_path, line)

      -- prevent the default action from opening in a browser
      return false
    end

    -- if email
    if uri:find('mailto:') == 1 then
      return false -- disable opening email
    end
  end)
end

return M
