-- Monokai Light Sun palette shared with quickshell/.config/quickshell/Appearance.qml.
local palette = {
  background = 0xfff8efe7,
  surface = 0xffede3da,
  foreground = 0xff2c232e,
  muted = 0xff6d6467,
  border = 0xffd9cbc3,
  accent = 0xff176e5b,
  clock = 0xff205f9b,
  warning = 0xff925400,
  critical = 0xffb2365c,
  transparent = 0x00000000,
}

local themes = {
  light = {
    background = 0xfff8efe7, surface = 0xffede3da, foreground = 0xff2c232e,
    muted = 0xff6d6467, border = 0xffd9cbc3, accent = 0xff176e5b,
    clock = 0xff205f9b, warning = 0xff925400, critical = 0xffb2365c,
  },
  dark = {
    background = 0xff272822, surface = 0xff3e3d32, foreground = 0xfff8f8f2,
    muted = 0xffa6a18b, border = 0xff49483e, accent = 0xffa6e22e,
    clock = 0xff66d9ef, warning = 0xffe6db74, critical = 0xffff6188,
  },
}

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
