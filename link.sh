#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

if ! command -v stow >/dev/null 2>&1; then
  echo "Install GNU Stow before linking dotfiles." >&2
  exit 1
fi

APPS=(nvim alacritty kitty opencode tmux zsh scripts)
case "$(uname -s)" in
  Linux) APPS+=(hypr waybar rofi systemd sunshine) ;;
  Darwin) APPS+=(sketchybar skhd yabai) ;;
  *) echo "Unsupported operating system." >&2; exit 1 ;;
esac

# Pass Stow options such as --simulate through to a single transaction.
stow --dir "$DOTFILES_DIR" --target "$HOME" --restow --verbose "$@" "${APPS[@]}"
