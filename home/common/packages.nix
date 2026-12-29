{
  inputs,
  pkgs,
  lib,
  ...
}:
let
  agents = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  programs.fzf.enable = true;
  programs.direnv.enable = true;
  home.packages =
    with pkgs;
    [
      fastfetch
      fd
      lazygit
      ripgrep
      tree
      wget
      skim
      timewarrior
      hostess
      agents.codex
    ]
    ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
      clang
      file
      nodejs
      vim
      agents.opencode
      agents.claude-code
    ]
    ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
      opencode
      claude-code
    ];

  xdg.configFile.scripts.source = ../../scripts;
}
