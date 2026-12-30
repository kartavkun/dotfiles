{
  config,
  lib,
  pkgs,
  ...
}:

let
  originalProfile = builtins.readFile (
    "${pkgs.pipewire}/share/alsa-card-profile/mixer/paths/analog-input-linein.conf"
  );

  captureOld = ''
    [Element Capture]
    switch = mute
    volume = merge
  '';

  lineBoostOld = ''
    [Element Line Boost]
    required-any = any
    switch = mute
    volume = merge
  '';

  captureNew = ''
    [Element Capture]
    switch = mute
    volume = zero
  '';

  lineBoostNew = ''
    [Element Line Boost]
    required-any = any
    switch = mute
    volume = zero
  '';

  patchedProfile =
    builtins.replaceStrings [ captureOld lineBoostOld ] [ captureNew lineBoostNew ]
      originalProfile;

in
{
  assertions = [
    {
      assertion = lib.hasInfix captureOld originalProfile && lib.hasInfix lineBoostOld originalProfile;

      message = "ALC897 Line In ACP profile format changed. Review audio-fix.nix.";
    }
  ];

  environment.etc."alsa-card-profile/mixer/paths/analog-input-linein.conf".text = patchedProfile;
}
