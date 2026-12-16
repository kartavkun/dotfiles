local colors = require("colors")
local settings = require("settings")
local config_dir = os.getenv("CONFIG_DIR") or (os.getenv("HOME") .. "/.config/sketchybar")
local logo_path = config_dir .. "/codex-light.png"

local codex = Sbar.add("item", "codex.usage", {
  position = "right",
  icon = {
    string = "󱚣",
    font = { family = "Maple Mono NF", size = 16 },
    color = colors.accent,
    padding_left = 7,
    padding_right = 3,
  },
  label = {
    string = "…",
    font = { family = settings.font.numbers, size = 12 },
    color = colors.muted,
    padding_right = 8,
  },
  popup = {
    align = "right",
    blur_radius = 24,
    background = {
      color = colors.background,
      border_color = colors.border,
      border_width = 1,
      corner_radius = 10,
    },
  },
  background = {
    color = colors.surface,
    border_color = colors.border,
    border_width = 1,
    height = 28,
    corner_radius = 6,
  },
})

local header = Sbar.add("item", "codex.header", {
  position = "popup." .. codex.name,
  width = 300,
  icon = { drawing = false },
  label = {
    string = "Codex",
    font = { family = settings.font.text, style = "Bold", size = 19 },
    color = colors.foreground,
    width = 300,
    align = "left",
    padding_left = 48,
  },
  background = {
    color = colors.transparent,
    image = { string = logo_path, scale = 0.28 },
    x_offset = -112,
    height = 48,
  },
})

local subtitle = Sbar.add("item", "codex.subtitle", {
  position = "popup." .. codex.name,
  icon = { drawing = false },
  label = {
    string = "Subscription limits",
    font = { family = settings.font.text, size = 11 },
    color = colors.muted,
    padding_left = 16,
    padding_right = 16,
    width = 300,
  },
  background = { height = 22 },
})

local refresh_button = Sbar.add("item", "codex.refresh", {
  position = "popup." .. codex.name,
  icon = { drawing = false },
  label = {
    string = "↻  Refresh limits",
    font = { family = settings.font.text, size = 11 },
    color = colors.accent,
    padding_left = 16,
    padding_right = 16,
    width = 300,
  },
  background = { color = colors.surface, height = 28, corner_radius = 6 },
})

local groups = {}
for i = 1, 12 do
  groups[i] = {
    title = Sbar.add("item", "codex.group." .. i, {
      position = "popup." .. codex.name,
      drawing = false,
      icon = {
        string = "",
        width = 190,
        font = { family = settings.font.text, style = "Semibold", size = 12 },
        color = colors.foreground,
        padding_left = 10,
      },
      label = {
        string = "",
        width = 94,
        align = "right",
        font = { family = settings.font.numbers, size = 11 },
        color = colors.foreground,
        padding_right = 10,
      },
      background = { color = colors.surface, height = 28, corner_radius = 6 },
    }),
    meter = Sbar.add("slider", "codex.meter." .. i, 100, {
      position = "popup." .. codex.name,
      drawing = false,
      updates = false,
      slider = {
        width = 270,
        percentage = 0,
        highlight_color = colors.accent,
        knob = { drawing = false },
        background = { height = 7, corner_radius = 4, color = colors.border },
      },
      background = { height = 12 },
    }),
    detail = Sbar.add("item", "codex.detail." .. i, {
      position = "popup." .. codex.name,
      drawing = false,
      icon = { drawing = false },
      label = {
        string = "",
        font = { family = settings.font.text, size = 10 },
        color = colors.muted,
        padding_left = 10,
        padding_right = 10,
        width = 270,
      },
      background = { height = 22 },
    }),
  }
end

