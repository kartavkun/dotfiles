local settings     = require "settings"
local colors       = require("colors")
local icons        = require("icons")

local ARTWORK_PATH = "/tmp/sketchybar_spotify_artwork.jpg"

local SCRIPT       = [[
if ! /usr/bin/pgrep -qx Spotify; then
  echo 'stopped|||'
  exit 0
fi
osascript -e '
if application "Spotify" is running then
  tell application "Spotify"
    try
      set s to player state as string
      set a to artist of current track
      set t to name of current track
      set u to artwork url of current track
      return s & "|" & a & "|" & t & "|" & u
    on error
      return "paused|||"
    end try
  end tell
else
  return "stopped|||"
end if
' 2>/dev/null || echo 'stopped|||'
]]

local media_cover  = Sbar.add("item", "media.cover", {
    position   = "right",
    drawing    = false,
    icon       = { drawing = false },
    label      = { drawing = false },
    padding_right = 8,
    background = {
        image = {
            string = ARTWORK_PATH,
            border_color = colors.bg0,
            border_width = 1,
            corner_radius = 4,
            scale = 0.0375
        },
        x_offset = 1,
        color = colors.transparent,
    },
})

local media_artist = Sbar.add("item", "media.artist", {
    position = "right",
    drawing  = false,
    padding_left  = 8,
    padding_right = 0,
    width    = 0,
    icon     = { drawing = false },
    label    = {
        width     = "dynamic",
        font      = { family = settings.font.text_round, size = 10, style = "Regular" },
        color     = colors.with_alpha(colors.white, 0.88),
        max_chars = 18,
        y_offset  = 6,
    },
})

local media_title  = Sbar.add("item", "media.title", {
    position = "right",
    drawing  = false,
    padding_left  = 8,
    padding_right = 0,
    icon     = { drawing = false },
    label    = {
        font      = { family = settings.font.text_round, style = "Medium", size = 11 },
        width     = "dynamic",
        max_chars = 24,
        y_offset  = -5,
    },
})

local mbracket     = Sbar.add("bracket", "media.bracket", {
    media_artist.name,
    media_title.name,
    media_cover.name,
}, {
    background = {
        color         = colors.bg05,
        border_color  = colors.bg1,
        border_width = 1
    },
    popup = {
        align      = "center",
        horizontal = true,
    }
})


local popup_cover = Sbar.add("item", {
    position   = "popup." .. mbracket.name,
    background = {
        image = {
            string        = ARTWORK_PATH,
            scale         = 0.25,
            corner_radius = 12,
        },
        color = colors.transparent,
    },
    label      = { drawing = false },

})

local bwd = Sbar.add("item", {
    position     = "popup." .. mbracket.name,
    icon         = { string = icons.media.back },
    label        = { drawing = false },
    click_script = "osascript -e 'tell application \"Spotify\" to previous track'",
})
local pp = Sbar.add("item", {
    position     = "popup." .. mbracket.name,
    icon         = { string = icons.media.play_pause },
    label        = { drawing = false },
    click_script = "osascript -e 'tell application \"Spotify\" to playpause'",
})
local fwd = Sbar.add("item", {
    position     = "popup." .. mbracket.name,
    icon         = { string = icons.media.forward },
    label        = { drawing = false },
    click_script = "osascript -e 'tell application \"Spotify\" to next track'",
})



-- ============================================================
-- Mouse events
-- ============================================================
local function hide_popup()
    mbracket:set({ popup = { drawing = false } })
end

local function toggle_popup()
    local should_draw = mbracket:query().popup.drawing == "off"
    mbracket:set({ popup = { drawing = should_draw } })
end

media_cover:subscribe("mouse.clicked", toggle_popup)
media_artist:subscribe("mouse.clicked", toggle_popup)
media_title:subscribe("mouse.clicked", toggle_popup)

media_cover:subscribe("mouse.exited.global", hide_popup)

-- ============================================================
-- Refresh
-- ============================================================
local last_url = nil
local last_status
local refreshing = false

local function set_artwork(url)
    if url == nil or url == "" then return end
    if url == last_url then return end
    last_url = url
    local cmd = string.format(
        "curl -sL %q -o %q && echo ok",
        url, ARTWORK_PATH
    )
    Sbar.exec(cmd, function(out)
        if out and out:match("ok") then
            media_cover:set({
                background = {
                    image = {
                        string = ARTWORK_PATH,
                        border_color = colors.bg0,
                        border_width = 1,
                        corner_radius = 4,
                        scale = 0.0375
                    },
                    x_offset = 1,
                    color = colors.transparent,
                },
            })
            popup_cover:set({ background = { image = { string = ARTWORK_PATH } } })
        end
    end)
end

local function refresh()
    if refreshing then return end
    refreshing = true
    Sbar.exec(SCRIPT, function(raw)
        refreshing = false
        if not raw then return end
        raw = raw:gsub("%s+$", "")
        local state, artist, title, url = raw:match("^(%S+)%|(.-)%|(.-)%|(.*)$")
        if not state then return end

        local playing = state == "playing"
        local status = playing and raw or "stopped|||"
        if status == last_status then return end
        last_status = status

        Sbar.animate("circ", 45, function()
            media_artist:set({ drawing = playing, label = { string = artist } })
            media_title:set({ drawing = playing, label = { string = title, align = "right" }})
            media_cover:set({ drawing = playing })

            if playing then
                set_artwork(url)
            else
                hide_popup()
            end
        end)
    end)
end

local watcher = Sbar.add("item", "media.watcher", {
    drawing     = false,
    position    = "right",
    updates     = true,
    update_freq = 2,
})

watcher:subscribe("routine", refresh)
watcher:subscribe("forced", refresh)
refresh()

Sbar.add("item", "media.padding", {
    position = "right",
    width = settings.group_paddings
})
