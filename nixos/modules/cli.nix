{ pkgs, ... }:

{
  programs.direnv.enable = true;
  programs.zsh.ohMyZsh = {
    enable = true;
    plugins = [
      "git"
      "zsh-autosuggestions"
      "zsh-syntax-highlighting"
    ];
    theme = "agnoster";
  };

  environment.systemPackages = with pkgs; [
    clang
    codex
    fastfetch
    file
    fzf
    jq
    lazygit
    lua-language-server
    marksman
    neovim
    nixd
    nixfmt
    nodejs
    opencode
    pyright
    tmux
    vim
    wget
  ];
}
