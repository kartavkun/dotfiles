local colors = require("colors")

Sbar.add("event", "theme_changed")
Sbar.add("event", "appearance_changed", "AppleInterfaceThemeChangedNotification")

local active_theme = "light"
colors.theme = active_theme
local function apply_theme(name)
  if name == active_theme then return end
  active_theme = name
  colors.theme = name
  colors.apply(name)

  Sbar.bar({ color = colors.bar.bg, border_color = colors.bar.border })
  Sbar.set("/.*/", {
    icon = { color = colors.foreground },
    label = { color = colors.foreground },
    popup = { background = { color = colors.popup.bg, border_color = colors.popup.border } },
  })
  Sbar.set("/\\.ws\\..*\\.bracket$/", { background = { color = colors.accent } })
  Sbar.trigger("theme_changed")
end

local watcher = Sbar.add("item", "theme.watcher", { drawing = false, updates = true })
watcher:subscribe({ "appearance_changed", "forced", "system_woke" }, function()
  Sbar.exec("defaults read -g AppleInterfaceStyle 2>/dev/null", function(result)
    apply_theme(result and result:match("^Dark") and "dark" or "light")
  end)
end)
