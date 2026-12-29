{ pkgs, ... }:

{
  imports = [
    ../../configuration.nix
    ../../hardware/apple-silicon-support
    ../../modules/cli.nix
    ../../modules/desktop.nix
    ../../modules/flclashx.nix
    ../../modules/spotify.nix
    ../../modules/sunshine.nix
    ../../modules/zen-browser.nix
    ../../modules/zapret.nix
    ./hardware-configuration.nix
    ./keyboard.nix
    ./remember-boot-os.nix
  ];

  networking.hostName = "raptiloide";
  time.timeZone = "Asia/Yekaterinburg";

  hardware.asahi.enable = true;
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = false;
  fileSystems."/boot".options = [ "umask=0077" ];
  services.rememberBootOS.enable = true;

  users.users.kartavkun = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "networkmanager"
    ];
    shell = pkgs.zsh;
    packages = [ pkgs.tree ];
  };

  environment.systemPackages = [
    pkgs.brightnessctl
  ];

  programs.throne.enable = true;
  programs.throne.tunMode.enable = true;

  # Keep the state version of the existing installation.
  system.stateVersion = "27.05";
}
