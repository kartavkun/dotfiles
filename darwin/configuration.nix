{
  config,
  inputs,
  pkgs,
  fallbackPkgs,
  ...
}:

{
  imports = [ inputs.home-manager.darwinModules.home-manager ];

  users.users.${config.system.primaryUser}.home = "/Users/${config.system.primaryUser}";
  home-manager = {
    extraSpecialArgs = { inherit inputs fallbackPkgs; };
    useGlobalPkgs = true;
    useUserPackages = true;
    users.${config.system.primaryUser} = import ../home;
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

  # Used by system rebuilds, yabai and App Store activation.
  environment.systemPackages = with pkgs; [
    git
    jq
    mas
  ];
  programs.zsh.enable = true;
  nixpkgs.config.allowUnfree = true;
}
