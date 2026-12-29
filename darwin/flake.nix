{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-homebrew.url = "github:zhaofengli/nix-homebrew";

    nixcord.url = "github:4evy/nixcord";

    llm-agents.url = "github:numtide/llm-agents.nix";
  };

  outputs =
    inputs:
    let
      macBookAir = inputs.nix-darwin.lib.darwinSystem {
        specialArgs = {
          inherit inputs;
          fallbackPkgs = import inputs.llm-agents.inputs.nixpkgs {
            system = "aarch64-darwin";
            config.allowUnfree = true;
          };
        };
        modules = [
          ./hosts/MacBookAir
          inputs.nix-homebrew.darwinModules.nix-homebrew
          inputs.nixcord.darwinModules.nixcord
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
