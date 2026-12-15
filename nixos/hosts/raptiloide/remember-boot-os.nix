{ config, lib, pkgs, ... }:

let
  cfg = config.services.rememberBootOS;
in
{
  options.services.rememberBootOS = {
    enable = lib.mkEnableOption
      "Remember NixOS as the last booted OS";

    volume = lib.mkOption {
      type = lib.types.str;
      default = "UEFI boot";
      description = "Apple Silicon boot volume name.";
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [
      pkgs.asahi-bless
    ];

    systemd.services.remember-boot-os = {
      description = "Remember NixOS as default boot OS";

      wantedBy = [ "multi-user.target" ];
      after = [ "local-fs.target" ];

      restartIfChanged = false;

      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;

        ExecStart = ''
          ${pkgs.asahi-bless}/bin/asahi-bless \
            --set-boot ${lib.escapeShellArg cfg.volume} \
            --yes
        '';
      };
    };
  };
}
