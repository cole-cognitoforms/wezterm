local wezterm = require 'wezterm'
local config = wezterm.config_builder()

-- ========================================
-- Shell Configuration
-- ========================================
config.default_prog = { 'C:/Program Files/Git/bin/bash.exe', '-i', '-l' }
config.default_cwd = wezterm.home_dir

-- ========================================
-- Font Configuration
-- ========================================
config.font = wezterm.font('0xProto Nerd Font')
config.font_size = 16.0

-- ========================================
-- Color Scheme (One Half Dark)
-- ========================================
config.colors = {
  foreground = '#dcdfe4',
  background = '#282c34',
  cursor_bg = '#a3b3cc',
  cursor_border = '#a3b3cc',
  cursor_fg = '#282c34',
  selection_bg = '#474e5d',
  selection_fg = '#dcdfe4',

  ansi = {
    '#282c34', -- black
    '#e06c75', -- red
    '#98c379', -- green
    '#e5c07b', -- yellow
    '#61afef', -- blue
    '#c678dd', -- magenta
    '#56b6c2', -- cyan
    '#dcdfe4', -- white
  },

  brights = {
    '#5a6374', -- bright black
    '#e06c75', -- bright red
    '#98c379', -- bright green
    '#e5c07b', -- bright yellow
    '#61afef', -- bright blue
    '#c678dd', -- bright magenta
    '#56b6c2', -- bright cyan
    '#dcdfe4', -- bright white
  },
}

-- ========================================
-- Appearance
-- ========================================
-- Background image with acrylic-like effect
config.background = {
  {
    source = {
      File = 'C:\\Users\\ColeDavis\\OneDrive - Cognito Forms\\Pictures\\ridges_acrylic_dark_right.jpg',
    },
    hsb = {
      brightness = 1.0,
      hue = 1.0,
      saturation = 1.0,
    },
    opacity = 1.0,
  },
  {
    source = {
      Color = '#282C34',
    },
    width = '100%',
    height = '100%',
    opacity = 0.25,  -- 75% opacity means 25% transparency overlay
  },
}

-- Window padding will be set dynamically based on pane count
-- Default padding for single pane (centered with equal left/right margins)
local single_pane_padding = {
  left = '384px',
  right = '384px',
  top = '16px',
  bottom = '16px',
}

-- Reduced padding for multiple panes
local multi_pane_padding = {
  left = '16px',
  right = '16px',
  top = '16px',
  bottom = '16px',
}

config.window_padding = single_pane_padding

-- Window decorations
config.window_decorations = 'RESIZE'
config.enable_tab_bar = true
config.hide_tab_bar_if_only_one_tab = true
config.use_fancy_tab_bar = false

-- Disable animations (matching Windows Terminal setting)
config.animation_fps = 1

-- ========================================
-- Tab Bar Configuration
-- ========================================
config.show_new_tab_button_in_tab_bar = false
config.tab_max_width = 32
config.tab_bar_at_bottom = true
-- Note: Retro tab bar doesn't show close buttons by default

-- Make tab bar transparent to match terminal background
config.window_frame = {
  font = wezterm.font({ family = '0xProto Nerd Font', weight = 'Bold' }),
  font_size = 14.0,
}

config.colors = config.colors or {}
config.colors.tab_bar = {
  background = 'rgba(0, 0, 0, 0)', -- Transparent background

  active_tab = {
    bg_color = 'rgba(40, 44, 52, 0.8)', -- Semi-transparent matching terminal bg
    fg_color = '#dcdfe4',
    intensity = 'Bold',
  },

  inactive_tab = {
    bg_color = 'rgba(40, 44, 52, 0.4)', -- More transparent for inactive tabs
    fg_color = '#5a6374',
  },

  inactive_tab_hover = {
    bg_color = 'rgba(40, 44, 52, 0.6)',
    fg_color = '#dcdfe4',
  },
}

