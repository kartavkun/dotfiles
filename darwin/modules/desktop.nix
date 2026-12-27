{
  config,
  options,
  pkgs,
  inputs,
  fallbackPkgs,
  ...
}:

{
  programs.nixcord = {
    enable = true;
    user = config.system.primaryUser;

    discord.phoenix = {
      enable = true;
      clientMod = "sunbird";
      # Sunbird added set_app_icon where external-launcher.patch expects NOTIFICATION_HANDLER.
      sunbird.package = options.programs.nixcord.discord.phoenix.sunbird.package.default.overrideAttrs (
        old:
        pkgs.lib.optionalAttrs (old.version == "0.8.8-unstable-2026-12-27") {
          patchFlags = [
            "-p1"
            "--fuzz=1"
          ];
        }
      );
    };

    config.plugins.sunbird = {
      fakenitro.enable = true;
    };
  };

  environment.systemPackages = with pkgs; [
    alacritty
    kitty
    localsend
    moonlight-qt
    prismlauncher
    obsidian
    # shortcut: reuse the installed Spotify build until the version changes.
    fallbackPkgs.spotify
    utm
    transmission_4-mac
    keycastr
    keepingyouawake
    betterdisplay
    iloader
    tetrio-desktop
    inputs.llm-agents.packages.aarch64-darwin.chatgpt
  ];

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.dejavu-sans-mono
    maple-mono.NF
    sketchybar-app-font
  ];
}
