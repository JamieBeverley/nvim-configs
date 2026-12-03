local wezterm = require 'wezterm'
local act = wezterm.action
local config = wezterm.config_builder()
wezterm.log_info('repo config loaded: wsl.exe --cd binding')

-- Same file is used on Windows (reaching into WSL) and native Linux (symlinked to ~/.config/wezterm/wezterm.lua)
local is_windows = wezterm.target_triple:find('windows') ~= nil

if is_windows then
    -- Must match a name from `wsl.exe -l`
    config.default_domain = 'WSL:Ubuntu'

    local wsl_domains = wezterm.default_wsl_domains()
    for _, dom in ipairs(wsl_domains) do
        if dom.name == 'WSL:Ubuntu' then
            dom.default_cwd = '/home/jamie'
        end
    end
    config.wsl_domains = wsl_domains
end

-- Look
config.font = wezterm.font_with_fallback({ 'JetBrains Mono', 'JetBrainsMono Nerd Font Mono' })
-- config.font = wezterm.font('JetBrains Mono')
config.font_size = 11
-- Silence the "no fonts contain glyphs" toast (newer devicons outrun the installed Nerd Font)
config.warn_about_missing_glyphs = false
-- Theme is picked in ../lua/themes.lua (shared with nvim)
-- On Windows, reach into WSL via its UNC share (config_dir may be a Windows path)
local themes_path = is_windows
    and [[\\wsl$\Ubuntu\home\jamie\.config\nvim\lua\themes.lua]]
    or wezterm.home_dir .. '/.config/nvim/lua/themes.lua'
wezterm.add_to_config_reload_watch_list(themes_path)
config.color_scheme = dofile(themes_path).current.wezterm

config.window_decorations = 'RESIZE'
config.window_padding = { left = 2, right = 2, top = 0, bottom = 0 }
-- config.window_background_gradient = {
--     orientation = 'Vertical',
--     colors = { '#0f0c29', '#302b63', '#24243e' },
--     interpolation = 'Linear',
--     blend = 'Rgb',
-- }

-- No tabs: each shell is its own window, switched with Alt+Tab
config.enable_tab_bar = false

config.scrollback_lines = 10000

-- Free up keys for nvim
config.keys = {
    { key = 'Enter', mods = 'ALT',        action = act.DisableDefaultAssignment }, -- fullscreen
    { key = 't',     mods = 'CTRL|SHIFT', action = act.DisableDefaultAssignment }, -- new tab
    { key = 'Tab',   mods = 'CTRL',       action = act.DisableDefaultAssignment }, -- next tab
    { key = 'Tab',   mods = 'CTRL|SHIFT', action = act.DisableDefaultAssignment }, -- prev tab

    {
        key = 't',
        mods = 'CTRL|ALT',
        action = is_windows
            and act.SpawnCommandInNewWindow {
                domain = { DomainName = 'local' },
                args = { 'wsl.exe', '--distribution', 'Ubuntu', '--cd', '~' },
            }
            or act.SpawnCommandInNewWindow { cwd = wezterm.home_dir }
    },
}

return config