-- Dynamic padding based on pane count and running process
wezterm.on('update-status', function(window, pane)
  local overrides = window:get_config_overrides() or {}
  local tab = window:mux_window():active_tab()

  if tab then
    local pane_count = #tab:panes()

    -- Check if nvim is running in the foreground
    local foreground_process = pane:get_foreground_process_name()
    local is_nvim = false

    if foreground_process then
      -- Match nvim, vim, or vi
      is_nvim = foreground_process:find('nvim') or
                foreground_process:find('vim') or
                foreground_process:find('vi%.exe')
    end

    if is_nvim then
      -- nvim running: no padding
      overrides.window_padding = {
        left = 0,
        right = 0,
        top = 0,
        bottom = 0,
      }
    elseif pane_count > 1 then
      -- Multiple panes: use reduced padding
      overrides.window_padding = multi_pane_padding
    else
      -- Single pane: use original padding
      overrides.window_padding = single_pane_padding
    end

    window:set_config_overrides(overrides)
  end
end)

-- ========================================
-- Key Bindings
-- ========================================
-- Leader key (like tmux)
config.leader = { key = 'a', mods = 'CTRL', timeout_milliseconds = 1000 }

config.keys = {
  -- Copy/Paste: Using default Ctrl+Shift+C/V to avoid conflict with Ctrl+C interrupt

  -- Tab management
  { key = 't', mods = 'CTRL', action = wezterm.action.SpawnTab 'CurrentPaneDomain' },
  { key = 'j', mods = 'CTRL', action = wezterm.action.ActivateTabRelative(-1) }, -- Previous tab (left)
  { key = 'k', mods = 'CTRL', action = wezterm.action.ActivateTabRelative(1) },  -- Next tab (right)
  { key = 'w', mods = 'CTRL', action = wezterm.action.CloseCurrentPane { confirm = false } },

  -- Pane splitting
  { key = 'd', mods = 'CTRL', action = wezterm.action.SplitVertical { domain = 'CurrentPaneDomain' } },
  { key = 'r', mods = 'CTRL', action = wezterm.action.SplitHorizontal { domain = 'CurrentPaneDomain' } },

  -- Pane navigation with Leader (Ctrl+A then h/j/k/l)
  { key = 'h', mods = 'LEADER', action = wezterm.action.ActivatePaneDirection 'Left' },
  { key = 'j', mods = 'LEADER', action = wezterm.action.ActivatePaneDirection 'Down' },
  { key = 'k', mods = 'LEADER', action = wezterm.action.ActivatePaneDirection 'Up' },
  { key = 'l', mods = 'LEADER', action = wezterm.action.ActivatePaneDirection 'Right' },

  -- Pane resizing with Leader+Shift (Ctrl+A then Shift+h/j/k/l)
  { key = 'H', mods = 'LEADER|SHIFT', action = wezterm.action.AdjustPaneSize { 'Left', 5 } },
  { key = 'J', mods = 'LEADER|SHIFT', action = wezterm.action.AdjustPaneSize { 'Down', 5 } },
  { key = 'K', mods = 'LEADER|SHIFT', action = wezterm.action.AdjustPaneSize { 'Up', 5 } },
  { key = 'L', mods = 'LEADER|SHIFT', action = wezterm.action.AdjustPaneSize { 'Right', 5 } },

  -- Command palette
  { key = 'p', mods = 'CTRL', action = wezterm.action.ActivateCommandPalette },

  -- Scrolling
  { key = 'UpArrow', mods = 'CTRL', action = wezterm.action.ScrollByLine(-1) },
  { key = 'DownArrow', mods = 'CTRL', action = wezterm.action.ScrollByLine(1) },

  -- Move pane to new window (WezTerm doesn't have direct equivalent, using detach instead)
  -- { key = 'e', mods = 'CTRL', action = wezterm.action.DetachDomain 'CurrentPaneDomain' },

  -- Next pane (cycle focus)
  { key = 'f', mods = 'CTRL', action = wezterm.action.ActivatePaneDirection 'Next' },

  -- Duplicate pane
  { key = 'd', mods = 'ALT|SHIFT', action = wezterm.action.SplitPane {
    direction = 'Right',
    size = { Percent = 50 },
  }},
}

-- ========================================
-- Other Settings
-- ========================================
config.automatically_reload_config = true
config.check_for_updates = true
config.show_update_window = true

-- Scrollback
config.scrollback_lines = 10000

-- Performance
config.front_end = 'WebGpu'
config.max_fps = 60

return config
