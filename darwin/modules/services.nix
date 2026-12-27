{ pkgs, ... }:

let
  sbarLua = pkgs.callPackage ../packages/sbarlua.nix { };
in
{
  services.yabai = {
    enable = true;
    enableScriptingAddition = true;
    # macOS 27.3 drops window moves via WindowManager (asmvik/yabai#2853).
    package = pkgs.yabai.overrideAttrs (old: {
      patches = (old.patches or [ ]) ++ [
        (pkgs.fetchurl {
          url = "https://github.com/chixing/yabai/commit/e2949e7513c39a83962d67967db4cb90dbb72b81.patch";
          hash = "sha256-5Xk75tt9hMRzxmyqQPzThQ7/WlSpMTzgczH0BMqHkzk=";
        })
      ];
      # 7.1.25 predates the Golden Gate version helper.
      postPatch = (old.postPatch or "") + ''
        substituteInPlace src/space_manager.c \
          --replace-fail 'workspace_is_macos_goldengate()' \
            '([[NSProcessInfo processInfo] operatingSystemVersion].majorVersion == 27)'
      '';
    });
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
