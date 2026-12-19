{
  imports = [
    ../../configuration.nix
    ../../modules/cli.nix
    ../../modules/defaults.nix
    ../../modules/desktop.nix
    ../../modules/homebrew.nix
    ../../modules/services.nix
  ];

  nixpkgs.hostPlatform = "aarch64-darwin";
  system.primaryUser = "kartavkun";
  system.stateVersion = 7;
}
