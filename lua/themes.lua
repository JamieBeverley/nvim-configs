-- Paired nvim/wezterm themes, shared by both configs.
-- - Plain Lua table: no `vim` or `wezterm` globals, so either tool can load it.
-- - nvim: require("themes"); wezterm: dofile() via ../wezterm/.wezterm.lua
-- - nvim values are `:colorscheme` names; wezterm values are `config.color_scheme` names.
local M = {}

M.pairs = {
    kanagawa         = { nvim = "kanagawa-wave", wezterm = "Kanagawa (Gogh)" },
    kanagawa_dragon  = { nvim = "kanagawa-dragon", wezterm = "Kanagawa Dragon (Gogh)" },
    gruvbox          = { nvim = "retrobox", wezterm = "GruvboxDarkHard" },
    tokyonight       = { nvim = "tokyonight-night", wezterm = "Tokyo Night" },
    tokyonight_storm = { nvim = "tokyonight-storm", wezterm = "Tokyo Night Storm" },
    catppuccin       = { nvim = "catppuccin-mocha", wezterm = "Catppuccin Mocha" },
    rose_pine_moon   = { nvim = "rose-pine-moon", wezterm = "rose-pine-moon" },
    everforest       = { nvim = "everforest", wezterm = "Everforest Dark (Gogh)" },
    nordfox          = { nvim = "nordfox", wezterm = "nordfox" },
    carbonfox        = { nvim = "carbonfox", wezterm = "carbonfox" },
    -- light
    catppuccin_latte = { nvim = "catppuccin-latte", wezterm = "Catppuccin Latte" },
    rose_pine_dawn   = { nvim = "rose-pine-dawn", wezterm = "rose-pine-dawn" },
}

M.active = "kanagawa"

M.current = M.pairs[M.active]

return M
