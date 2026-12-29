{ inputs, ... }:

{
  imports = [ inputs.home-manager.nixosModules.home-manager ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    users.kartavkun = import ../home.nix;
  };

  networking.networkmanager.enable = true;

  programs.git = {
    enable = true;
    lfs.enable = true; # Optional: enable Git LFS

    config = {
      user = {
        name = "kartavkun";
        email = "nikitarobezhko@yandex.ru";
      };
    };
  };
  programs.zsh.enable = true;

  nix.settings = {
    extra-experimental-features = [
      "nix-command"
      "flakes"
    ];

    use-xdg-base-directories = true;

    substituters = [
      "https://cache.numtide.com"
      "https://cache.nixos.org"
      "https://kartavkun.cachix.org"
    ];

    trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "kartavkun.cachix.org-1:3dnmYz5fsW+odC9ry1E5tJ7+rDSMcdHXqSD2AGb8llA="
    ];
  };

  nixpkgs.config.allowUnfree = true;
  zramSwap.enable = true;
}
