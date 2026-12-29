{ pkgs, inputs, ... }:

let
  cursorTheme = "macOS";
in
{

  imports = [
    inputs.nixcord.nixosModules.nixcord
  ];

  programs.hyprland.enable = true;
  programs.localsend.enable = true;
  programs.dconf.enable = true;

  xdg.icons.fallbackCursorThemes = [ cursorTheme ];
  environment.sessionVariables = {
    XCURSOR_THEME = cursorTheme;
    XCURSOR_SIZE = "24";
  };

  services.displayManager.ly.enable = true;
  services.gnome.gnome-keyring.enable = true;
  services.gvfs.enable = true;
  hardware.bluetooth.enable = true;
  services.blueman.enable = true;
  security.pam.services.hyprlock = { };
  security.pam.services.ly.enableGnomeKeyring = true;
  security.polkit.enable = true;

  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };
  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;

  qt = {
    enable = true;
    platformTheme = "qt5ct";
  };

  programs.appimage = {
    enable = true;
    binfmt = true;
    package = pkgs.appimage-run.override {
      extraPkgs = pkgs: [ pkgs.libepoxy ];
    };
  };

  programs.nixcord = {
    enable = true;
    user = "kartavkun";

    discord.phoenix = {
      enable = true;
      clientMod = "sunbird";
    };

    config.plugins.sunbird = {
      fakenitro.enable = true;
    };
  };

  environment.systemPackages = with pkgs; [
    adw-gtk3
    apple-cursor
    blueman
    (chromium.override { enableWideVine = true; })
    cliphist
    hyprpaper
    hyprpolkitagent
    (inputs.hypr-screenshot-pkgs.legacyPackages.${pkgs.stdenv.hostPlatform.system}.callPackage
      ../packages/hyprscreenshot.nix
      { }
    )
    hyprlock
    hypridle
    jq
    kitty
    libnotify
    mpv
    nemo
    pamixer
    pavucontrol
    playerctl
    quickshell
    telegram-desktop
    wl-clipboard
    yt-dlp
    obs-studio
    inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.chatgpt
    steam
    prismlauncher
  ];

  fonts.packages = with pkgs.nerd-fonts; [
    dejavu-sans-mono
    fira-code
    jetbrains-mono
  ];
}
