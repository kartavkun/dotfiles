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

[Quickshell](config/quickshell) shows Codex and Claude usage limits, a calendar and [notifications](screenshots/notification.png). Sign in to each CLI to see its limits.

<p align="center">
  <img src="screenshots/codex.png" width="36%" alt="Remaining five-hour and weekly Codex allowances">
  <img src="screenshots/claude.png" width="36%" alt="Claude usage limits and reset times">
  <img src="screenshots/calendar.png" width="24%" alt="Calendar in the Quickshell bar">
</p>

The [theme](scripts/rice-theme.sh) switches to Monokai Pro Light Sun at 07:00 and Monokai Classic at 19:00 local time.

- `Super+Enter` opens Kitty, `Super+F` opens Zen and `Super+T` opens Nemo.
- `Alt+Shift+1/2/3` captures a monitor, a region or the active window.
- `Super+I` toggles a [virtual iPad display](scripts/toggle-ipad) for Sunshine and Moonlight.

[All Hyprland shortcuts](config/hypr/keybinds.lua) · [Monitor layouts](config/hypr/hosts) · [macOS shortcuts](home/darwin/skhd.nix)

## macOS

![macOS desktop with yabai, skhd and SketchyBar](macos-demo.png)

## Setup

Already using Stow? Follow [the migration instructions](#migrating-from-stow) on the old branch first. For a fresh install, use a checkout containing this configuration.

You’ll need Git and either NixOS with `nix-command` and `flakes` enabled or macOS with Nix. On macOS, install the Xcode Command Line Tools (`xcode-select --install`) and sign in to the App Store first.

```sh
git clone https://github.com/kartavkun/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
```

[Home Manager](home/default.nix) applies the user configuration during the system switch. Keep the checkout at `~/.dotfiles`. Both flakes read files from the Git root, so use `git add` for new configuration files before rebuilding. A `path:` prefix would hide the shared `home/default.nix`.

### [NixOS](nixos/flake.nix)

Replace `hardware-configuration.nix` in the chosen [host directory](nixos/hosts) with your own file from `/etc/nixos`. Check the bootloader, `system.stateVersion` and the [extra mounts](nixos/hosts/bashka/filesystems.nix) on `bashka`. Replace `kartavkun` in the user account, [Home Manager](nixos/configuration.nix), [Nixcord](nixos/modules/desktop.nix) and [FlClashX](nixos/modules/flclashx.nix) settings, and update the [Git identity](home/common/git.nix).

`raptiloide` needs an Asahi boot partition with vendor firmware. At startup, [remember-boot-os](nixos/hosts/raptiloide/remember-boot-os.nix) sets `UEFI boot` as the default boot volume. The [keyboard patch](nixos/hosts/raptiloide/keyboard.nix) maps left Option to Super, both Command keys to Alt and Fn to a second Ctrl.

Both hosts start Sunshine on Hyprland login and [open streaming ports](nixos/modules/sunshine.nix).

Use `host=bashka` on the desktop or `host=raptiloide` on the MacBook.

```sh
host=bashka
flake="$HOME/.dotfiles/nixos#$host"
nixos-rebuild build --no-link --flake "$flake" &&
  sudo nixos-rebuild switch --flake "$flake"
```

### [macOS](darwin/flake.nix)

Set [`system.primaryUser`](darwin/hosts/MacBookAir/default.nix) to your account name and review the [app list](darwin/modules/homebrew.nix). For the first activation, use the copy of `darwin-rebuild` in the system you just built.

```sh
flake="$HOME/.dotfiles/darwin"
system=$(nix --extra-experimental-features 'nix-command flakes' build \
  --no-link --print-out-paths "$flake#darwinConfigurations.MacBookAir.system") &&
  sudo "$system/sw/bin/darwin-rebuild" switch --flake "$flake#MacBookAir"
```

### Migrating from Stow

Run this from `~/.dotfiles` **before switching branches**, while the old directories are present. Use Zsh or Bash and Stow from your current generation. Save changes and back up local files inside Stow directories, especially `~/.local/bin`, `~/.config/nvim` and `~/.config/sunshine`. Check that the local `home-manager` branch is available.

```sh
cd ~/.dotfiles
git status --short
git branch --list home-manager
apps=(nvim kitty tmux zsh scripts)
case "$(uname -s)" in
  Linux)  apps+=(hypr quickshell sunshine systemd) ;;
  Darwin) apps+=(zsh-darwin sketchybar skhd yabai) ;;
esac
stow --simulate --verbose --delete --no-folding -t "$HOME" "${apps[@]}"
```

If the link list is correct and your working tree is clean, unlink without `sudo`. Keep this shell open until installation finishes.

```sh
stow --delete --no-folding -t "$HOME" "${apps[@]}" &&
  git switch home-manager
```

Check for existing files at the new destinations, including `~/.zprofile`, `~/.zshenv` and `~/.config/git/config`. Save the originals and merge any settings you need into Nix. Follow the build and switch commands above for your system. To restore Stow before activation, return to your original branch and run `./link.sh`.

### User configuration

[Shared modules](home/common) manage the terminal, editor, Git and CLI. [Linux](home/linux) and [macOS](home/darwin) share a [color palette](home/theme.nix). Quickshell starts with Hyprland. Waybar is available on demand. Start `virtual-cables.service` manually since it changes audio routing.

To check your native profile without activation, run `bash tests/home.sh raptiloide`, `bash tests/home.sh bashka` or `bash tests/home.sh MacBookAir`. Log out and back in after installation. Apply changes with [`nrs` or `drs`](home/common/zsh.nix).

Neovim uses the [working tree](config/nvim) so `vim.pack` can update its lock file. Home Manager creates a missing `sunshine.conf` with `output_name = ipad`. Later edits and Sunshine data stay local. These files are outside generation rollbacks. The [theme script](scripts/rice-theme.sh) overwrites GTK and Qt settings on login and theme changes.
