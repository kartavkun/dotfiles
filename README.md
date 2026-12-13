# My dotfiles for Arch Linux and MacOS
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

On NixOS, manage packages and services separately in `configuration.nix` and
use the same Stow packages. This repository currently records the Arch
desktop's monitor layout; an Asahi system configuration is not included yet.

## Linux desktop and iPad

The current Hyprland configuration is `hypr/.config/hypr/hyprland.lua`, split
into modules under `hyprcfgs/`. The older `.conf` files are retained during
the Lua migration. Monitor geometry is in `hyprcfgs/monitors.lua`.

`Super+I` runs `toggle-ipad` to create or remove a headless output named `ipad`.
The Sunshine configuration selects that output for streaming to Moonlight.
The virtual display is an additional workspace area and does not require a
physical video connector. Sunshine pairing and credentials are managed locally.
The helper is shared Linux functionality; capture and encoder support must be
checked on each machine, including the M1 MacBook Air running Asahi.

## Arch Linux
![alt](linux.png)

### Dependencies
- **WM:** Wayland Compositor[Hyprland](https://hyprland.org)
- **Bar:** [Waybar](https://github.com/Alexays/Waybar)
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
LAlt + Space - Open Application Launcher menu
SUPER + A - Open Clipboard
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
PrtSc - Screenshot whole screen
SUPER + PrtSc - Screenshot a window
Ctrl+PrtSc - Screenshot a region
```

<!-- ### Notes -->
<!-- - All shortcuts and bind you can change in `~/.config/hypr/hyprland.conf` -->
<!-- - All wallpapers located in `~/.config/hypr` -->
<!-- - If you haven't wallpaper applied, you need run these commands:  -->
<!-- ` -->
<!-- hyprctl monitors all -->
<!-- ` -->
<!-- Then you see your monitor, for example (DP-0, HDMI-A-0, etc.): -->
<!-- ` -->
<!-- Monitor [your monitor] (ID 0): -->
<!-- 	1920x1080@60.00000 at 0x0 -->
<!-- ` -->
<!-- After that change config file `~/.config/hypr/hyprpaper` -->
<!-- ` -->
<!-- wallpaper = [your monitor],/path/to/image.png -->
<!-- ` -->
