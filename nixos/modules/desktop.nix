{ pkgs, inputs, ... }:

let
  cursorTheme = "macOS";
  airpodsd = pkgs.rustPlatform.buildRustPackage {
    pname = "airpodsd";
    version = "0.1.0-unstable";

    src = pkgs.fetchFromGitHub {
      owner = "r58Playz";
      repo = "airpodsd";
      rev = "b1d2ae790a2349fcb274f182fca225c0ca45e167";
      hash = "sha256-c29eaV8mq38jZVkko4UYJiWdRiyudIliujGhLnOxuJs=";
    };

    cargoHash = "sha256-pfpM3rpA7fdjUnRjNGUnqqbpQ8KRgCE1PJg5Y1A2YiQ=";
    nativeBuildInputs = [ pkgs.pkg-config ];
    buildInputs = [
      pkgs.dbus
      pkgs.bluez
    ];

    # BlueZ may lack BLE advertisement monitoring while connected battery reports still work.
    postPatch = ''
      substituteInPlace src/daemon.rs \
        --replace-fail 'x = &mut ble => x.context("failed to join ble").flatten()?,' \
        'x = &mut ble => {
          if let Err(error) = x.context("failed to join ble").flatten() {
            log::warn!("BLE advertisement monitoring stopped: {error:#}");
          }
        },'
    '';
  };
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
  systemd.user.services.airpodsd = {
    description = "AirPods battery provider for BlueZ";
    wantedBy = [ "default.target" ];
    serviceConfig = {
      ExecStart = "${airpodsd}/bin/airpodsd daemon %S/airpodsd/keystore";
      StateDirectory = "airpodsd";
      StateDirectoryMode = "0700";
      Restart = "on-failure";
      RestartSec = "5s";
    };
  };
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

  programs.gpu-screen-recorder.enable = true;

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
