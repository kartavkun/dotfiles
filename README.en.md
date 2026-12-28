# dotfiles

[Русский](README.md) · **English** · [Setup](#setup)

One desktop, one M1 MacBook Air, three systems. Both NixOS machines run Hyprland with my own Quickshell setup. On macOS I use yabai, skhd and SketchyBar. Kitty, Zsh, tmux and Neovim are common to all three.

![The bashka desktop running Hyprland and Quickshell with a Kitty terminal open](screenshots/bashka.png)

| Profile | System | Highlights |
|---|---|---|
| [`bashka`](nixos/hosts/bashka) | NixOS · `x86_64-linux` | Zen kernel, two monitors |
| [`raptiloide`](nixos/hosts/raptiloide) | [NixOS on MacBook](nixos.png) · `aarch64-linux` | Asahi Linux, [keyboard patch](nixos/hosts/raptiloide/macbook-air-m1-keyboard.patch), trackpad gestures |
| [`MacBookAir`](darwin/hosts/MacBookAir) | [macOS](macos-demo.png) · `aarch64-darwin` | nix-darwin, nix-homebrew and App Store apps |

## Hyprland + Quickshell

Press `Super+R` or `Alt+Space` to open the [launcher](screenshots/launcher.png). Try `1920/3` for a quick calculation or `100 USD` for currency conversion. Press a mode's shortcut again to return to general search.

| `Alt+1` Apps | `Alt+2` Files | `Alt+3` Clipboard |
|:---:|:---:|:---:|
| ![Application launcher](screenshots/apps.png) | ![File and folder search](screenshots/files.png) | ![Clipboard history with thumbnails](screenshots/clipboard.png) |

[Quickshell](quickshell/.config/quickshell) shows Codex and Claude usage limits, a calendar and [notifications](screenshots/notification.png). Sign in to each CLI to see its limits.

<p align="center">
  <img src="screenshots/codex.png" width="36%" alt="Remaining five-hour and weekly Codex allowances">
  <img src="screenshots/claude.png" width="36%" alt="Claude usage limits and reset times">
  <img src="screenshots/calendar.png" width="24%" alt="Calendar in the Quickshell bar">
</p>

The [theme](scripts/.config/scripts/rice-theme.sh) switches to Monokai Pro Light Sun at 07:00 and Monokai Classic at 19:00 local time.

- `Super+Enter` opens Kitty, `Super+F` opens Zen and `Super+T` opens Nemo.
- `Alt+Shift+1/2/3` captures a monitor, a region or the active window.
- `Super+I` toggles a [virtual iPad display](scripts/.local/bin/toggle-ipad) for Sunshine and Moonlight.

[All Hyprland shortcuts](hypr/.config/hypr/hyprcfgs/keybinds.lua) · [Monitor layouts](hypr/.config/hypr/hyprcfgs/hosts) · [macOS shortcuts](skhd/.config/skhd/skhdrc)

## macOS

![macOS desktop with yabai, skhd and SketchyBar](macos-demo.png)

## Setup

You’ll need Git and either NixOS with `nix-command` and `flakes` enabled or macOS with Nix. On macOS, install the Xcode Command Line Tools (`xcode-select --install`) and sign in to the App Store first.

```sh
git clone https://github.com/kartavkun/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
```

Follow the section for your system, then link the user configuration.

### [NixOS](nixos/flake.nix)

Replace `hardware-configuration.nix` in the chosen [host directory](nixos/hosts) with your own file from `/etc/nixos`. Check the bootloader, `system.stateVersion` and the [extra mounts](nixos/hosts/bashka/filesystems.nix) on `bashka`. Replace `kartavkun` in the user account, [Nixcord](nixos/modules/desktop.nix) and [FlClashX](nixos/modules/flclashx.nix) settings, and update the [Git identity](nixos/configuration.nix).

`raptiloide` needs an Asahi boot partition with vendor firmware. At startup, [remember-boot-os](nixos/hosts/raptiloide/remember-boot-os.nix) sets `UEFI boot` as the default boot volume. The [keyboard patch](nixos/hosts/raptiloide/keyboard.nix) maps left Option to Super, both Command keys to Alt and Fn to a second Ctrl.

Both hosts start Sunshine on Hyprland login and [open streaming ports](nixos/modules/sunshine.nix).

Use `host=bashka` on the desktop or `host=raptiloide` on the MacBook.

```sh
host=bashka
flake="path:$HOME/.dotfiles/nixos#$host"
nixos-rebuild build --no-link --flake "$flake" &&
  sudo nixos-rebuild switch --flake "$flake"
```

### [macOS](darwin/flake.nix)

Set [`system.primaryUser`](darwin/hosts/MacBookAir/default.nix) to your account name and review the [app list](darwin/modules/homebrew.nix). For the first activation, use the copy of `darwin-rebuild` in the system you just built.

```sh
flake="path:$HOME/.dotfiles/darwin"
system=$(nix --extra-experimental-features 'nix-command flakes' build \
  --no-link --print-out-paths "$flake#darwinConfigurations.MacBookAir.system") &&
  sudo "$system/sw/bin/darwin-rebuild" switch --flake "$flake#MacBookAir"
```

On macOS, install Oh My Zsh and the plugins listed in [`.zshrc`](zsh/.zshrc) separately if you want the prompt and suggestions.

### User configuration

Both flakes install GNU Stow. Run [`./link.sh --simulate`](link.sh) from the repository root without `sudo`. Back up any conflicting files and move them out of the way. On Linux, the [theme script](scripts/.config/scripts/rice-theme.sh) also overwrites GTK and Qt settings at login.

Run `./link.sh`, then log out and back in. For future rebuilds, use the [Zsh shortcuts](zsh/.zshaliases). On NixOS, `nrs` uses `hostname -s`. On macOS, `drs` uses `scutil --get LocalHostName` (`MacBookAir` or `MacBook-Air-kartavkun`).
