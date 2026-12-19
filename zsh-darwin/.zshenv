# Keep the system profile ahead of Homebrew and one-off local installs.
_dotfiles_darwin_path() {
  typeset -gU path
  path=(
    /run/current-system/sw/bin
    /nix/var/nix/profiles/default/bin
    ${path:#$HOME/.local/share/bob/nvim-bin}
    /opt/homebrew/bin /opt/homebrew/sbin
    "$HOME/.cargo/bin" "$HOME/.local/bin"
  )
}

_dotfiles_darwin_path
