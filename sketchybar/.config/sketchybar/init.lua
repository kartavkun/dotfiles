local HOME = os.getenv("HOME")
local settings = require("settings")

package.cpath = package.cpath .. ";" .. HOME .. "/.local/share/sketchybar_lua/?.so"

if not package.searchpath("sketchybar", package.cpath) then
    os.execute("[ -d /tmp/SbarLua ] || git clone --depth 1 https://github.com/FelixKratz/SbarLua.git /tmp/SbarLua; cd /tmp/SbarLua && make install")
end

if settings.wm == "rift" and os.execute("test -d " .. HOME .. "/.local/share/rift.lua") ~= true then
    os.execute("[ -d /tmp/rift.lua ] || git clone --depth 1 https://github.com/acsandmann/rift.lua.git /tmp/rift.lua; cd /tmp/rift.lua && make install")
end

package.cpath = package.cpath .. ";" .. HOME .. "/.local/share/rift.lua/?.so"

---@type SbarModule
Sbar = require("sketchybar")

Sbar.begin_config()
Sbar.hotload(true)
require("helpers.utils")
require("bar")
require("default")
require("items")
require("theme")
Sbar.end_config()
Sbar.event_loop()
