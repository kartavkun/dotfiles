{ pkgs, ... }:

{
  imports = [
    ../../configuration.nix
    ../../modules/cli.nix
    ../../modules/desktop.nix
    ../../modules/flclashx.nix
    ../../modules/spotify.nix
    ../../modules/sunshine.nix
    ../../modules/zen-browser.nix
    ../../modules/zapret.nix
    ../../modules/audio-fix.nix
    ./hardware-configuration.nix
    ./filesystems.nix
  ];

  boot.kernelPackages = pkgs.linuxPackages_zen;

  networking.hostName = "bashka";

  time.timeZone = "Asia/Yekaterinburg";

  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.extraFiles = {
    "EFI/BOOT/.contentVisibility" = pkgs.writeText "oc-boot-visibility" "Auxiliary";
    "EFI/nixos/.contentFlavour" = pkgs.writeText "oc-nixos-flavour" "NixOS:Linux";
  };
  boot.loader.efi.canTouchEfiVariables = true;

  fileSystems."/boot".options = [ "umask=0077" ];

  users.users.kartavkun = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "networkmanager"
    ];
    shell = pkgs.zsh;
    packages = [ pkgs.tree ];
  };

  programs.throne.enable = true;
  programs.throne.tunMode.enable = true;

  # Keep the state version of the existing installation.
  system.stateVersion = "27.05";
}
