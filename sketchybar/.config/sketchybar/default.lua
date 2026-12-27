local settings = require("settings")
local colors = require("colors")

-- Equivalent to the --default domain
Sbar.default({
    updates = "when_shown",
    icon = {
        font = {
            family = "JetBrainsMono Nerd Font",
            style = settings.font.style_map["Bold"],
            size = 16.0
        },
        color = colors.foreground,
        padding_left = 0,
        padding_right = 4,
        background = { image = { corner_radius = 9 } },
    },
    label = {
        font = {
            family = "JetBrainsMono Nerd Font",
            style = settings.font.style_map.Regular,
            size = 13.0
        },
        color = colors.foreground,
        padding_left = 0,
        padding_right = 0,
    },
    background = {
        height = 28,
        corner_radius = 6,
        image = { corner_radius = 6 },
    },
    popup = {
        background = {
            color = colors.popup.bg,
            border_color = colors.popup.border,
            border_width = 1,
            corner_radius = 8,
        },
    },
    padding_left = 8,
    padding_right = 8,
})
