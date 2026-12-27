{ pkgs, inputs, ... }:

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
    pyright
    tmux
    vim
    wget
    inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.opencode
    inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.codex
    inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.claude-code
  ];
}
