{ lib, pkgs, ... }:
let
  keyboardLayout = pkgs.tmuxPlugins.mkTmuxPlugin {
    pluginName = "keyboard-layout";
    version = "unstable-2021-12-07";
    src = pkgs.fetchFromGitHub {
      owner = "imomaliev";
      repo = "tmux-keyboard-layout";
      rev = "f1f0507333c163b6bf1cadab8edb36497c8f7361";
      hash = "sha256-jF/NAfl4he0Smgp+GlQtWmh8lmdoxrE8N6Ke0lHxgKw=";
    };
  };
in
{
  programs.tmux = {
    enable = true;
    mouse = true;
    prefix = "C-a";
    baseIndex = 1;
    keyMode = "vi";
    customPaneNavigationAndResize = false;
    plugins = lib.optional pkgs.stdenv.hostPlatform.isDarwin {
      plugin = keyboardLayout;
      extraConfig = ''set -g status-left "#S, #{keyboard_layout}"'';
    };
    extraConfig =
      lib.optionalString pkgs.stdenv.hostPlatform.isLinux ''
        set -g status-left "#S, #(hyprctl -j devices | jq -r '.keyboards[] | select(.main) | .active_keymap')"
      ''
      + ''
        # Use the bundled menu without letting which-key write into the Nix store.
        source-file ${pkgs.tmuxPlugins.tmux-which-key}/share/tmux-plugins/tmux-which-key/plugin/init.example.tmux
        set -a terminal-features "xterm-kitty:cstyle"
        set -g renumber-windows on
        set -g status-position top
        set -g status-justify absolute-centre
        set -g status-style "bg=default"
        set -g window-status-current-style "fg=black bg=white"
        set -g status-interval 5
        set -g status-right ""
        set -g allow-passthrough on
        set -g allow-rename off

        bind r source-file "~/.config/tmux/tmux.conf" \; display "Config reloaded!"
        bind b set -g status
        bind-key -n M-BSpace send-keys C-w
        bind f run "tmux neww ~/.config/scripts/tmux-session-dispensary.sh"
        bind t run "tmux neww ~/.config/scripts/time.sh"
        bind e run "~/.config/scripts/tmux-session-dispensary.sh ~/education/3rd_grade/2_semester"
        bind D run "~/.config/scripts/tmux-session-dispensary.sh ~/.dotfiles/config"
        bind H run "~/.config/scripts/tmux-session-dispensary.sh ~"
        bind G neww -n "git" -S lazygit
        ${lib.concatMapStringsSep "\n" (i: "bind -n C-${toString i} select-window -t ${toString i}") (
          lib.range 1 9
        )}
        bind -n C-S-h resize-pane -L 5
        bind -n C-S-l resize-pane -R 5
        bind -n C-S-k resize-pane -U 3
        bind -n C-S-j resize-pane -D 3
        bind h split-window -v
        bind v split-window -h
        bind -n C-Enter new-window
        bind -n C-q kill-window
        bind d detach
      '';
  };
}
