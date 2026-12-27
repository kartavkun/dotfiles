local colors   = require("colors")

---@type RiftAPI
local rift     = require("riftapi")

local MAX_WS   = 10
-- shortcut: three app icons per space keep the row compact, revisit if more are needed.
local MAX_APPS = 3

---@class WsSlot
---@field num     SbarItem
---@field apps    SbarItem[]
---@field bracket SbarItem

---@type WsSlot[]
local slots    = {}

local function name_num(i) return "rift.ws." .. i .. ".num" end
local function name_app(i, j) return "rift.ws." .. i .. ".app." .. j end
local function name_brk(i) return "rift.ws." .. i .. ".bracket" end

local function make_num(i)
    local item = Sbar.add("item", name_num(i), {
        drawing = false,
        icon = {
            string        = tostring(i + 1),
            font          = { style = "Bold", size = 13 },
            color         = colors.muted,
            width         = 27,
            align         = "center",
            padding_left  = 0,
            padding_right = 0,
        },
        padding_left = 2,
        padding_right = 2,
        label = { drawing = false },
    })
    item:subscribe("mouse.clicked", function(env)
        if env.BUTTON == "right" then
            rift.workspace.create()
        else
            rift.workspace.switch(i)
        end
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
            image   = { scale = 0.47 },
        },
    })
end

local function make_bracket(i, members)
    return Sbar.add("bracket", name_brk(i), members, {
        background  = {
            drawing       = false,
            color         = colors.accent,
            height        = 25,
            corner_radius = 5,
        },
    })
end

local function build_pool()
    for i = 0, MAX_WS - 1 do
        local num = make_num(i)
        local apps = {}
        local members = { num.name }
        for j = 1, MAX_APPS do
            apps[j] = make_app(i, j)
            members[#members + 1] = apps[j].name
        end
        local bracket = make_bracket(i, members)
        slots[i] = { num = num, apps = apps, bracket = bracket }
    end
end

---@param ws RiftWorkspace
---@param slot WsSlot
local function paint(ws, slot)
    local active = ws.is_active
    local apps, seen = {}, {}
    for _, win in ipairs(ws.windows or {}) do
        local app = win.app_name
        if app and not seen[app] then
            apps[#apps + 1] = app
            seen[app] = true
            if #apps == MAX_APPS then break end
        end
    end

    slot.num:set({
        drawing = true,
        icon = { color = active and colors.background or apps[1] and colors.foreground or colors.muted },
    })

    for j = 1, MAX_APPS do
        local app = apps[j]
        local item = slot.apps[j]
        if app then
            item:set({
                drawing    = true,
                background = {
                    image = { string = "app." .. app, scale = active and 0.57 or 0.47 },
                },
            })
        else
            item:set({ drawing = false })
        end
    end

    slot.bracket:set({
        background = {
            drawing = active,
        },
    })
end

local function hide(slot)
    slot.num:set({ drawing = false })
    for j = 1, MAX_APPS do
        slot.apps[j]:set({ drawing = false })
    end
    slot.bracket:set({ background = { drawing = false } })
end

---@param ws_list RiftWorkspace[]
local function render(ws_list)
    local seen = {}
    for _, ws in ipairs(ws_list) do
        local i = ws.index
        local slot = slots[i]
        if slot then
            paint(ws, slot)
            seen[i] = true
        else
            print(string.format("[rift] workspace index %d exceeds MAX_WS=%d", i, MAX_WS))
        end
    end
    for i = 0, MAX_WS - 1 do
        if not seen[i] then hide(slots[i]) end
    end
end

local function refresh()
    local ws_list, err = rift.query.workspaces()
    if not ws_list then
        print("[rift] " .. tostring(err))
        return
    end
    render(ws_list)
end

build_pool()

local watcher = Sbar.add("item", "rift.watcher", { drawing = false, updates = true })
local scheduled = false
local function schedule_refresh()
    if scheduled then return end
    scheduled = true
    Sbar.delay(0.1, function()
        scheduled = false
        refresh()
    end)
end
watcher:subscribe({ "space_change", "system_woke", "forced", "theme_changed" }, schedule_refresh)
rift.subscribe({ "*" }, schedule_refresh)
