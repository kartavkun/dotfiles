{
  programs.hyprlock = {
    enable = true;
    settings = {
      background = {
        monitor = "";
        path = "${../../wallpapers/lain.jpg}";
        color = "rgba(20, 20, 20, 1.0)";
        blur_passes = 0;
      };
      label = [
        {
          monitor = "";
          text = "cmd[update:60000] date +\"%A, %B %-d\"";
          color = "rgba(225, 240, 255, 0.9)";
          font_size = 26;
          font_family = "Fira Sans";
          position = "0, -9%";
          halign = "center";
          valign = "top";
        }
        {
          monitor = "";
          text = "$TIME";
          color = "rgba(220, 240, 255, 0.82)";
          font_size = 112;
          font_family = "Fira Sans Light";
          position = "0, -14%";
          halign = "center";
          valign = "top";
        }
        {
          monitor = "";
          text = "$USER";
          color = "rgba(255, 255, 255, 0.95)";
          font_size = 16;
          font_family = "Fira Sans";
          position = "0, 8%";
          halign = "center";
          valign = "bottom";
        }
      ];
      image = {
        monitor = "";
        path = "$HOME/.face";
        size = 52;
        rounding = -1;
        border_size = 0;
        position = "0, 12%";
        halign = "center";
        valign = "bottom";
      };
      input-field = {
        monitor = "";
        size = "320, 32";
        outline_thickness = 0;
        rounding = 24;
        dots_size = 0.12;
        dots_spacing = 0.25;
        dots_center = true;
        outer_color = "rgba(225, 240, 255, 0.0)";
        inner_color = "rgba(225, 240, 255, 0.0)";
        font_color = "rgba(235, 235, 255, 0.9)";
        font_family = "Fira Sans";
        placeholder_text = "<span foreground=\"##e6e6ffcc\">Enter Password</span>";
        fade_on_empty = false;
        position = "0, 5%";
        halign = "center";
        valign = "bottom";
      };
    };
  };
}
