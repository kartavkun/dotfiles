{ pkgs, ... }:

{
  boot.kernelPatches = [
    {
      name = "MacBook Air M1 custom keyboard";
      patch = ./macbook-air-m1-keyboard.patch;
    }
  ];

  boot.initrd.availableKernelModules = [ "hid_apple" ];

  environment.systemPackages = [
    pkgs.evtest
    pkgs.playerctl
  ];
}
