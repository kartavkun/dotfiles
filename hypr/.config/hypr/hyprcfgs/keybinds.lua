local programs = require("hyprcfgs.my_programs")
local mod = "SUPER"
local home = "$HOME"

hl.bind(mod .. " + Return", hl.dsp.exec_cmd(programs.terminal))
hl.bind(mod .. " + Q", hl.dsp.window.close())
hl.bind(mod .. " + R", hl.dsp.exec_cmd("qs ipc call launcher toggle"))
hl.bind(mod .. " + SHIFT + L", hl.dsp.exec_cmd("qs ipc call powermenu toggle"))
hl.bind(mod .. " + CTRL + L", hl.dsp.exec_cmd("hyprlock"))
hl.bind(mod .. " + T", hl.dsp.exec_cmd(programs.file_manager))
hl.bind(mod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind("ALT + Space", hl.dsp.exec_cmd(programs.menu))
hl.bind(mod .. " + P", hl.dsp.window.pseudo())
hl.bind(mod .. " + F", hl.dsp.exec_cmd(programs.browser))
hl.bind("ALT + Tab", hl.dsp.group.next())
hl.bind(mod .. " + SHIFT + A", hl.dsp.exec_cmd("cliphist wipe"))
hl.bind(mod .. " + M", hl.dsp.window.fullscreen({ action = "toggle", mode = "fullscreen" }))
for key, direction in pairs({ H = "left", J = "right", K = "up", L = "down" }) do
    hl.bind(mod .. " + " .. key, hl.dsp.focus({ direction = direction }))
end
for i = 1, 10 do
    local key = i % 10
    hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end
hl.bind(mod .. " + Tab", hl.dsp.focus({ workspace = "m+1" }))
hl.bind(mod .. " + SHIFT + Tab", hl.dsp.focus({ workspace = "m-1" }))
hl.bind(mod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))
hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
hl.bind("ALT + SHIFT + 3", hl.dsp.exec_cmd("hyprscreenshot --region \"$(hyprctl -j activewindow | jq -r '\"\\(.at[0]),\\(.at[1]) \\(.size[0])x\\(.size[1])\"')\" --notify"))
hl.bind("ALT + SHIFT + 1", hl.dsp.exec_cmd("hyprscreenshot --monitor \"$(hyprctl -j monitors | jq -r '.[] | select(.focused).name')\" --notify"))
hl.bind("ALT + SHIFT + 2", hl.dsp.exec_cmd("hyprscreenshot --notify"))
hl.bind("CTRL + backslash", hl.dsp.pass({ window = "class:^(com\\.obsproject\\.Studio)$" }))
hl.bind("ALT + backslash", hl.dsp.pass({ window = "class:^(com\\.obsproject\\.Studio)$" }))
hl.bind(mod .. " + I", hl.dsp.exec_cmd(home .. "/.local/bin/toggle-ipad"))

hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+"))
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"))
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"))
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"))
hl.bind("XF86AudioStop", hl.dsp.exec_cmd("playerctl stop"))
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"))
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"))
