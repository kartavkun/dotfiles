{ inputs, ... }:

{
  imports = [ inputs.flclashx.nixosModules.default ];

  programs.flclashx = {
    enable = true;
    tun = {
      enable = true;
      owner = "kartavkun";
    };
  };

  systemd.services.flclashx-helper.wants = [ "network-online.target" ];
}
