{ config, ... }:

{
  nix-homebrew = {
    enable = true;
    user = config.system.primaryUser;
    autoMigrate = true;
    mutableTaps = true;
    enableRosetta = false;
  };

  homebrew = {
    enable = true;

    onActivation = {
      cleanup = "none";
      autoUpdate = false;
      upgrade = false;
    };

    taps = [
      "dr-kbadawi/ttntfs"
      "nohajc/anylinuxfs"
      "raine/claude-code-proxy"
    ];

    brews = [
      "media-control"
      "nohajc/anylinuxfs/anylinuxfs"
      "raine/claude-code-proxy/claude-code-proxy"
      "thefuck"
      "xcode-build-server"
    ];

    casks = [
      "android-platform-tools" # Supplies etc1tool, hprof-conv, make_f2fs_casefold and mke2fs.
      "chromium"
      "easy-move+resize"
      "gstreamer-runtime"
      "helium-browser"
      "karabiner-elements" # The installed 17.x release uses the newer launchd services.
      "macfuse"
      "plugdata"
      "rustdesk"
      "steam"
      "tailscale-app"
      "dr-kbadawi/ttntfs/ttntfs"
      "xampp"
      "zen"

      # OBS needs its existing DistroAV and NDI plugin stack.
      "obs"
      "distroav"
      "libndi"
    ];

    masApps = {
      "Xcode" = 497799835;
      "Telegram" = 747648890; # Native macOS client with its own data.
      "Happ" = 6504287215;
      "RabbitHole" = 6683309629;
      # djay Pro has an on-disk receipt but mas does not recognize this copy.
      "uBlock Origin Lite" = 6745342698;
    };
  };
}
