local colors = require("colors")

local media = Sbar.add("item", "media.now_playing", {
  position = "right",
  icon = { string = "󰝚", color = colors.muted },
  label = { drawing = false, max_chars = 20 },
  popup = { align = "right" },
  update_freq = 15,
})

local track = Sbar.add("item", "media.track", {
  position = "popup." .. media.name,
  icon = { drawing = false },
  label = { string = "No media", max_chars = 36 },
})

local artist = Sbar.add("item", "media.artist", {
  position = "popup." .. media.name,
  drawing = false,
  icon = { drawing = false },
  label = { max_chars = 36 },
})

local playing = false
local function paint()
  media:set({ icon = { color = playing and colors.accent or colors.muted } })
end

local available, refreshing = false, false
local controls = {}
local function refresh()
  if not available or refreshing then return end
  refreshing = true
  Sbar.exec("media-control get --no-artwork 2>/dev/null", function(info, code)
    refreshing = false
    local data = type(info) == "table" and info or {}
    local title = type(data.title) == "string" and data.title ~= "" and data.title or nil
    local name = type(data.artist) == "string" and data.artist ~= "" and data.artist or nil
    playing = title ~= nil and data.playing == true
    local status = code == 0 and "No media" or "Media unavailable"

    media:set({ label = { drawing = playing, string = title or "" } })
    track:set({ label = { string = title or status } })
    artist:set({ drawing = name ~= nil, label = { string = name or "" } })
    for _, button in ipairs(controls) do button:set({ drawing = title ~= nil }) end
    paint()
  end)
end

for _, control in ipairs({
  { command = "previous-track", icon = "󰒮", label = "Previous" },
  { command = "toggle-play-pause", icon = "󰐎", label = "Play / Pause" },
  { command = "next-track", icon = "󰒭", label = "Next" },
}) do
  local button = Sbar.add("item", "media." .. control.command, {
    position = "popup." .. media.name,
    drawing = false,
    icon = { string = control.icon },
    label = { string = control.label },
  })
  controls[#controls + 1] = button
  button:subscribe("mouse.clicked", function()
    Sbar.exec("media-control " .. control.command, function() Sbar.delay(0.2, refresh) end)
  end)
end

Sbar.add("event", "spotify_playback_changed", "com.spotify.client.PlaybackStateChanged")
Sbar.add("event", "music_playback_changed", "com.apple.Music.playerInfo")
-- shortcut: other players without a playback notification are checked every 15 seconds.
media:subscribe({ "routine", "media_change", "spotify_playback_changed", "music_playback_changed", "system_woke" }, refresh)
media:subscribe("theme_changed", paint)
media:subscribe("mouse.clicked", function()
  media:set({ popup = { drawing = "toggle" } })
  refresh()
end)

Sbar.exec("command -v media-control", function(path)
  available = type(path) == "string" and path:match("%S") ~= nil
  if available then
    refresh()
  else
    track:set({ label = { string = "Media unavailable" } })
  end
end)
