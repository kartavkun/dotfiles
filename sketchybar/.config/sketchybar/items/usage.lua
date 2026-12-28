local colors = require("colors")
local settings = require("settings")
local config_dir = os.getenv("CONFIG_DIR") or (os.getenv("HOME") .. "/.config/sketchybar")

local providers = {
  codex = {
    name = "Codex", helper = "codex_usage.py", stale = true, remaining = nil,
    rows = {}, status = "Subscription limits", refreshing = false,
  },
  claude = {
    name = "Claude", helper = "claude_usage.py", stale = true, remaining = nil,
    rows = {}, status = "Subscription limits", refreshing = false,
  },
}
local current = "codex"

local usage = Sbar.add("item", "usage.meter", {
  position = "right",
  icon = {
    string = "󱚣",
    font = { size = 17 },
    color = colors.muted,
    width = 22,
    align = "center",
    padding_right = 0,
  },
  label = { drawing = false },
  popup = {
    align = "right",
    background = {
      color = colors.background,
      border_color = colors.border,
      border_width = 1,
      corner_radius = 10,
    },
  },
})

local header = Sbar.add("item", "usage.header", {
  position = "popup." .. usage.name,
  width = 300,
  icon = { drawing = false },
  label = {
    string = providers[current].name,
    font = { family = settings.font.text, style = "Bold", size = 19 },
    color = colors.foreground,
    width = 300,
    align = "left",
    padding_left = 48,
  },
  background = {
    color = colors.transparent,
    image = { string = config_dir .. "/" .. current .. "-light.png", scale = 0.28 },
    x_offset = -112,
    height = 48,
  },
})

local subtitle = Sbar.add("item", "usage.subtitle", {
  position = "popup." .. usage.name,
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

local switch_button = Sbar.add("item", "usage.switch", {
  position = "popup." .. usage.name,
  icon = { drawing = false },
  label = {
    string = "⇄  Switch to Claude",
    font = { family = settings.font.text, size = 11 },
    color = colors.foreground,
    padding_left = 16,
    padding_right = 16,
    width = 300,
  },
  background = { color = colors.surface, height = 28, corner_radius = 6 },
})

local refresh_button = Sbar.add("item", "usage.refresh", {
  position = "popup." .. usage.name,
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
    title = Sbar.add("item", "usage.group." .. i, {
      position = "popup." .. usage.name,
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
    meter = Sbar.add("slider", "usage.meter." .. i, 100, {
      position = "popup." .. usage.name,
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
    detail = Sbar.add("item", "usage.detail." .. i, {
      position = "popup." .. usage.name,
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

local open = false
local function paint()
  local provider = providers[current]
  usage:set({
    icon = { color = open and colors.accent
      or provider.stale and colors.muted
      or provider.remaining <= 10 and colors.critical
      or colors.foreground },
    popup = { background = { color = colors.background, border_color = colors.border } },
  })
  header:set({
    label = { string = provider.name, color = colors.foreground },
    background = { image = {
      string = config_dir .. "/" .. current .. "-" .. (colors.theme or "light") .. ".png",
      scale = 0.28,
    } },
  })
  subtitle:set({ label = { string = provider.status, color = colors.muted } })
  switch_button:set({
    label = {
      string = "⇄  Switch to " .. (current == "codex" and "Claude" or "Codex"),
      color = colors.foreground,
    },
    background = { color = colors.surface },
  })
  refresh_button:set({
    label = {
      string = provider.refreshing and "◌  Updating limits…"
        or provider.stale and "↻  Retry"
        or "↻  Refresh limits",
      color = provider.refreshing and colors.muted or colors.accent,
    },
    background = { color = colors.surface },
  })
  Sbar.set("/usage\\.group\\..*/", { background = { color = colors.surface } })
  Sbar.set("/usage\\.detail\\..*/", { label = { color = colors.muted } })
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
end

local function apply_rows(provider)
  for i = 1, #groups do
    local group = groups[i]
    local row = provider.rows[i]
    if row then
      local used = 100 - row.left
      local urgency = row.left <= 10 and colors.critical
        or row.left <= 25 and colors.warning
        or colors.accent
      group.left = row.left
      group.title:set({
        drawing = true,
        icon = { string = row.name .. " · " .. row.window },
        label = { string = used .. "% used", color = colors.foreground },
      })
      group.meter:set({
        drawing = true,
        slider = { percentage = used, highlight_color = urgency },
      })
      group.detail:set({
        drawing = row.reset ~= "",
        label = { string = row.left .. "% left" .. (row.reset ~= "" and "  ·  " .. row.reset or "") },
      })
    else
      group.left = nil
      group.title:set({ drawing = false })
      group.meter:set({ drawing = false })
      group.detail:set({ drawing = false })
    end
  end
end

local function refresh(key)
  local provider = providers[key]
  if not provider or provider.refreshing then return end
  provider.refreshing = true
  if current == key then paint() end
  Sbar.exec("python3 \"$CONFIG_DIR/helpers/" .. provider.helper .. "\"", function(result)
    provider.refreshing = false
    result = (result or ""):gsub("\r", ""):gsub("%s+$", "")
    local first, rest = result:match("^([^\n]*)\n?(.*)$")
    local value = first and first:match("^OK\t(%d+)$")
    if not value then
      provider.stale = true
      provider.remaining = nil
      provider.rows = {}
      provider.status = (first and first:gsub("^ERR\t", "")) or (provider.name .. " limits unavailable")
    else
      provider.stale = false
      provider.remaining = tonumber(value)
      provider.status = "Subscription limits · updated just now"
      local rows = {}
      for line in (rest .. "\n"):gmatch("([^\n]*)\n") do
        local name, window, left, reset = line:match("^([^\t]*)\t([^\t]*)\t(%d+)\t(.*)$")
        if name and #rows < #groups then
          rows[#rows + 1] = { name = name, window = window, left = tonumber(left), reset = reset }
        end
      end
      provider.rows = rows
    end
    if current == key then
      apply_rows(provider)
      paint()
    end
  end)
end

local function select(key)
  if current == key then return end
  current = key
  local provider = providers[key]
  apply_rows(provider)
  paint()
  if provider.stale or provider.remaining == nil then refresh(key) end
end

local watcher = Sbar.add("item", "usage.watcher", {
  drawing = false,
  updates = true,
  update_freq = 300,
})
watcher:subscribe({ "routine", "forced", "system_woke" }, function()
  refresh("codex")
  refresh("claude")
end)
watcher:subscribe("theme_changed", paint)

switch_button:subscribe("mouse.clicked", function()
  select(current == "codex" and "claude" or "codex")
end)
refresh_button:subscribe("mouse.clicked", function() refresh(current) end)

usage:subscribe("mouse.clicked", function(env)
  if env.BUTTON == "other" then
    refresh("codex")
    refresh("claude")
    return
  end
  open = usage:query().popup.drawing ~= "on"
  usage:set({ popup = { drawing = open } })
  paint()
  local provider = providers[current]
  if open and (provider.stale or provider.remaining == nil) then refresh(current) end
end)

paint()
refresh("codex")
refresh("claude")
