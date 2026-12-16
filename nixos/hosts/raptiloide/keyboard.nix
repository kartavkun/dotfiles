{ config, pkgs, ... }:

let
  inherit (config.boot.kernelPackages) kernel kernelModuleMakeFlags;
  kernelBuild = "${kernel.dev}/lib/modules/${kernel.modDirVersion}/build";
  keyboardPatch = pkgs.writeText "macbook-air-m1-keyboard.patch" (
    builtins.readFile ./macbook-air-m1-keyboard.patch
  );

  hidApple = kernel.stdenv.mkDerivation {
    pname = "macbook-air-m1-hid-apple";
    inherit (kernel) version;

    nativeBuildInputs = kernel.moduleBuildDependencies;

    unpackPhase = ''
      runHook preUnpack
      mkdir -p source/drivers/hid
      cp ${kernel.src}/drivers/hid/{hid-apple.c,hid-ids.h} source/drivers/hid/
      chmod u+w source/drivers/hid/{hid-apple.c,hid-ids.h}
      sourceRoot=source
      runHook postUnpack
    '';

    patches = [ keyboardPatch ];

    postPatch = ''
      printf 'obj-m := hid-apple.o\n' > drivers/hid/Makefile
    '';

    makeFlags = kernelModuleMakeFlags ++ [
      "-C"
      kernelBuild
      "M=$(PWD)/drivers/hid"
      "INSTALL_MOD_PATH=${placeholder "out"}"
      "INSTALL_MOD_DIR=updates"
    ];

    buildTargets = [ "modules" ];
    installTargets = [ "modules_install" ];
  };
in
{
  boot.extraModulePackages = [ hidApple ];
  boot.initrd.availableKernelModules = [ "hid_apple" ];

  # The existing Hyprland media bindings call playerctl.
  environment.systemPackages = [ pkgs.evtest pkgs.playerctl ];
}
