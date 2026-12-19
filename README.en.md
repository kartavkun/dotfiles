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

## macOS on Apple Silicon

The MacBook Air profile lives in `darwin/` and uses the `kartavkun` account.
Both `MacBookAir` and `MacBook-Air-kartavkun` refer to the same flake configuration.

On a fresh Mac, install the Xcode Command Line Tools and sign into the Mac App
Store before running the installer. The script reuses Nix if it is present and
bootstraps nix-darwin from the locked flake. nix-homebrew configures Homebrew
during activation. GNU Stow links the user configuration.

```bash
nix build --no-link --dry-run "path:$HOME/.dotfiles/darwin#darwinConfigurations.MacBookAir.system"
nix build --no-link "path:$HOME/.dotfiles/darwin#darwinConfigurations.MacBookAir.system"
sudo /run/current-system/sw/bin/darwin-rebuild switch \
  --flake "path:$HOME/.dotfiles/darwin#$(scutil --get LocalHostName)"
```

The `drs` Zsh function runs the same activation. `cli.nix` lists command-line
tools, `desktop.nix` lists apps and fonts, and `homebrew.nix` lists the Homebrew
and App Store packages. Find Nix GUI apps in `/Applications/Nix Apps`.
`mise` still activates project-specific versions. Native Xcode remains
available through `xcode-select` and `xcrun`.

Yabai, skhd, and SketchyBar run as nix-darwin services and read the configurations
linked by Stow. When migrating from Homebrew, stop the old LaunchAgents before
activation and approve macOS permissions if prompted. OBS, DistroAV, and LibNDI
stay together in Homebrew. SSHFS from Nix uses the macFUSE driver.
Homebrew cleanup stays disabled during
migration while the GUI, Docker, VPN, and drivers are being tested.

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
