local settings = require("settings")

if settings.wm == "yabai" then
    require("items.spaces_yabai")
else
    require("items.spaces_rift")
end

-- Right-aligned items are added from the right edge inwards.
require("items.calendar")
require("items.battery")
require("items.wifi")
require("items.keyboard")
require("items.volume")
require("items.codex")
require("items.media")
