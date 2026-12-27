local colors = require("colors")

local clock = Sbar.add("item", "widgets.clock", {
  position = "right",
  update_freq = 30,
  icon = { drawing = false },
  label = {
    string = "",
    color = colors.clock,
    font = { style = "Bold" },
    width = "dynamic",
  },
  padding_right = 0,
  click_script = "open -a 'Calendar'",
})

clock:subscribe({ "forced", "routine", "system_woke" }, function()
  clock:set({ label = { string = os.date("%H:%M  %d/%m") } })
end)

clock:subscribe("theme_changed", function()
  clock:set({ label = { color = colors.clock } })
end)
