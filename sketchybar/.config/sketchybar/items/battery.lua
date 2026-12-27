local colors = require("colors")

local battery = Sbar.add("item", "widgets.battery", {
  position = "right",
  drawing = false,
  updates = true,
  update_freq = 180,
  popup = { align = "center" },
})

local remaining_time = Sbar.add("item", {
  position = "popup." .. battery.name,
  icon = { drawing = false },
  label = { padding_left = 10, padding_right = 10 },
})

local charge, charging
local function paint()
  if not charge then return end
  local color = charging and colors.accent
    or charge <= 20 and colors.critical
    or charge <= 30 and colors.warning
    or colors.foreground
  battery:set({
    icon = { string = charging and "󰂄" or "󰁹", color = color },
    label = { string = charge .. "%", color = color },
  })
end

local function refresh()
  Sbar.exec("pmset -g batt", function(info)
    info = info or ""
    charge = tonumber(info:match("(%d+)%%"))
    charging = info:match(";%s*charging;") ~= nil
    battery:set({ drawing = charge ~= nil })
    local remaining = info:match(" (%d+:%d+) remaining")
    remaining_time:set({ label = { string = remaining and (remaining .. " remaining") or "No estimate" } })
    paint()
  end)
end

battery:subscribe({ "routine", "forced", "power_source_change", "system_woke" }, refresh)
battery:subscribe("theme_changed", paint)
battery:subscribe("mouse.clicked", function()
  battery:set({ popup = { drawing = "toggle" } })
  refresh()
end)
