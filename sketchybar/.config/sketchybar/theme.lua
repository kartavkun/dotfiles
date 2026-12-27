local colors = require("colors")
local config_dir = os.getenv("CONFIG_DIR") or (os.getenv("HOME") .. "/.config/sketchybar")

Sbar.add("event", "theme_changed")
Sbar.add("event", "appearance_changed", "AppleInterfaceThemeChangedNotification")

local active_theme = "light"
local function apply_theme(name)
  if name == active_theme then return end
  active_theme = name
  colors.apply(name)

  Sbar.bar({ color = colors.bar.bg, border_color = colors.bar.border })
  Sbar.set("/.*/", {
    icon = { color = colors.foreground },
    label = { color = colors.foreground },
    popup = { background = { color = colors.popup.bg, border_color = colors.popup.border } },
  })
  Sbar.set("/\\.ws\\..*\\.bracket$/", { background = { color = colors.accent } })
  Sbar.set("codex.header", {
    background = {
      image = { string = config_dir .. "/codex-" .. name .. ".png", scale = 0.28 },
    },
  })
  Sbar.trigger("theme_changed")
end

local watcher = Sbar.add("item", "theme.watcher", { drawing = false, updates = true })
watcher:subscribe({ "appearance_changed", "forced", "system_woke" }, function()
  Sbar.exec("defaults read -g AppleInterfaceStyle 2>/dev/null", function(result)
    apply_theme(result and result:match("^Dark") and "dark" or "light")
  end)
end)
