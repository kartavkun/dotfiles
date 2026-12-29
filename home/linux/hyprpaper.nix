{
  services.hyprpaper = {
    enable = true;
    systemdTarget = "hyprland-session.target";
    settings.wallpaper =
      map
        (monitor: {
          inherit monitor;
          path = "${../../wallpapers/lain.jpg}";
          fit_mode = "cover";
        })
        [
          "HDMI-A-1"
          "HDMI-A-2"
          "eDP-1"
          "ipad"
        ];
  };
}
