local colors = require("colors")

local keyboard = Sbar.add("item", "widgets.keyboard", {
  position = "right",
  icon = { drawing = false },
  label = { color = colors.muted },
  drawing = false,
  updates = true,
})

Sbar.add("event", "keyboard_changed", "AppleSelectedInputSourcesChangedNotification")

keyboard:subscribe({ "forced", "keyboard_changed", "system_woke" }, function()
  Sbar.exec("defaults read com.apple.HIToolbox AppleCurrentKeyboardLayoutInputSourceID 2>/dev/null", function(result)
    local name = (result or ""):match("^com%.apple%.keylayout%.([^\r\n]+)")
    local label = name and (name:match("^Russian") and "RU"
      or ((name == "ABC" or name:match("^US") or name == "British") and "EN" or name))
    keyboard:set({ drawing = label ~= nil, label = { string = label or "" } })
  end)
end)

keyboard:subscribe("theme_changed", function()
  keyboard:set({ label = { color = colors.muted } })
end)
