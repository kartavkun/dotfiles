{ pkgs, ... }:

let
  sbarLua = pkgs.callPackage ../packages/sbarlua.nix { };
in
{
  services.yabai = {
    enable = true;
    enableScriptingAddition = true;
  };
  services.skhd.enable = true;
  services.sketchybar.enable = true;

  launchd.user.agents.sketchybar.serviceConfig.EnvironmentVariables.LUA_CPATH =
    "${sbarLua}/lib/lua/${pkgs.lua.luaversion}/?.so;;";

  environment.etc."paths.sketchybar".text = ''
    /run/current-system/sw/bin
    /opt/homebrew/bin
    /opt/homebrew/sbin
    /usr/bin
    /bin
    /usr/sbin
    /sbin
  '';
}
