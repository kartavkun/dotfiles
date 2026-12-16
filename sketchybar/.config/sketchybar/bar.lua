local colors = require("colors")

-- Equivalent to the --bar domain
Sbar.bar({
  height = 40,
  color = colors.bar.bg,
  border_color = colors.bar.border,
  border_width = 1,
  padding_right = 12,
  padding_left = 12,
  font_smoothing = true,
  y_offset = 0,
  corner_radius = 0,
  margin = 0,
})
