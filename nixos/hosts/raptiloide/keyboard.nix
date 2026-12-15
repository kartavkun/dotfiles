{ config, pkgs, ... }:

let
  inherit (config.boot.kernelPackages) kernel kernelModuleMakeFlags;
  kernelBuild = "${kernel.dev}/lib/modules/${kernel.modDirVersion}/build";

  keyboardPatch = pkgs.writeText "macbook-air-m1-keyboard.patch" ''
    --- a/drivers/hid/hid-apple.c
    +++ b/drivers/hid/hid-apple.c
    @@ -124,6 +124,7 @@
     	unsigned long quirks;
     	unsigned int fn_on;
     	unsigned int fn_found;
    +	unsigned int macbook_air_ctrl_keys;
     	DECLARE_BITMAP(pressed_numlock, KEY_CNT);
     	struct timer_list battery_timer;
     	struct apple_sc_backlight *backlight;
    @@ -448,10 +449,16 @@
     	struct apple_sc *asc = hid_get_drvdata(hid);
     	const struct apple_key_translation *trans, *table;
     	bool do_translate;
    +	const bool macbook_air = hid->bus == BUS_SPI &&
    +				 hid->vendor == SPI_VENDOR_ID_APPLE &&
    +				 hid->product == SPI_DEVICE_ID_APPLE_MACBOOK_AIR_2020 &&
    +				 hid->type == HID_TYPE_SPI_KEYBOARD;
     	u16 code = usage->code;
     	unsigned int real_fnmode;
     
    -	if (fnmode == 3) {
    +	if (macbook_air) {
    +		real_fnmode = 1;
    +	} else if (fnmode == 3) {
     		if (asc->quirks & APPLE_DISABLE_FKEYS)
     			real_fnmode = 4;
     		else if (asc->quirks & APPLE_IS_NON_APPLE)
    @@ -464,7 +471,38 @@
     		real_fnmode = fnmode;
     	}
     
    -	if (swap_fn_leftctrl) {
    +	if (macbook_air && usage->type == EV_KEY) {
    +		switch (code) {
    +		case KEY_FN:
    +		case KEY_LEFTCTRL: {
    +			unsigned int old = asc->macbook_air_ctrl_keys;
    +			unsigned int bit = code == KEY_FN ? BIT(0) : BIT(1);
    +
    +			/* Keep logical Ctrl held until both keys are up. */
    +			if (value)
    +				asc->macbook_air_ctrl_keys |= bit;
    +			else
    +				asc->macbook_air_ctrl_keys &= ~bit;
    +
    +			if (!!old != !!asc->macbook_air_ctrl_keys)
    +				input_event_with_scancode(input, EV_KEY, KEY_LEFTCTRL,
    +							  usage->hid, !!value);
    +			return 1;
    +		}
    +		case KEY_LEFTALT:
    +			code = KEY_LEFTMETA;
    +			break;
    +		case KEY_LEFTMETA:
    +			code = KEY_LEFTALT;
    +			break;
    +		case KEY_RIGHTMETA:
    +			code = KEY_RIGHTALT;
    +			break;
    +		case KEY_RIGHTALT:
    +			code = KEY_FN;
    +			break;
    +		}
    +	} else if (swap_fn_leftctrl) {
     		trans = apple_find_translation(swapped_fn_leftctrl_keys, code);
     
     		if (trans)
    @@ -479,7 +517,7 @@
     			code = trans->to;
     	}
     
    -	if (swap_opt_cmd) {
    +	if (!macbook_air && swap_opt_cmd) {
     		if (swap_opt_cmd == 2)
     			trans = apple_find_translation(swapped_option_cmd_left_keys, code);
     		else
    @@ -489,7 +527,7 @@
     			code = trans->to;
     	}
     
    -	if (swap_ctrl_cmd) {
    +	if (!macbook_air && swap_ctrl_cmd) {
     		trans = apple_find_translation(swapped_ctrl_cmd_keys, code);
     
     		if (trans)
    @@ -509,7 +547,7 @@
     				table = macbookpro_dedicated_esc_fn_keys;
     				break;
     			default:
    -				if (fnmode == FKEYS_IGNORE)
    +				if (!macbook_air && fnmode == FKEYS_IGNORE)
     					table = apple_fn_keys_minimal;
     				else
     					table = magic_keyboard_2021_and_2024_fn_keys;
  '';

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
