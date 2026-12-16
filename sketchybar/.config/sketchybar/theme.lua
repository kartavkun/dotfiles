local colors = require("colors")
local config_dir = os.getenv("CONFIG_DIR") or (os.getenv("HOME") .. "/.config/sketchybar")

local active_theme
local checking = false

local function apply_theme(name)
  if name == active_theme then return end
  active_theme = name
  colors.apply(name)

  Sbar.bar({ color = colors.bar.bg, border_color = colors.bar.border })
  Sbar.default({
    icon = { color = colors.foreground },
    label = { color = colors.foreground },
    popup = { background = { color = colors.popup.bg, border_color = colors.popup.border } },
  })
  Sbar.set("/.*/", {
    icon = { color = colors.foreground },
    label = { color = colors.foreground },
    popup = { background = { color = colors.popup.bg, border_color = colors.popup.border } },
  })
  Sbar.set("/.*\\.bracket/", {
    background = { color = colors.surface, border_color = colors.border },
  })
  Sbar.set("/yabai\\.ws\\..*\\.bracket/", {
    background = { color = colors.accent, border_color = colors.accent },
  })
  Sbar.set("/rift\\.ws\\..*\\.bracket/", {
    background = { color = colors.accent, border_color = colors.accent },
  })
  Sbar.set("/yabai\\.ws\\..*\\.num/", {
    icon = { color = colors.muted, highlight_color = colors.background },
  })
  Sbar.set("widgets.clock", { icon = { color = colors.clock }, label = { color = colors.clock } })
  Sbar.set("widgets.clock", { background = { color = colors.surface, border_color = colors.border } })
  Sbar.set("volume.icon", { icon = { color = colors.foreground }, label = { color = colors.foreground } })
  Sbar.set("volume.icon", { background = { color = colors.surface, border_color = colors.border } })
  Sbar.set("codex.usage", { background = { color = colors.surface, border_color = colors.border } })
  Sbar.set("codex.header", {
    background = {
      image = { string = config_dir .. (name == "dark" and "/codex-dark.png" or "/codex-light.png"), scale = 0.28 },
    },
  })
  Sbar.set("volume.slider", { slider = { highlight_color = colors.accent } })
  Sbar.trigger("theme_changed", { THEME = name })
end

local watcher = Sbar.add("item", "theme.watcher", {
  drawing = false,
  updates = true,
  update_freq = 30,
})

local function refresh_theme()
  if checking then return end
  checking = true
  Sbar.exec("defaults read -g AppleInterfaceStyle 2>/dev/null", function(result)
    checking = false
    apply_theme(result and result:match("Dark") and "dark" or "light")
  end)
end

watcher:subscribe({ "routine", "forced", "system_woke" }, refresh_theme)
refresh_theme()
