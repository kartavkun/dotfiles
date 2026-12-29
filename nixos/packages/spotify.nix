{
  lib,
  stdenvNoCC,
  writeShellScriptBin,
  makeDesktopItem,
  chromium,
}:

let
  spotifyChromium = chromium.override { enableWideVine = true; };

  # Chromium's app-mode Wayland app_id for --app=https://open.spotify.com.
  appId = "chrome-open.spotify.com__-Default";

  wrapper = writeShellScriptBin "spotify" ''
    export CHROME_DESKTOP=spotify.desktop
    exec ${spotifyChromium}/bin/chromium \
      --app=https://open.spotify.com \
      --user-data-dir="''${XDG_DATA_HOME:-$HOME/.local/share}/spotify" \
      --class=${lib.escapeShellArg appId} \
      --ozone-platform-hint=auto \
      --no-first-run \
      --no-default-browser-check \
      "$@"
  '';

  desktopItem = makeDesktopItem {
    name = "spotify";
    desktopName = "Spotify";
    genericName = "Music Streaming";
    comment = "Spotify Web Player";
    exec = "spotify";
    icon = "spotify";
    terminal = false;
    categories = [
      "AudioVideo"
      "Audio"
      "Player"
    ];
    keywords = [
      "Music"
      "Streaming"
      "Audio"
    ];
    startupWMClass = appId;
    startupNotify = true;
  };
in
stdenvNoCC.mkDerivation {
  pname = "spotify";
  version = "0.1.0";

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 ${wrapper}/bin/spotify $out/bin/spotify
    install -Dm644 ${desktopItem}/share/applications/spotify.desktop $out/share/applications/spotify.desktop
    install -Dm644 ${./spotify.svg} $out/share/icons/hicolor/scalable/apps/spotify.svg

    runHook postInstall
  '';

  meta = {
    description = "Spotify Web Player in a dedicated Chromium app window";
    license = lib.licenses.unfree;
    platforms = lib.platforms.linux;
    mainProgram = "spotify";
  };
}
