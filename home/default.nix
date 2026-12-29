{ osClass, lib, ... }:
{
  imports = [
    ./common/git.nix
    ./common/kitty.nix
    ./common/neovim.nix
    ./common/packages.nix
    ./common/tmux.nix
    ./common/zsh.nix
  ]
  ++ lib.optionals (osClass == "nixos") [
    ./linux/hyprland.nix
    ./linux/hypridle.nix
    ./linux/hyprlock.nix
    ./linux/hyprpaper.nix
    ./linux/quickshell.nix
    ./linux/services.nix
    ./linux/waybar.nix
  ]
  ++ lib.optionals (osClass == "darwin") [
    ./darwin/sketchybar.nix
    ./darwin/packages.nix
    ./darwin/skhd.nix
  ];

  home.stateVersion = "27.05";
}
