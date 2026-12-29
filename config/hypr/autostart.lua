local home = os.getenv("HOME")

hl.on("hyprland.start", function()
    -- Applications
    for _, cmd in ipairs({
        "systemctl --user start hyprpolkitagent.service",
        "pamixer",
        home .. "/.config/autostart/libinput-gestures.desktop",
        "wl-clipboard-history -t",
        "wl-paste --type text --watch cliphist store",
        "wl-paste --type image --watch cliphist store",
        "sunshine",
        "FlClashX",
    }) do
        hl.exec_cmd(cmd)
    end
end)
