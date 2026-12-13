local home = os.getenv("HOME")

hl.on("hyprland.start", function()
    -- Initialize session environment and Polkit
    hl.exec_cmd(
        "dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP" ..
        " && systemctl --user start hyprpolkitagent.service"
    )

    -- Applications
    for _, cmd in ipairs({
        "waybar",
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
        home .. "/.config/hypr/xdg-portal-hyprland",
        "/usr/lib/xdg-desktop-portal-hyprland & /usr/lib/xdg-desktop-portal",
        "flclashx",
        "sunshine",
    }) do
        hl.exec_cmd(cmd)
    end
end)
