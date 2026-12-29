{
  config,
  lib,
  pkgs,
  osConfig,
  ...
}:
let
  inherit (pkgs.stdenv.hostPlatform) isDarwin isLinux;
in
{
  programs.zsh = {
    enable = true;
    package = null;
    dotDir = config.home.homeDirectory;
    oh-my-zsh = {
      enable = true;
      theme = "agnoster";
      plugins = [ "git" ];
    };
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    shellAliases = {
      lg = "lazygit";
      zsh-reload = "source ~/.zshrc";
      nv = "nvim";
      v = "nvim";
      clear = "clear && printf '\\e[3J'";
      blogmount = "sshfs bot:/opt/hugo/blog/ ~/blog/ -o reconnect,ServerAliveInterval=15";
      fartfetch = "fastfetch";
    }
    // lib.optionalAttrs isLinux {
      nrs = ''sudo nixos-rebuild switch --flake "$HOME/.dotfiles/nixos#${osConfig.networking.hostName}"'';
      nix-edit = "nvim ~/.dotfiles/nixos/";
      delgens = "sudo nix-env --profile /nix/var/nix/profiles/system --delete-generations old && sudo /nix/var/nix/profiles/system/bin/switch-to-configuration boot";
      zapret-config = "$HOME/zapret-configs/install.sh";
      zapret-utils = "$HOME/zapret-configs/utils-zapret.sh";
    }
    // lib.optionalAttrs (isLinux && osConfig.networking.hostName == "raptiloide") {
      reboot-macos = "sudo asahi-bless --next --set-boot-macos --yes && sudo systemctl reboot";
    }
    // lib.optionalAttrs isDarwin {
      nix-edit = "nvim ~/.dotfiles/darwin/";
      delgens = "sudo nix-env --profile /nix/var/nix/profiles/system --delete-generations old && sudo nix-collect-garbage";
      sleepon = "sudo pmset -a disablesleep 0";
      sleepoff = "sudo pmset -a disablesleep 1";
    };

    envExtra = lib.optionalString isDarwin ''
      # Keep the system profile ahead of Homebrew and one-off local installs.
      _dotfiles_darwin_path() {
        typeset -gU path
        path=(
          "/etc/profiles/per-user/$USER/bin"
          /run/current-system/sw/bin
          /nix/var/nix/profiles/default/bin
          ''${path:#$HOME/.local/share/bob/nvim-bin}
          /opt/homebrew/bin /opt/homebrew/sbin
          "$HOME/.cargo/bin" "$HOME/.local/bin"
        )
      }

      _dotfiles_darwin_path
    '';
    initContent = ''
      export TERM=xterm-256color
      sitecodex() {
          if ! curl -fsS --max-time 3 \
              http://127.0.0.1:14500/healthz > /dev/null 2>&1; then

              ssh -fNT \
                  -o ExitOnForwardFailure=yes \
                  -o ServerAliveInterval=30 \
                  -o ServerAliveCountMax=3 \
                  -L 127.0.0.1:14500:127.0.0.1:4500 \
                  site || return 1
          fi

          CODEX_REMOTE_TOKEN="$(cat ~/.codex/app-server-token)" \
              codex --remote ws://127.0.0.1:14500 \
              --remote-auth-token-env CODEX_REMOTE_TOKEN "$@"
      }
    ''
    + lib.optionalString isLinux ''
      export PATH="$HOME/.cargo/bin:$HOME/.local/bin:$PATH"
      export TOSU_OSU_PATH="/mnt/Games/osu!"
    ''
    + lib.optionalString isDarwin ''
      _dotfiles_darwin_path
      if (( $+commands[thefuck] )); then eval "$(thefuck --alias)"; fi
      drs() {
        local host
        host="$(/usr/sbin/scutil --get LocalHostName)" || return
        sudo /run/current-system/sw/bin/darwin-rebuild switch \
          --flake "$HOME/.dotfiles/darwin#$host" "$@"
      }
      reboot-nixos() {
        local device="''${1:-''${ASAHI_BOOT_DEVICE:-/dev/disk2s2}}"
        local volume

        volume="$(/usr/sbin/diskutil info "$device" | /usr/bin/awk -F: '/Mount Point:/ {sub(/^[[:space:]]+/, "", $2); print $2}')" || return 1
        if [[ -z "$volume" || "$volume" == "Not mounted" ]]; then
          /usr/sbin/diskutil mount "$device" || return 1
          volume="$(/usr/sbin/diskutil info "$device" | /usr/bin/awk -F: '/Mount Point:/ {sub(/^[[:space:]]+/, "", $2); print $2}')" || return 1
        fi
        if [[ -z "$volume" || ! -d "$volume" ]]; then
          print -u2 "Could not find the mount point for $device"
          return 1
        fi

        sudo /usr/sbin/bless --mount "$volume" --setBoot --nextonly && sudo /sbin/reboot
      }
    '';
  };
}
