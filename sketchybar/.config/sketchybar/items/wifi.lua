local colors = require("colors")

local wifi = Sbar.add("item", "widgets.wifi", {
  position = "right",
  icon = { string = "󰖪", color = colors.muted },
  label = { drawing = false },
  update_freq = 30,
  click_script = [[
/usr/bin/osascript <<'APPLESCRIPT'
with timeout of 4 seconds
  tell application "System Events"
    if exists process "MenuBarAgent" then
      set containers to groups of menu bar 1 of process "MenuBarAgent"
    else
      set containers to {menu bar 1 of process "ControlCenter"}
    end if
    repeat with parentItem in containers
      repeat with menuItem in menu bar items of parentItem
        try
          if value of attribute "AXIdentifier" of menuItem is "com.apple.menuextra.wifi" then
            perform action "AXPress" of menuItem
            return "opened"
          end if
        end try
      end repeat
    end repeat
  end tell
end timeout
display notification "Добавьте Wi-Fi в строку меню macOS." with title "SketchyBar"
APPLESCRIPT
]],
})

local device, connected
local refreshing = false
local function paint()
  wifi:set({ icon = { string = connected and "󰖩" or "󰖪", color = connected and colors.foreground or colors.muted } })
end

local function refresh()
  if refreshing then return end
  refreshing = true

  local function read_summary()
    if not device then
      refreshing = false
      return
    end
    Sbar.exec("/usr/sbin/ipconfig getsummary " .. device .. " 2>/dev/null", function(result)
      refreshing = false
      local summary = result or ""
      local link = (summary:match("\n%s*LinkStatusActive%s*:%s*(%w+)") or ""):lower()
      connected = link == "true" or link == "1" or summary:match("\n%s*SSID%s*:[ \t]*[^\r\n]+") ~= nil
      paint()
    end)
  end

  if device then
    read_summary()
  else
    Sbar.exec("/usr/sbin/networksetup -listallhardwareports 2>/dev/null", function(result)
      local ports = result or ""
      device = ports:match("Hardware Port: Wi%-Fi\nDevice: (en%d+)") or ports:match("Hardware Port: AirPort\nDevice: (en%d+)")
      read_summary()
    end)
  end
end

-- shortcut: the native Wi-Fi event can be silent on recent macOS, so check every 30 seconds.
wifi:subscribe({ "forced", "routine", "wifi_change", "system_woke" }, refresh)
wifi:subscribe("theme_changed", paint)
