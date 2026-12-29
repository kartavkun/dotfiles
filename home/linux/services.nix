{
  config,
  pkgs,
  lib,
  ...
}:
let
  session = "hyprland-session.target";
  rice = pkgs.writeShellApplication {
    name = "rice-theme";
    runtimeInputs = with pkgs; [
      coreutils
      diffutils
      dconf
      jq
    ];
    text = builtins.readFile ../../scripts/rice-theme.sh;
  };
  cables = pkgs.writeShellApplication {
    name = "virtual-cables";
    runtimeInputs = with pkgs; [
      pulseaudio
      gawk
      findutils
    ];
    text = builtins.readFile ../../scripts/virtual-cables.sh;
  };
in
{
  xdg.configFile."rice-theme.json".text = builtins.toJSON (import ../theme.nix);
  systemd.user = {
    services.rice-theme = {
      Unit.Description = "Apply the scheduled Monokai desktop palette";
      Service = {
        Type = "oneshot";
        ExecStart = "${lib.getExe rice} auto";
      };
      Install.WantedBy = [ session ];
    };
    timers.rice-theme = {
      Unit = {
        Description = "Switch theme at 07:00 and 19:00";
        PartOf = [ session ];
      };
      Timer = {
        OnCalendar = "*-*-* 07,19:00:00";
        Persistent = true;
      };
      Install.WantedBy = [ session ];
    };
    # Manual start only: this rewires existing PipeWire loopbacks.
    services.virtual-cables = {
      Unit.Description = "Virtual Audio Cables";
      Service = {
        Type = "oneshot";
        ExecStart = lib.getExe cables;
        RemainAfterExit = true;
      };
    };
  };

  home.packages = [ pkgs.sunshine ];
  # The web UI owns subsequent changes and credentials.
  home.activation.sunshineConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    conf="${config.xdg.configHome}/sunshine/sunshine.conf"
    if [[ ! -e "$conf" && ! -L "$conf" ]]; then
      run install -Dm600 ${pkgs.writeText "sunshine.conf" "output_name = ipad\n"} "$conf"
    fi
  '';
}
