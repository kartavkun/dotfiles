{
  lib,
  pkgs,
  inputs,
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
  environment.systemPackages = with pkgs; [
    # Core utilities
    btop
    fastfetch
    fd
    fzf
    git
    git-credential-manager
    git-filter-repo
    jq
    lazygit
    ripgrep
    sshs
    stow
    tmux
    tree
    wget
    zellij
    mas

    # Development
    neovim
    cmake
    cocoapods
    deno
    lazysql
    luaPackages.luacheck
    lua
    lua-language-server
    luarocks
    marksman
    nixd
    nixfmt
    nodejs_26
    pyright
    python312
    (lib.lowPrio python315)
    python3Packages.black
    python3Packages.pylint
    rust-analyzer
    ruby_4_0
    stylua
    swiftformat
    swiftlint
    tree-sitter
    uv
    yarn

    # AI
    inputs.llm-agents.packages.aarch64-darwin.codex
    opencode
    claude-code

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
