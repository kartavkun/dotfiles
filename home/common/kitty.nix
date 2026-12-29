{ lib, ... }:
let
  inherit (import ../theme.nix) light dark;
  theme =
    colors: brightBlack: ansi:
    lib.concatStringsSep "\n" (
      lib.mapAttrsToList (key: value: "${key} ${value}") colors
      ++ lib.imap0 (i: color: "color${toString i} ${color}") (
        ansi ++ [ brightBlack ] ++ builtins.tail ansi
      )
    )
    + "\n";
  sun =
    theme
      {
        inherit (light) foreground background;
        selection_foreground = light.foreground;
        selection_background = "#e5d7cb";
        cursor = "#72696d";
        url_color = light.clock;
        tab_bar_background = light.surface;
        active_tab_foreground = light.foreground;
        active_tab_background = light.background;
        inactive_tab_foreground = light.muted;
        inactive_tab_background = light.surface;
        active_border_color = "#72696d";
        inactive_border_color = light.border;
      }
      light.muted
      (
        with light;
        [
          background
          danger
          accent
          warning
          "#a34924"
          visited
          clock
          foreground
        ]
      );
  classic =
    theme
      {
        inherit (dark) background foreground;
        cursor = dark.foreground;
        selection_background = dark.foreground;
        selection_foreground = dark.background;
        active_tab_background = "#75715e";
        active_tab_foreground = dark.background;
        active_border_color = "#75715e";
        inactive_tab_background = dark.background;
        inactive_tab_foreground = "#75715e";
        inactive_border_color = "#75715e";
        url_color = dark.foreground;
      }
      "#75715e"
      (
        with dark;
        [
          background
          danger
          accent
          warning
          clock
          "#fd971f"
          visited
          foreground
        ]
      );
in
{
  xdg.configFile = {
    "kitty/light-theme.auto.conf".text = sun;
    "kitty/no-preference-theme.auto.conf".text = sun;
    "kitty/dark-theme.auto.conf".text = classic;
  };

  programs.kitty = {
    enable = true;
    font = {
      name = "JetBrains Mono";
      size = 12;
    };
    settings = {
      bold_font = "auto";
      italic_font = "auto";
      bold_italic_font = "auto";
      disable_ligatures = "never";
      text_fg_override_threshold = "4.5ratio";
      dim_opacity = 0.9;
      cursor_shape = "beam";
      cursor_blink_interval = 0;
      cursor_stop_blinking_after = 0;
      copy_on_select = false;
      window_padding_width = 8;
      background_opacity = 1;
      confirm_os_window_close = 0;
      hide_window_decorations = false;
      allow_remote_control = true;
      remember_window_size = false;
      tab_bar_edge = "top";
      tab_bar_style = "powerline";
      tab_bar_align = "left";
      tab_title_template = ''"{title}"'';
      scrollback_lines = 10000;
      wheel_scroll_multiplier = 5;
      enabled_layouts = "splits:split_axis=auto,stack";
    };
    keybindings = {
      "ctrl+shift+enter" = "launch --location=split";
      "ctrl+shift+backslash" = "launch --location=vsplit";
      "ctrl+shift+alt+minus" = "launch --location=hsplit";
      "ctrl+shift+h" = "neighboring_window left";
      "ctrl+shift+l" = "neighboring_window right";
      "ctrl+shift+k" = "neighboring_window up";
      "ctrl+shift+j" = "neighboring_window down";
      "ctrl+shift+left" = "resize_window narrower";
      "ctrl+shift+right" = "resize_window wider";
      "ctrl+shift+up" = "resize_window taller";
      "ctrl+shift+down" = "resize_window shorter";
      "ctrl+shift+0" = "resize_window reset";
      "ctrl+shift+/" = "next_layout";
      "ctrl+w" = "new_tab";
      "ctrl+q" = "close_tab";
      "ctrl+tab" = "next_tab";
      "ctrl+shift+tab" = "previous_tab";
      "ctrl+shift+alt+r" = "reload_config";
    };
    extraConfig = "include light-theme.auto.conf";
  };
}
