local colors   = require("colors")
local settings = require("settings")
local Yabai    = require("yabaiapi")

local MAX_WS   = 10
local MAX_APPS = 12

Yabai.attach(Sbar)
Yabai.register_events()

---@type WsSlot[]
local slots = {}

local function name_num(i) return "yabai.ws." .. i .. ".num" end
local function name_app(i, j) return "yabai.ws." .. i .. ".app." .. j end
local function name_brk(i) return "yabai.ws." .. i .. ".bracket" end

local function set_active(slot, active)
    if slot.active == active then return end
    slot.active = active
    slot.bracket:set({ background = { drawing = active } })
    for j in pairs(slot.shown_apps) do
        slot.apps[j]:set({ background = { image = { scale = active and 1 or 0.80 } } })
    end
end

local function make_num(i)
    local item = Sbar.add("space", name_num(i), {
        associated_space = i,
        icon = {
            string          = tostring(i),
            font            = { family = settings.font.text_round, style = "Bold", size = 12.0 },
            color           = colors.grey,
            highlight_color = colors.background,
            padding_left    = 4,
            padding_right   = 4,
            y_offset        = 1,
        },
        label = { drawing = false },
    })
    item:subscribe("mouse.clicked", function(env)
        if env.BUTTON == "right" then
            Yabai.command.create_space()
        else
            Yabai.command.focus_space(i)
        end
    end)
    item:subscribe("space_change", function(env)
        local active = env.SELECTED == "true"
        Sbar.animate("circ", 30, function()
            item:set({ icon = { highlight = active } })
            local slot = slots[i]
            if slot then
                set_active(slot, active)
            end
        end)
    end)
    return item
end

local function make_app(i, j)
    return Sbar.add("item", name_app(i, j), {
        drawing       = false,
        icon          = { drawing = false },
        label         = { drawing = false },
        padding_left  = 2,
        padding_right = 2,
        background    = {
            drawing = true,
            image   = { scale = 0.80, clip = 0.8 },
            x_offset = -1,
        },
    })
end

local function make_bracket(i, members)
    return Sbar.add("bracket", name_brk(i), members, {
        background  = {
            drawing       = false,
            color         = colors.accent,
            border_color  = colors.accent,
            border_width  = 0,
            height        = 28,
            corner_radius = 6,
        },
    })
end

local function build_pool()
    for i = 1, MAX_WS do
        local num = make_num(i)
        local apps = {}
        local members = { num.name }
        for j = 1, MAX_APPS do
            apps[j] = make_app(i, j)
            members[#members + 1] = apps[j].name
        end
        local bracket = make_bracket(i, members)
        slots[i] = { num = num, apps = apps, bracket = bracket, shown_apps = {}, active = false }
    end
end

local function paint_slot(i, apps, active)
    local slot = slots[i]
    if not slot then return end
    set_active(slot, active)
    for j = 1, MAX_APPS do
        local app = apps and apps[j]
        local item = slot.apps[j]
        if slot.shown_apps[j] ~= app then
            slot.shown_apps[j] = app
            if app then
                item:set({
                    drawing = true,
                    background = { image = { string = "app." .. app, scale = active and 1 or 0.80 } },
                })
            else
                item:set({ drawing = false })
            end
        end
    end
end

local refreshing = false
local refresh_pending = false

local function refresh()
    -- Serialize async queries so an older layout cannot overwrite a newer one.
    if refreshing then
        refresh_pending = true
        return
    end
    refreshing = true
    Yabai.query.layout(function(layout, err)
        refreshing = false
        if refresh_pending then
            refresh_pending = false
            refresh()
        end
        if err then print("[yabai] " .. tostring(err)); return end
        if not layout then return end
        Sbar.animate("circ", 30, function()
            for i = 1, MAX_WS do
                local s = layout[i]
                paint_slot(i, s and s.apps, s and s.has_focus or false)
            end
        end)
    end)
end

local watcher = Sbar.add("item", "yabai.watcher", {
    drawing       = false,
    updates       = true,
    padding_left  = 0,
    padding_right = 0,
})

local layout_events = { table.unpack(Yabai.events.for_layout_refresh) }
-- Native events also keep the bar current if yabai's signals are unavailable.
table.insert(layout_events, "space_windows_change")
table.insert(layout_events, "front_app_switched")
table.insert(layout_events, "space_change")
table.insert(layout_events, "display_change")
table.insert(layout_events, "system_woke")
table.insert(layout_events, "forced")

local refresh_scheduled = false
watcher:subscribe(layout_events, function()
    if refresh_scheduled then return end
    refresh_scheduled = true
    Sbar.delay(0.1, function()
        refresh_scheduled = false
        refresh()
    end)
end)

Sbar.delay(0.5, function()
    build_pool()
    refresh()
end)
