{ pkgs, ... }:

{
  networking.networkmanager.enable = true;

  programs.git.enable = true;
  programs.zsh.enable = true;
  environment.systemPackages = [ pkgs.stow ];

  nix.settings = {
    extra-experimental-features = [
      "nix-command"
      "flakes"
    ];
    use-xdg-base-directories = true;
  };

  nixpkgs.config.allowUnfree = true;
  zramSwap.enable = true;
}
