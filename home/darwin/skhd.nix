{ config, lib, ... }:
{
  services.skhd = {
    enable = true;
    config = ''
      .blacklist [
          "UTM"
      ]

      alt - return : kitty -d "$HOME"

      ${lib.concatMapStringsSep "\n" (
        i:
        "alt + shift - ${toString (lib.mod i 10)} : yabai -m window --space ${toString i}; yabai -m space --focus ${toString i}"
      ) (lib.range 1 10)}

      alt - v : yabai -m window --toggle float
      alt - m : yabai -m query --windows --space | jq '.[].id' | xargs -I{} yabai -m window {} --toggle zoom-fullscreen
      alt - q : yabai -m window $(yabai -m query --windows --window | jq '.id') --close
      alt - tab : yabai -m space --focus $(($(yabai -m query --spaces --space | jq '.index') % 10 + 1))
      shift + alt - tab : yabai -m space --focus $(( ($(yabai -m query --spaces --space | jq '.index') + 8) % 10 + 1 ))
    '';
  };
  launchd.agents.skhd.config.EnvironmentVariables.PATH =
    "/etc/profiles/per-user/${config.home.username}/bin:/run/current-system/sw/bin:/usr/bin:/bin:/usr/sbin:/sbin";
}
