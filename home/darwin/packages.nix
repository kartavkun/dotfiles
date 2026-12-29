{
  lib,
  pkgs,
  fallbackPkgs,
  ...
}:

let
  mermaidCli = pkgs.symlinkJoin {
    name = "mermaid-cli";
    paths = [ pkgs.mermaid-cli ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram "$out/bin/mmdc" \
        --set-default PUPPETEER_EXECUTABLE_PATH '/Applications/Chromium.app/Contents/MacOS/Chromium'
    '';
  };
in
{
  home.packages = with pkgs; [
    # Core utilities
    btop
    git-credential-manager
    git-filter-repo
    sshs
    zellij

    # Development
    cmake
    cocoapods
    deno
    lazysql
    luaPackages.luacheck
    lua
    luarocks
    nodejs_26
    python312
    (lib.lowPrio python315)
    python3Packages.pylint
    ruby_4_0
    swiftlint
    tree-sitter
    uv
    yarn

    # Containers
    # shortcut: gfxstream fails on Darwin, use pkgs.colima again once it builds.
    fallbackPkgs.colima
    docker-client
    docker-buildx
    docker-compose
    docker-credential-helpers
    lima

    # Networking
    cloudflared
    dnsmasq
    mihomo
    openssl_4_1
    sshfs-fuse
    tor
    torsocks

    # Multimedia
    ffmpeg
    imagemagick
    llama-cpp
    mermaidCli
    pandoc
    whisper-cpp
    yt-dlp
    transmission_4

    # Hardware and mobile devices
    android-tools
    libimobiledevice
    libpcap
    switchaudio-osx
    smartmontools
  ];
}
