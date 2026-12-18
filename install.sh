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
      nemo nemo-fileroller telegram-desktop dunst nerd-fonts nwg-look \
      pavucontrol pamixer playerctl python-gobject kvantum hyprpolkitagent \
      lua-language-server pyright pylint stylua marksman rust-analyzer rust \
      stow tree uv ollama ffmpeg fzf ripgrep fd thefuck \
      lazygit opencode wget curl zsh paru

  paru -S --needed hyprscreenshot-git

  install_omz
}

mac_install(){
  # install brew
  if ! command -v brew &>/dev/null; then
    echo "🍺 Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  fi

  BREW_PACKAGES=(
    neovim tmux kitty lazygit keycastr transmission uv ollama ffmpeg luarocks tree
    opencode libpcap go stow node yarn lua-language-server pyright pylint 
    swiftformat swiftlint mermaid-cli yabai skhd sketchybar marksman lua 
    switchaudio-osx obs chromium zen spotify steam discord obsidian 
    rustdesk distroav font-sketchybar-app-font font-maple-mono-nf 
    font-dejavu-sans-mono-nerd-font font-jetbrains-mono-nerd-font fastfetch codex
  )

  echo "💻 Installing brew packages..."
  brew install "${BREW_PACKAGES[@]}" # Brew сам пропустит установленные

  install_omz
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
