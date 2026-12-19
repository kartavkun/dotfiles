# My dotfiles for Arch Linux, NixOS and macOS
Dotfiles and a bash script for easier setup of my personal environment

## Configuration layout

Each application is a GNU Stow package. For example,
`nvim/.config/nvim` is linked to `~/.config/nvim`, and
`scripts/.local/bin/toggle-ipad` is linked to `~/.local/bin/toggle-ipad`.

Neovim uses one configuration with the built-in `vim.pack` manager and requires
Neovim 0.12 or newer. Plugin revisions are tracked in `nvim-pack-lock.json`.
Install Neovim and its external tools using the system package manager.

To link an existing checkout without installing packages:

```bash
./link.sh --simulate
./link.sh
```

Stow reports conflicts with existing files before linking. Back up existing
configuration directories and scripts before replacing them with repository
links. The installer uses the existing checkout as-is; update it explicitly
with Git when local changes have been saved.

## macOS на Apple Silicon

Профиль MacBook Air находится в `darwin/`. Он рассчитан на пользователя
`kartavkun`. Имена flake `MacBookAir` и `MacBook-Air-kartavkun` указывают
на один профиль. Узнать текущее имя можно командой `scutil --get LocalHostName`.

На чистой macOS установите Xcode Command Line Tools, войдите в Mac App Store
и запустите `bash install.sh` из репозитория или используйте команду ниже.
Скрипт использует существующую установку Nix, если она доступна. Для первого
запуска он собирает `darwin-rebuild` из закреплённого flake. nix-homebrew
настраивает Homebrew при активации. GNU Stow подключает пользовательские файлы.

```bash
nix build --no-link --dry-run "path:$HOME/.dotfiles/darwin#darwinConfigurations.MacBookAir.system"
nix build --no-link "path:$HOME/.dotfiles/darwin#darwinConfigurations.MacBookAir.system"
sudo /run/current-system/sw/bin/darwin-rebuild switch \
  --flake "path:$HOME/.dotfiles/darwin#$(scutil --get LocalHostName)"
```

В Zsh команда `drs` запускает ту же активацию. Модуль `cli.nix` задаёт CLI,
`desktop.nix` — приложения и шрифты, `homebrew.nix` — пакеты Homebrew и App
Store. Приложения Nix доступны в `/Applications/Nix Apps`. `mise` по-прежнему
подключает версии инструментов, указанные в проектах. Нативный Xcode
используется через `xcode-select` и `xcrun`.

Yabai, skhd и SketchyBar запускаются как сервисы nix-darwin и читают конфиги,
которые подключает Stow. При переходе с Homebrew остановите старые LaunchAgents
перед активацией и при необходимости подтвердите доступ в настройках macOS.
OBS, DistroAV и LibNDI остаются в Homebrew. Для SSHFS из Nix нужен macFUSE.
Файлы настроек можно предварительно проверить командой `./link.sh --simulate`.

## NixOS

Edit the flake under `~/.dotfiles/nixos` as your regular user. NixOS can use
this directory directly through `--flake`, so it needs no links in `/etc/nixos`.

- `nixos/flake.nix` pins external inputs and lists the available hosts.
- `nixos/configuration.nix` defines the shared base system.
- `nixos/hosts/raptiloide/` selects modules and contains the Asahi machine's
  hardware, keyboard, boot, and user settings.
- `nixos/hardware/apple-silicon-support/` contains the Asahi hardware modules.
- `nixos/modules/` contains CLI tools, the Hyprland desktop, FlClashX, Sunshine,
  and Zen Browser. Each host selects its modules in `imports`. To add an external flake,
  declare its input in `flake.nix` and use it from the relevant local module.

Build from the checkout, then activate the system and link the user dotfiles.
The `path:` prefix makes new local modules available before they are added to Git.

```bash
nixos-rebuild build --flake "path:$HOME/.dotfiles/nixos#raptiloide"
sudo nixos-rebuild switch --flake "path:$HOME/.dotfiles/nixos#raptiloide"
~/.dotfiles/link.sh --simulate
~/.dotfiles/link.sh
```

For a new NixOS machine, add its host directory and generated
`hardware-configuration.nix`, select the shared modules, then register the host
under `nixosConfigurations` in `flake.nix`.

## Quickshell bar

