# My dotfiles

Configurations for Arch Linux, NixOS, and macOS. [Русская версия](README.md)

## Screenshots

### Arch Linux

![Arch Linux desktop](linux.png)

### macOS

![macOS desktop](macos-demo.png)

### NixOS on MacBook Air

![NixOS desktop](nixos.png)

## Installation

Run the installer:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/kartavkun/dotfiles/main/install.sh)
```

To link configurations from an existing checkout, run `./link.sh --simulate`, then `./link.sh`. Stow will report conflicts with existing files.

On NixOS, the system configuration lives in `nixos/`. Build and activate the `raptiloide` host with:

```bash
nixos-rebuild build --flake "path:$HOME/.dotfiles/nixos#raptiloide"
sudo nixos-rebuild switch --flake "path:$HOME/.dotfiles/nixos#raptiloide"
```

## Main Hyprland shortcuts

`Super` is the Windows key. These bindings are for Linux/Hyprland; macOS configurations are separate.

| Shortcut | Action |
|---|---|
| `Super+Return` | Open terminal |
| `Super+Q` | Close window |
| `Alt+Space` | Open application menu |
| `Super+Shift+R` | Open application launcher |
| `Super+Shift+L` | Open power menu |
| `Super+F` / `Super+T` | Open browser / file manager |
| `Super+A` / `Super+Shift+A` | Show / clear clipboard history |
| `Super+V` | Toggle floating window mode |
| `Super+M` | Toggle fullscreen |
| `Super+H/J/K/L` | Focus left / right / up / down |
| `Super+1…0` | Switch to workspace 1…10 |
| `Super+Shift+1…0` | Move window to workspace 1…10 |
| `Super+Tab` / `Super+Shift+Tab` | Switch to next / previous workspace |
| `Super+S` / `Super+Shift+S` | Show special workspace / move window there |
| `Super+I` | Toggle the virtual iPad display |
| `Alt+Shift+1/2/3` | Screenshot output / region / window |

See [`keybinds.lua`](hypr/.config/hypr/hyprcfgs/keybinds.lua) for the full configuration.
