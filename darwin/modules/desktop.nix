{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    alacritty
    kitty
    localsend
    telegram-desktop
    moonlight-qt
    prismlauncher
    obsidian
    spotify
    discord
    utm
    transmission_4-mac
    keycastr
    keepingyouawake
    betterdisplay
    chatgpt
    iloader
    tetrio-desktop
  ];

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.dejavu-sans-mono
    maple-mono.NF
    sketchybar-app-font
  ];
}
