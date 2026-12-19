{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-homebrew.url = "github:zhaofengli/nix-homebrew";
  };

  outputs =
    inputs:
    let
      macBookAir = inputs.nix-darwin.lib.darwinSystem {
        modules = [
          ./hosts/MacBookAir
          inputs.nix-homebrew.darwinModules.nix-homebrew
        ];
      };
    in
    {
      darwinConfigurations = {
        MacBookAir = macBookAir;
        MacBook-Air-kartavkun = macBookAir;
      };
    };
}
