local colors = require("colors")
local Yabai = require("yabaiapi")

local MAX_WS = 10
-- shortcut: three app icons per space keep the row compact, revisit if more are needed.
local MAX_APPS = 3

Yabai.attach(Sbar)
Yabai.register_events()

local slots = {}
local function paint_number(slot)
  slot.num:set({ icon = { color = slot.active and colors.background
    or slot.shown[1] and colors.foreground or colors.muted } })
  slot.bracket:set({ background = { drawing = slot.active } })
end

for i = 1, MAX_WS do
  local num = Sbar.add("space", "yabai.ws." .. i .. ".num", {
    associated_space = i,
    padding_left = 2,
    padding_right = 2,
    icon = { string = tostring(i), color = colors.muted, width = 27, align = "center",
      padding_left = 0, padding_right = 0, font = { style = "Bold", size = 13 } },
    label = { drawing = false },
  })
  local apps, members = {}, { num.name }
  local function click(env)
    if env.BUTTON == "right" then
      Yabai.command.create_space()
    else
      Yabai.command.focus_space(i)
    end
  end
  num:subscribe("mouse.clicked", click)

  for j = 1, MAX_APPS do
    local app = Sbar.add("space", "yabai.ws." .. i .. ".app." .. j, {
      associated_space = i,
      drawing = false,
      padding_left = 2,
      padding_right = 2,
      icon = { drawing = false },
      label = { drawing = false },
      background = { drawing = true, image = { scale = 0.70 } },
    })
    app:subscribe("mouse.clicked", click)
    apps[j] = app
    members[#members + 1] = app.name
  end

  local bracket = Sbar.add("bracket", "yabai.ws." .. i .. ".bracket", members, {
    background = { drawing = false, color = colors.accent, height = 25, corner_radius = 5 },
  })
  local slot = { num = num, apps = apps, bracket = bracket, shown = {}, active = false }
  slots[i] = slot

  num:subscribe("space_change", function(env)
    local active = env.SELECTED == "true"
    if slot.active == active then return end
    slot.active = active
    paint_number(slot)
    for j in pairs(slot.shown) do
      apps[j]:set({ background = { image = { scale = active and 0.85 or 0.70 } } })
    end
  end)
end

local refreshing, pending = false, false
local function refresh()
  if refreshing then
    pending = true
    return
  end
  refreshing = true
  Yabai.query.real_windows(function(windows, err)
    refreshing = false
    if pending then
      pending = false
      refresh()
    end
    if not windows then
      print("[yabai] " .. tostring(err))
      return
    end

    local grouped, seen = {}, {}
    for _, win in ipairs(windows) do
      if slots[win.space] and win.app then
        local apps = grouped[win.space] or {}
        local names = seen[win.space] or {}
        if #apps < MAX_APPS and not names[win.app] then
          apps[#apps + 1] = win.app
          names[win.app] = true
        end
        grouped[win.space], seen[win.space] = apps, names
      end
    end

    for i, slot in ipairs(slots) do
      local apps = grouped[i] or {}
      local occupied_changed = (slot.shown[1] == nil) ~= (apps[1] == nil)
      for j, item in ipairs(slot.apps) do
        if slot.shown[j] ~= apps[j] then
          item:set(apps[j] and {
            drawing = true,
            background = { image = { string = "app." .. apps[j], scale = slot.active and 0.85 or 0.70 } },
          } or { drawing = false })
        end
      end
      slot.shown = apps
      if occupied_changed then paint_number(slot) end
    end
  end)
end

local watcher = Sbar.add("item", "yabai.watcher", { drawing = false, updates = true })
local events = { table.unpack(Yabai.events.for_layout_refresh) }
for _, event in ipairs({ "space_windows_change", "space_change", "display_change", "system_woke", "forced" }) do
  events[#events + 1] = event
end

local scheduled = false
watcher:subscribe(events, function()
  if scheduled then return end
  scheduled = true
  Sbar.delay(0.1, function()
    scheduled = false
    refresh()
  end)
end)

watcher:subscribe("theme_changed", function()
  for _, slot in ipairs(slots) do paint_number(slot) end
end)
