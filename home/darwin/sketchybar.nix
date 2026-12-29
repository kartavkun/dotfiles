{
  config,
  lib,
  pkgs,
  ...
}:
let
  # SketchyBar uses packed ARGB colors.
  themes = lib.mapAttrs (
    _: lib.mapAttrs (_: color: lib.generators.mkLuaInline ("0xff" + lib.removePrefix "#" color))
  ) (import ../theme.nix);
in
{
  programs.sketchybar = {
    enable = true;
    service.enable = true;
    configType = "lua";
    config = {
      source = ../../config/sketchybar;
      recursive = true;
    };
    luaPackage = pkgs.lua;
    sbarLuaPackage = pkgs.callPackage ../../darwin/packages/sbarlua.nix { };
  };
  xdg.configFile."sketchybar/palette.lua".text = "return ${lib.generators.toLua { } themes}\n";
  launchd.agents.sketchybar.config.EnvironmentVariables.PATH =
    "/etc/profiles/per-user/${config.home.username}/bin:/run/current-system/sw/bin:/opt/homebrew/bin:/opt/homebrew/sbin:/usr/bin:/bin:/usr/sbin:/sbin";
}
