{ inputs, ... }:

{
  imports = [ inputs.zapret-discord-youtube.nixosModules.default ];

  services.zapret-discord-youtube = {
    enable = false;
    firewallType = "nftables";
    configName = "general (ALT11)";
    youtubeWs = null;
    ipv6 = false;
    gameFilter = "null";
  };
}
