{
  osConfig,
  lib,
  pkgs,
  ...
}:
let
  inherit (osConfig.networking) hostName;
  inherit (import ../theme.nix) light;
  rgb = color: "rgb(${lib.removePrefix "#" color})";
in
{
  wayland.windowManager.hyprland = {
    enable = true;
    package = null;
    portalPackage = null;
    configType = "lua";
    # Quickshell launches tools from the per-user profile.
    systemd.variables = [
      "DISPLAY"
      "HYPRLAND_INSTANCE_SIGNATURE"
      "WAYLAND_DISPLAY"
      "XDG_CURRENT_DESKTOP"
      "XDG_SESSION_TYPE"
      "PATH"
      "QT_QPA_PLATFORMTHEME"
      "HYPRCURSOR_THEME"
      "HYPRCURSOR_SIZE"
    ];
    settings = {
      env = [
        {
          _args = [
            "QT_QPA_PLATFORMTHEME"
            "qt5ct:qt6ct"
          ];
        }
        {
          _args = [
            "HYPRCURSOR_THEME"
            "macOS-hypr"
          ];
        }
        {
          _args = [
            "HYPRCURSOR_SIZE"
            "24"
          ];
        }
      ];
      config = {
        input = {
          kb_layout = "us,ru";
          kb_variant = "";
          kb_model = "";
          kb_options = "grp:win_space_toggle";
          kb_rules = "";
          follow_mouse = 1;
          sensitivity = 0;
          accel_profile = "flat";
          natural_scroll = true;
          touchpad.natural_scroll = true;
        };
        cursor = {
          zoom_rigid = false;
          no_hardware_cursors = 1;
        };
        general = {
          gaps_in = 4;
          gaps_out = 6;
          border_size = 2;
          col = {
            active_border = rgb light.accent;
            inactive_border = rgb light.border;
          };
          resize_on_border = false;
          allow_tearing = false;
          layout = "dwindle";
        };
        decoration = {
          rounding = 10;
          rounding_power = 2;
          active_opacity = 1;
          inactive_opacity = 1;
          shadow = {
            enabled = true;
            range = 4;
            render_power = 3;
            color = lib.generators.mkLuaInline "0xee1a1a1a";
          };
          blur = {
            enabled = true;
            size = 3;
            passes = 1;
            vibrancy = 0.1696;
          };
        };
        animations.enabled = true;
        dwindle.preserve_split = true;
        master.new_status = "master";
        misc = {
          force_default_wallpaper = -1;
          disable_hyprland_logo = false;
        };
      };
      monitor = {
        output = "";
        mode = "preferred";
        position = "auto";
        scale = 1;
      };
    };
    extraLuaFiles = {
      "hyprcfgs.autostart" = ../../config/hypr/autostart.lua;
      "hyprcfgs.keybinds" = ../../config/hypr/keybinds.lua;
      "hyprcfgs.my_programs" = {
        content = ../../config/hypr/my_programs.lua;
        autoLoad = false;
      };
      "hyprcfgs.hosts.${hostName}" = {
        content = ../../config/hypr/hosts + "/${hostName}.lua";
        autoLoad = false;
      };
    };
    extraConfig = ''
      ${builtins.readFile ../../config/hypr/animations.lua}
      require("hyprcfgs.hosts.${hostName}")
    '';
  };
  home.packages = map (
    name:
    pkgs.writeShellApplication {
      inherit name;
      runtimeInputs = [
        osConfig.programs.hyprland.package
        pkgs.gnugrep
        pkgs.coreutils
      ];
      text = builtins.readFile (../../scripts + "/${name}");
    }
  ) ([ "toggle-ipad" ] ++ lib.optional (hostName == "bashka") "hypr-monitor-mode");
}
