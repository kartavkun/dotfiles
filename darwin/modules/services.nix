{ pkgs, ... }:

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
    config = {
      layout = "bsp";
      mouse_follows_focus = "on";
      focus_follows_mouse = "autoraise";
      mouse_modifier = "cmd";
      mouse_action1 = "move";
      mouse_action2 = "resize";
      top_padding = 50;
      bottom_padding = 8;
      left_padding = 8;
      right_padding = 8;
      window_gap = 8;
      window_shadow = "off";
    };
    extraConfig = ''
      sudo yabai --load-sa
      yabai -m signal --add event=dock_did_restart action="sudo yabai --load-sa"
      for event in space_changed display_changed; do
        yabai -m signal --add event="$event" action='yabai -m window --focus $(yabai -m query --windows --space | jq .[0].id)'
      done
    '';
  };
}
