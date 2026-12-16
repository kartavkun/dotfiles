local settings = require("settings")
local colors = require("colors")

local clock = Sbar.add("item", "widgets.clock", {
  position = "right",
  update_freq = 30,
  icon = { drawing = false },
  label = {
    string = "",
    color = colors.clock,
    font = { family = settings.font.text, style = settings.font.style_map.Bold, size = 13 },
    padding_left = 5,
    padding_right = 8,
    width = "dynamic",
  },
  background = {
    color = colors.surface,
    border_color = colors.border,
    border_width = 1,
    height = 28,
    corner_radius = 6,
  },
  click_script = "open -a 'Calendar'",
})

clock:subscribe({ "forced", "routine", "system_woke" }, function()
  clock:set({ label = { string = os.date("%H:%M  %d/%m") } })
end)
