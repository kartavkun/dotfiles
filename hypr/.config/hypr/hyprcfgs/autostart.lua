local home = os.getenv("HOME")

hl.on("hyprland.start", function()
    -- D-Bus activates the packaged portal services using the session environment.
    hl.exec_cmd(
        "dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP" ..
        " && systemctl --user start hyprpolkitagent.service"
    )

    -- Applications
    for _, cmd in ipairs({
        "quickshell -n",
        "systemctl --user start rice-theme.timer rice-theme.service",
        "hyprpaper",
        "hyprshot",
        "blueman-applet",
        "dunst",
        "nm-applet",
        "pamixer",
        home .. "/.config/autostart/libinput-gestures.desktop",
        "wl-clipboard-history -t",
        "wl-paste --type text --watch cliphist store",
        "wl-paste --type image --watch cliphist store",
        "flclashx",
        "sunshine",
    }) do
        hl.exec_cmd(cmd)
    end
end)
