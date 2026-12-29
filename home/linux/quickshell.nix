{ osConfig, ... }:
{
  programs.quickshell = {
    enable = true;
    systemd = {
      enable = true;
      target = "hyprland-session.target";
    };
  };
  systemd.user.services.quickshell.Unit.PartOf = [ "hyprland-session.target" ];
  xdg.configFile = {
    quickshell = {
      source = ../../config/quickshell;
      recursive = true;
    };
    "quickshell/Settings.js".text = ''
      var theme = ${builtins.toJSON (import ../theme.nix)};
      var asahi = ${builtins.toJSON (osConfig.networking.hostName == "raptiloide")};
    '';
  };
}
