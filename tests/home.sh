#!/usr/bin/env bash
set -euo pipefail

host=${1:-$(hostname -s)}
case "$host" in
  bashka|raptiloide) target="./nixos#nixosConfigurations.$host" ;;
  MacBookAir|MacBook-Air-kartavkun) target="./darwin#darwinConfigurations.$host" ;;
  *) echo "Unknown profile: $host" >&2; exit 1 ;;
esac

generation=$(nix build --no-link --print-out-paths --no-update-lock-file \
  "$target.config.home-manager.users.kartavkun.home.activationPackage")
files=$generation/home-files
export XDG_CONFIG_HOME="$files/.config"
for file in .zshenv .zprofile .zshrc; do
  zsh -n "$files/$file"
done
test -s "$XDG_CONFIG_HOME/kitty/kitty.conf"
test -s "$XDG_CONFIG_HOME/tmux/tmux.conf"

case "$host" in
  bashka|raptiloide)
    test -s "$XDG_CONFIG_HOME/hypr/hyprcfgs/hosts/$host.lua"
    test -s "$XDG_CONFIG_HOME/quickshell/Settings.js"
    test -e "$XDG_CONFIG_HOME/systemd/user/hyprland-session.target.wants/quickshell.service"
    Hyprland --verify-config -c "$XDG_CONFIG_HOME/hypr/hyprland.lua"
    ;;
  *)
    test -x "$XDG_CONFIG_HOME/sketchybar/sketchybarrc"
    test -s "$XDG_CONFIG_HOME/sketchybar/palette.lua"
    test -s "$XDG_CONFIG_HOME/skhd/skhdrc"
    ;;
esac
