#!/usr/bin/env bash
set -euo pipefail

arch_install(){
  sudo pacman -S --needed git go base-devel
  sudo pacman-key --recv-key 3056513887B78AEB --keyserver keyserver.ubuntu.com
  sudo pacman-key --lsign-key 3056513887B78AEB
  sudo pacman -U --noconfirm 'https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-keyring.pkg.tar.zst'
  sudo pacman -U --noconfirm 'https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-mirrorlist.pkg.tar.zst'
  
  # Проверяем, нет ли уже записи о chaotic-aur
  if ! grep -q "\[chaotic-aur\]" /etc/pacman.conf; then
    echo -e "[chaotic-aur]\nInclude = /etc/pacman.d/chaotic-mirrorlist" | sudo tee -a /etc/pacman.conf
  fi

  sudo pacman -Syu --needed hyprlock hypridle hyprpaper quickshell waybar adw-gtk3 qt5ct qt6ct \
      xdg-desktop-portal-hyprland xdg-desktop-portal-gtk imv mpv cliphist \
      fastfetch neovim tmux kitty discord spotify sunshine zen-browser jq \
      nemo nemo-fileroller telegram-desktop libnotify nerd-fonts nwg-look \
      pavucontrol pamixer playerctl python-gobject kvantum hyprpolkitagent \
      lua-language-server pyright pylint stylua marksman rust-analyzer rust \
      stow tree uv ollama ffmpeg fzf ripgrep fd thefuck \
      lazygit opencode wget curl zsh paru

  paru -S --needed hyprscreenshot-git

  install_omz
}

mac_install(){
  local checkout="$HOME/.dotfiles"
  local nix_bin rebuild installer host flake system_output

  if [[ "$(uname -m)" != arm64 || "$(id -un)" != kartavkun ]]; then
    echo 'The macOS profile requires Apple Silicon and the kartavkun account.' >&2
    return 1
  fi

  if ! /usr/bin/xcode-select -p >/dev/null 2>&1; then
    /usr/bin/xcode-select --install
    echo 'Finish installing the Xcode Command Line Tools, then rerun this installer.' >&2
    return 1
  fi

  if [[ ! -d "$checkout" ]]; then
    git clone https://github.com/kartavkun/dotfiles "$checkout"
  fi
  if [[ ! -f "$checkout/darwin/flake.nix" ]]; then
    echo "Missing darwin/flake.nix in $checkout." >&2
    return 1
  fi

  if ! command -v nix >/dev/null 2>&1 && [[ ! -x /nix/var/nix/profiles/default/bin/nix ]]; then
    installer="$(mktemp -t dotfiles-nix)"
    if ! curl -fsSL https://nixos.org/nix/install -o "$installer" ||
       ! /bin/sh "$installer" --daemon; then
      rm -f -- "$installer"
      return 1
    fi
    rm -f -- "$installer"
  fi

  export PATH="/run/current-system/sw/bin:/nix/var/nix/profiles/default/bin:$PATH"
  nix_bin="$(command -v nix)"
  host="${DOTFILES_DARWIN_HOST:-$(/usr/sbin/scutil --get LocalHostName)}"
  case "$host" in
    MacBookAir|MacBook-Air-kartavkun) ;;
    *) host=MacBookAir ;;
  esac
  flake="path:$checkout/darwin"
  rebuild=/run/current-system/sw/bin/darwin-rebuild

  # The daemon only gets darwin/configuration.nix after the first switch.
  local cache_flags=(
    --option extra-substituters https://cache.numtide.com
    --option extra-trusted-public-keys niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=
  )
  if [[ ! -x "$rebuild" ]]; then
    system_output="$(sudo "$nix_bin" --extra-experimental-features 'nix-command flakes' build \
      "${cache_flags[@]}" \
      --no-link --print-out-paths --no-write-lock-file \
      "$flake#darwinConfigurations.$host.system")"
    rebuild="$system_output/sw/bin/darwin-rebuild"
  fi

  sudo "$rebuild" switch --flake "$flake#$host" --no-write-lock-file "${cache_flags[@]}"
  KEEP_ZSHRC=yes install_omz
}

install_omz(){
  if [[ ! -d ~/.oh-my-zsh ]]; then
    echo "Installer: Setting up Oh My Zsh..."
    # Флаг --unattended предотвращает запуск новой ZSH сессии и остановку скрипта
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
  fi

  # Клонируем плагины (с проверкой на существование папки)
  ZSH_CUSTOM=${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}
  mkdir -p "$ZSH_CUSTOM/plugins"
  
  if [[ ! -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]]; then
    git clone https://github.com/zsh-users/zsh-autosuggestions "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
  fi
  if [[ ! -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]]; then
    git clone https://github.com/zsh-users/zsh-syntax-highlighting "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
  fi
  if [[ ! -d "$ZSH_CUSTOM/plugins/fast-syntax-highlighting" ]]; then
    git clone https://github.com/zdharma-continuum/fast-syntax-highlighting.git "$ZSH_CUSTOM/plugins/fast-syntax-highlighting"
  fi
}

stow_link(){
  # Existing checkouts are updated explicitly with Git, preserving local work.
  if [ ! -d "$HOME/.dotfiles" ]; then
    git clone https://github.com/kartavkun/dotfiles "$HOME/.dotfiles"
  fi
  bash "$HOME/.dotfiles/link.sh"
}

OS="$(uname)"
case "$OS" in
  "Linux")
    . /etc/os-release
    case "$ID" in
      arch) arch_install ;;
      nixos) echo "Manage packages and services in configuration.nix; linking dotfiles only." ;;
      *) echo "Unsupported Linux distribution: $ID" >&2; exit 1 ;;
    esac
    ;;
  "Darwin") mac_install  ;;
  *) echo "Unknown OS"; exit 1 ;;
esac

stow_link
echo "✅ Setup complete!"
