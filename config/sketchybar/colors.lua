local themes = require("palette")
local palette = { transparent = 0x00000000 }

function palette.apply(name)
  local theme = themes[name] or themes.light
  for key, value in pairs(theme) do palette[key] = value end
  palette.bar = { bg = palette.background, border = palette.border }
  palette.popup = { bg = palette.surface, border = palette.border }
  -- Compatibility names used by existing widgets.
  palette.black, palette.white = palette.foreground, palette.foreground
  palette.red, palette.green, palette.blue = palette.critical, palette.accent, palette.clock
  palette.yellow, palette.orange, palette.magenta, palette.grey = palette.warning, palette.warning, palette.critical, palette.muted
  palette.bg_solid, palette.bg0, palette.bg05 = palette.surface, palette.surface, palette.surface
  palette.bg1, palette.bg2 = palette.border, palette.border
end

function palette.with_alpha(color, alpha)
  if alpha < 0 or alpha > 1 then return color end
  return (color & 0x00ffffff) | (math.floor(alpha * 255) << 24)
end

palette.apply("light")
return palette
