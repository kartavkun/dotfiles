local M = {}

local modes = {
    dual = {
        { output = "HDMI-A-1", mode = "1920x1080@74", position = "0x0", scale = 1, disabled = false },
        { output = "HDMI-A-2", mode = "1920x1080@60", position = "0x1080", scale = 1, transform = 2, disabled = false },
        { output = "ipad", mode = "1920x1440@60", position = "-1920x720", scale = 1, disabled = false },
    },
    single = {
        { output = "HDMI-A-1", mode = "1920x1080@74", position = "0x0", scale = 1, disabled = false },
        { output = "HDMI-A-2", disabled = true },
        { output = "ipad", mode = "1920x1440@60", position = "0x1080", scale = 1, disabled = false },
    },
}

local function state_path()
    return os.getenv("HOME") .. "/.cache/hypr-monitor-mode"
end

function M.current_mode()
    local file = io.open(state_path(), "r")
    if not file then
        return "single"
    end
    local mode = file:read("*l")
    file:close()
    return mode == "dual" and "dual" or "single"
end

function M.apply(mode)
    for _, monitor in ipairs(modes[mode] or modes.single) do
        hl.monitor(monitor)
    end
end

hl.device({ name = "epic-mouse-v1", sensitivity = -0.5 })
hl.bind("SUPER + SHIFT + I", hl.dsp.exec_cmd("hypr-monitor-mode"))
hl.on("hyprland.start", function()
    if M.current_mode() == "single" then
        hl.exec_cmd("hyprctl output create headless ipad 2>/dev/null || true")
    end
end)

M.apply(M.current_mode())
return M
