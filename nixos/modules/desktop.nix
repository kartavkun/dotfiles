{ pkgs, ... }:

{
  programs.hyprland.enable = true;
  programs.nm-applet.enable = true;
  programs.localsend.enable = true;
  programs.dconf.enable = true;

  services.displayManager.ly.enable = true;
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.ly.enableGnomeKeyring = true;
  security.polkit.enable = true;

  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };
  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;
  services.dunst.enable = true;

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

  environment.systemPackages = with pkgs; [
    adw-gtk3
    chromium
    cliphist
    hyprpaper
    hyprpolkitagent
    hyprshot
    kitty
    mpv
    nemo
    pamixer
    pavucontrol
    playerctl
    quickshell
    rofi
    telegram-desktop
    wl-clipboard
    yt-dlp
  ];

  fonts.packages = with pkgs.nerd-fonts; [
    dejavu-sans-mono
    fira-code
    jetbrains-mono
  ];
}
