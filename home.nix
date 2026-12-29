{
  config,
  lib,
  pkgs,
  ...
}:

let
  inherit (pkgs.stdenv.hostPlatform) isLinux isDarwin;
  inherit (config.lib.file) mkOutOfStoreSymlink;
  dotfiles = "${config.home.homeDirectory}/.dotfiles";
in
{
  home.stateVersion = "27.05";

  home.file = {
    ".zshrc".source = ./zsh/.zshrc;
    ".zshaliases".source = ./zsh/.zshaliases;
  }
  // lib.optionalAttrs isLinux {
    ".local/bin/hypr-monitor-mode".source = ./scripts/.local/bin/hypr-monitor-mode;
    ".local/bin/toggle-ipad".source = ./scripts/.local/bin/toggle-ipad;
  }
  // lib.optionalAttrs isDarwin {
    ".zshenv".source = ./zsh-darwin/.zshenv;
  };

  xdg.configFile = {
    kitty = {
      source = ./kitty/.config/kitty;
      recursive = true;
    };
    scripts.source = ./scripts/.config/scripts;
    tmux.source = ./tmux/.config/tmux;
    # vim.pack updates nvim-pack-lock.json in the config directory.
    nvim.source = mkOutOfStoreSymlink "${dotfiles}/nvim/.config/nvim";
  }
  // lib.optionalAttrs isLinux {
    hypr.source = ./hypr/.config/hypr;
    quickshell.source = ./quickshell/.config/quickshell;
    # Sunshine writes settings from its web UI and keeps credentials alongside them.
    "sunshine/sunshine.conf".source =
      mkOutOfStoreSymlink "${dotfiles}/sunshine/.config/sunshine/sunshine.conf";
    systemd = {
      source = ./systemd/.config/systemd;
      recursive = true;
    };
  }
  // lib.optionalAttrs isDarwin {
    sketchybar.source = ./sketchybar/.config/sketchybar;
    skhd.source = ./skhd/.config/skhd;
    yabai.source = ./yabai/.config/yabai;
  };
}
