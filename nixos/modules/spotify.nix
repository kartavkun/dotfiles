{ pkgs, ... }:

{
  environment.systemPackages = [
    (pkgs.callPackage ../packages/spotify.nix { })
  ];
}
