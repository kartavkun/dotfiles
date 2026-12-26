{ pkgs, inputs, ... }:

{
  programs.nixcord = {
    enable = true;
    user = "kartavkun";

    discord.phoenix = {
      enable = true;
      clientmod = "sunbird";
    };

    config.plugins.sunbird = {
      fakenitro.enable = true;
    };
  };

  environment.systemPackages = with pkgs; [
    alacritty
    kitty
    localsend
    moonlight-qt
    prismlauncher
    obsidian
    spotify
    utm
    transmission_4-mac
    keycastr
    keepingyouawake
    betterdisplay
    iloader
    tetrio-desktop
    inputs.llm-agents.packages.aarch64-darwin.chatgpt
  ];

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.dejavu-sans-mono
    maple-mono.NF
    sketchybar-app-font
  ];
}
