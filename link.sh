#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

if ! command -v stow >/dev/null 2>&1; then
  echo "Install GNU Stow before linking dotfiles." >&2
  exit 1
fi

APPS=(nvim alacritty kitty opencode tmux zsh scripts)
OS="$(uname -s)"
case "$OS" in
  Linux) APPS+=(hypr quickshell waybar rofi) ;;
  Darwin) APPS+=(sketchybar skhd yabai) ;;
  *) echo "Unsupported operating system." >&2; exit 1 ;;
esac

STOW_OPTIONS=(--dir "$DOTFILES_DIR" --target "$HOME" --restow --verbose)
stow "${STOW_OPTIONS[@]}" "$@" "${APPS[@]}"

if [[ "$OS" == Linux ]]; then
  # Leave room for local Sunshine state and generated systemd units.
  stow "${STOW_OPTIONS[@]}" --no-folding "$@" sunshine systemd
fi
