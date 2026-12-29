{ config, inputs, ... }:

{
  imports = [ inputs.home-manager.darwinModules.home-manager ];

  users.users.${config.system.primaryUser}.home = "/Users/${config.system.primaryUser}";
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    users.${config.system.primaryUser} = import ../home.nix;
  };

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    substituters = [
      "https://cache.numtide.com"
    ];
    trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
    ];
  };

  programs.zsh.enable = true;
  nixpkgs.config.allowUnfree = true;
}
