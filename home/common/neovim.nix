{
  config,
  pkgs,
  lib,
  ...
}:
{
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    sideloadInitLua = true;
  };

  # Keep formatters and language servers available from the shell too.
  home.packages =
    with pkgs;
    [
      lua-language-server
      marksman
      nixd
      nixfmt
      rust-analyzer
      pyright
      stylua
      python3Packages.black
    ]
    ++ lib.optional pkgs.stdenv.hostPlatform.isDarwin pkgs.swiftformat;

  # vim.pack updates its lock file alongside init.lua.
  xdg.configFile.nvim.source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.dotfiles/config/nvim";
}