local remaining
local stale = true
local function paint()
  local text_color = stale and colors.muted
    or remaining <= 10 and colors.critical
    or remaining <= 25 and colors.warning
    or colors.foreground
  codex:set({
    icon = { color = stale and colors.muted or colors.accent },
    label = { string = remaining and (remaining .. "%") or "—", color = text_color },
  })
  Sbar.set("codex.usage", {
    popup = { background = { color = colors.background, border_color = colors.border } },
  })
  Sbar.set("/codex\\.group\\..*/", { background = { color = colors.surface } })
  Sbar.set("/codex\\.detail\\..*/", { label = { color = colors.muted } })
  for _, group in ipairs(groups) do
    if group.left ~= nil then
      local urgency = group.left <= 10 and colors.critical
        or group.left <= 25 and colors.warning
        or colors.accent
      group.meter:set({ slider = { highlight_color = urgency } })
    else
      group.meter:set({ slider = { highlight_color = colors.accent } })
    end
  end
  header:set({ icon = { color = colors.accent }, label = { color = colors.foreground } })
  subtitle:set({ label = { color = colors.muted } })
  refresh_button:set({ label = { color = colors.accent }, background = { color = colors.surface } })
end

local refreshing = false
local function refresh()
  if refreshing then return end
  refreshing = true
  refresh_button:set({ label = { string = "◌  Updating limits…", color = colors.muted } })
  Sbar.exec("python3 \"$CONFIG_DIR/helpers/codex_usage.py\"", function(result)
    refreshing = false
    result = (result or ""):gsub("\r", ""):gsub("%s+$", "")
    local first, rest = result:match("^([^\n]*)\n?(.*)$")
    local value = first and first:match("^OK\t(%d+)$")
    if not value then
      stale = true
      remaining = nil
      subtitle:set({ label = { string = first and first:gsub("^ERR\t", "") or "Codex limits unavailable" } })
      for i = 1, #groups do
        groups[i].title:set({ drawing = false })
        groups[i].meter:set({ drawing = false })
        groups[i].detail:set({ drawing = false })
        groups[i].left = nil
      end
      refresh_button:set({ label = { string = "↻  Retry" } })
      paint()
      return
    end

    stale = false
    remaining = tonumber(value)
    subtitle:set({ label = { string = "Subscription limits · updated just now" } })
    local index = 1
    for line in (rest .. "\n"):gmatch("([^\n]*)\n") do
      local name, window, left, reset = line:match("^([^\t]*)\t([^\t]*)\t(%d+)\t(.*)$")
      if name and index <= #groups then
        local used = 100 - tonumber(left)
        local urgency = tonumber(left) <= 10 and colors.critical
          or tonumber(left) <= 25 and colors.warning
          or colors.accent
        groups[index].left = tonumber(left)
        groups[index].title:set({
          drawing = true,
          icon = { string = name .. " · " .. window },
          label = { string = used .. "% used", color = colors.foreground },
        })
        groups[index].meter:set({
          drawing = true,
          slider = { percentage = used, highlight_color = urgency },
        })
        groups[index].detail:set({
          drawing = reset ~= "",
          label = { string = left .. "% left" .. (reset ~= "" and "  ·  " .. reset or "") },
        })
        index = index + 1
      end
    end
    for i = index, #groups do
      groups[i].title:set({ drawing = false })
      groups[i].meter:set({ drawing = false })
      groups[i].detail:set({ drawing = false })
      groups[i].left = nil
    end
    refresh_button:set({ label = { string = "↻  Refresh limits" } })
    paint()
  end)
end

Sbar.add("event", "codex_refresh")
local watcher = Sbar.add("item", "codex.watcher", {
  drawing = false,
  updates = true,
  update_freq = 300,
})
watcher:subscribe({ "routine", "forced", "system_woke", "codex_refresh" }, refresh)
watcher:subscribe("theme_changed", paint)
refresh_button:subscribe("mouse.clicked", function() Sbar.trigger("codex_refresh") end)

codex:subscribe("mouse.clicked", function(env)
  if env.BUTTON == "middle" then
    Sbar.trigger("codex_refresh")
    return
  end
  local open = codex:query().popup.drawing ~= "on"
  codex:set({ popup = { drawing = open } })
  if open and (stale or remaining == nil) then Sbar.trigger("codex_refresh") end
end)

Sbar.add("item", { position = "right", width = settings.group_paddings })
paint()
