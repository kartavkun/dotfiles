{ pkgs, ... }:

{
  environment.systemPackages = [ pkgs.sunshine ];

  # Streaming ports for Moonlight.
  networking.firewall.allowedTCPPorts = [
    47984
    47989
    48010
  ];
  networking.firewall.allowedUDPPorts = [
    47998
    47999
    48000
  ];
}
