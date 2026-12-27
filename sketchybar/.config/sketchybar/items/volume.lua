local colors = require("colors")

local volume = Sbar.add("item", "volume.icon", {
  position = "right",
  icon = { string = "󰝟" },
  label = { string = "—" },
  popup = { align = "center" },
})

local slider = Sbar.add("slider", "volume.slider", 140, {
  position = "popup." .. volume.name,
  icon = { drawing = false },
  label = { drawing = false },
  slider = {
    highlight_color = colors.accent,
    background = { color = colors.border, height = 6, corner_radius = 3 },
    knob = { string = "●", color = colors.foreground },
  },
})

local level
local function set_volume(value)
  if not value or value ~= value then return end
  value = math.floor(math.max(0, math.min(100, value)) + 0.5)
  Sbar.exec("osascript -e 'set volume output volume " .. value .. "'")
end

slider:subscribe("mouse.clicked", function(env)
  set_volume(tonumber(env.PERCENTAGE))
end)

volume:subscribe("volume_change", function(env)
  level = tonumber(env.INFO)
  if not level then return end
  volume:set({
    icon = { string = level == 0 and "󰝟" or "󰕾" },
    label = { string = math.floor(level + 0.5) .. "%" },
  })
  slider:set({ slider = { percentage = level } })
end)

volume:subscribe("mouse.clicked", function(env)
  if env.BUTTON == "other" then
    Sbar.exec("osascript -e 'set volume output muted not (output muted of (get volume settings))'")
  elseif env.BUTTON == "left" then
    volume:set({ popup = { drawing = "toggle" } })
  end
end)

volume:subscribe("mouse.scrolled", function(env)
  local delta = tonumber(env.SCROLL_DELTA)
  if level and delta and delta ~= 0 then
    set_volume(level + (delta > 0 and 5 or -5))
  end
end)

volume:subscribe("theme_changed", function()
  slider:set({ slider = {
    highlight_color = colors.accent,
    background = { color = colors.border },
    knob = { color = colors.foreground },
  } })
end)
