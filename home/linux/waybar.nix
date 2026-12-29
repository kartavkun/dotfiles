{ lib, ... }:
{
  programs.waybar = {
    enable = true;
    style = ../../config/waybar/style.css;
    settings.mainBar = {
      layer = "bottom";
      position = "top";
      mod = "dock";
      exclusive = true;
      passthrough = false;
      gtk-layer-shell = true;
      height = 48;
      modules-left = [ "hyprland/workspaces" ];
      modules-right = [
        "tray"
        "pulseaudio"
        "hyprland/language"
        "battery"
        "clock"
      ];
      "hyprland/window" = {
        format = "{}";
      };
      "hyprland/workspaces" = {
        persistent-workspaces."*" = lib.range 1 10;
      };
      "hyprland/language" = {
        format = "{}";
        format-ru = "Rus";
        format-us = "Eng";
        format-en = "Eng";
      };
      tray = {
        icon-size = 16;
        spacing = 10;
      };
      clock = {
        interval = 60;
        format = " {:%H:%M  %d/%m}";
        tooltip-format = "<tt><small>{calendar}</small></tt>";
      };
      battery = {
        states = {
          good = 95;
          warning = 30;
          critical = 20;
        };
        format = "{icon} {capacity}%";
        format-charging = " {capacity}%";
        format-plugged = " {capacity}%";
        format-alt = "{time} {icon}";
        format-icons = [
          "󰂎"
          "󰁺"
          "󰁻"
          "󰁼"
          "󰁽"
          "󰁾"
          "󰁿"
          "󰂀"
          "󰂁"
          "󰂂"
          "󰁹"
        ];
      };
      pulseaudio = {
        format = "{icon} {volume}%";
        tooltip = false;
        format-muted = " Muted";
        on-click = "pavucontrol";
        on-scroll-up = "pamixer -i 5";
        on-scroll-down = "pamixer -d 5";
        scroll-step = 5;
        format-icons = {
          headphone = "";
          hands-free = "";
          headset = "";
          phone = "";
          portable = "";
          car = "";
          default = [
            ""
            ""
            ""
          ];
        };
      };
    };
  };
  xdg.configFile."waybar/scripts".source = ../../config/waybar/scripts;
}
