---@meta
---yabai integration module

require("yabaiapi.types")

---@type YabaiAPI
local Y = {}

---@type SbarModule|nil
Y._sbar = nil

---@param sbar SbarModule
function Y.attach(sbar)
    Y._sbar = sbar
end

---@return SbarModule
local function sbar()
    if not Y._sbar then error("yabai: call yabai.attach(sbar) before using the module", 3) end
    return Y._sbar
end
Y._sbar_get = sbar

---@param args string
---@param cb   fun(result: any, err?: string)
function Y.cli(args, cb)
    sbar().exec("yabai -m " .. args, function(result, exit_code)
        if exit_code and exit_code ~= 0 then
            return cb(nil, "yabai exited " .. tostring(exit_code))
        end
        if result == nil then return cb(nil, "empty yabai output") end
        cb(result)
    end)
end

require("yabaiapi.query")(Y)
require("yabaiapi.command")(Y)
Y.events = require("yabaiapi.events")

function Y.register_events()
    local s = sbar()
    for _, name in ipairs(Y.events.all) do
        s.add("event", name)
    end

    -- Declaring a SketchyBar event does not make yabai emit it.
    local events = {}
    for _, name in ipairs(Y.events.for_layout_refresh) do
        events[#events + 1] = name:gsub("^yabai_", "")
    end
    s.exec([[
        sketchybar_bin=$(command -v sketchybar) || exit 1
        for event in ]] .. table.concat(events, " ") .. [[; do
            label="sketchybar_yabai_$event"
            yabai -m signal --remove "$label" 2>/dev/null
            yabai -m signal --add label="$label" event="$event" \
                action="\"$sketchybar_bin\" --trigger yabai_$event" || exit 1
        done
    ]], function(_, exit_code)
        if exit_code and exit_code ~= 0 then
            print("[yabai] failed to register SketchyBar signals")
        end
    end)
end

return Y