On Linux, `./link.sh` links the bar to `~/.config/quickshell`. The NixOS
desktop module installs Quickshell. Hyprland launches it on the next login. Run
`quickshell` from Hyprland to preview it in the current session after closing
any running Waybar instance.

The bar follows the desktop portal’s color scheme. It uses the same
Monokai Classic and Light Sun base colors as Kitty and Neovim. With the GTK
portal, run `dconf write /org/gnome/desktop/interface/color-scheme "'prefer-dark'"`
to preview dark mode or substitute `prefer-light` for light mode.

## Desktop appearance

On Hyprland, the user timer applies Monokai Pro Light Sun at 07:00 and
Monokai Classic at 19:00 in local time. The current mode is also applied on
login. GTK 3 uses adw-gtk3, GTK 4/libadwaita gets matching CSS colors, and
Qt Widgets use Fusion with Monokai palettes from qt5ct and qt6ct. The
script also publishes the mode through dconf for the desktop portal.

The `raptiloide` flake includes adw-gtk3, Quickshell, and the Qt integration.
After deploying it, rebuild and log back into Hyprland.
Run `~/.config/scripts/rice-theme.sh dark` or use
`light` to preview either mode. Use `auto` to reapply the current schedule.
Some applications need to be reopened to reload their toolkit palette.

## Linux desktop and iPad

Both Linux systems use `hypr/.config/hypr/hyprland.lua`. The shared modules
are in `hyprcfgs/`, and `hyprcfgs/monitors.lua` selects the hardware profile.
`raptiloide` uses the MacBook display, trackpad, and brightness keys. Arch
uses the desktop HDMI layout and mouse settings. Outputs without a specific
rule use their preferred mode and automatic placement.

Hyprland exports the display environment at login, and D-Bus starts the
packaged desktop portal services on demand. After updating on Arch, log back
into Hyprland before testing screen sharing.

`Super+I` runs `toggle-ipad` to create or remove a headless output named `ipad`.
Create the output before starting a Desktop stream in Moonlight on the iPad.
Sunshine selects `ipad` for capture. For the first connection, add the Linux
host in Moonlight and enter the pairing PIN in the Sunshine web UI on the host
at `https://localhost:47990`.

Stow links only `~/.config/sunshine/sunshine.conf`. The surrounding directory
holds machine-local credentials, pairing state, app entries, and logs.
The `raptiloide` flake opens the Sunshine streaming ports. On Arch with a
firewall enabled, allow those ports for clients on your local network.

## Arch Linux
![alt](linux.png)

## NixOS on MacBook Air
![NixOS Hyprland desktop](nixos.png)

### Dependencies
- **WM:** Wayland Compositor[Hyprland](https://hyprland.org)
- **Bar:** [Quickshell](https://quickshell.org)
- **Terminal:** [kitty](https://github.com/kovidgoyal/kitty)
- **Fonts:** [Nerd Fonts](https://github.com/ryanoasis/nerd-fonts)
- **Music Streaming Service:** [Spotify](https://spotify.com)
- **File manager:** [Nemo](https://github.com/linuxmint/nemo)
- **Video player:** [mpv](https://mpv.io)
- **Text Editor:** [Neovim](https://neovim.io)
- **Messengers:** [Telegram](https://desktop.telegram.org/) and [Discord](https://discord.com)

### Installation
Run this command:
```
bash <(curl -fsSL https://raw.githubusercontent.com/kartavkun/dotfiles/main/install.sh)
``` 

### Binds
`SUPER = Windows key`
- **Main binds:**
```
SUPER + Enter - Open Terminal
SUPER + Q - Close active program
SUPER + R - Open Application Launcher
SUPER + SHIFT + L - Open Power menu
LAlt + Space - Open the configured menu
SUPER + SHIFT+A - Clear Clipboard
SUPER + F - Open Browser
SUPER + T - Open file manager
SUPER + V - Make floating mode to active program (Like window)
SUPER + M - Fullscreen mode to active window
SUPER + Tab - Change workspace (1st to 2nd, 2nd to 3rd, etc.) with active program
SUPER + Shift+Tab - Change workspace (3rd to 2nd, 2nd to 1st, etc.) with active program
SUPER + Space - Change keyboard layout (Russian and English)
SUPER + I - Toggle the virtual iPad display
```

- **Screenshot binds:**
```
ALT + SHIFT + 1 - Screenshot whole screen
ALT + SHIFT + 2 - Screenshot a region
ALT + SHIFT + 3 - Screenshot a window
```
