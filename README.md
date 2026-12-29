# dotfiles

**Русский** · [English](README.en.md) · [Установка](#установка)

Один десктоп, один MacBook Air M1 и три системы. Под NixOS я использую Hyprland и свою оболочку на Quickshell, под macOS — yabai, skhd и SketchyBar. Везде работаю в Kitty, Zsh, tmux и Neovim.

![Десктоп bashka с Hyprland, Quickshell и открытым терминалом Kitty](screenshots/bashka.png)

| Профиль | Система | Особенности |
|---|---|---|
| [`bashka`](nixos/hosts/bashka) | NixOS · `x86_64-linux` | Ядро Zen, два монитора |
| [`raptiloide`](nixos/hosts/raptiloide) | [NixOS на MacBook](nixos.png) · `aarch64-linux` | Asahi Linux, [патч клавиатуры](nixos/hosts/raptiloide/macbook-air-m1-keyboard.patch), жесты трекпада |
| [`MacBookAir`](darwin/hosts/MacBookAir) | [macOS](macos-demo.png) · `aarch64-darwin` | nix-darwin, nix-homebrew и приложения из App Store |

## Hyprland + Quickshell

`Super+R` или `Alt+Space` открывает [поиск](screenshots/launcher.png). В общей строке можно посчитать `1920/3` или ввести `100 USD` для конвертации валют. Повторное нажатие клавиш выбранного режима возвращает общий поиск.

| `Alt+1` Приложения | `Alt+2` Файлы | `Alt+3` Буфер обмена |
|:---:|:---:|:---:|
| ![Запуск приложений](screenshots/apps.png) | ![Поиск файлов и папок](screenshots/files.png) | ![История буфера с миниатюрами](screenshots/clipboard.png) |

[Quickshell](quickshell/.config/quickshell) показывает лимиты Codex и Claude, календарь и [уведомления](screenshots/notification.png). Чтобы увидеть лимиты, войдите в Codex CLI и Claude Code.

<p align="center">
  <img src="screenshots/codex.png" width="36%" alt="Остаток лимитов Codex за пять часов и неделю">
  <img src="screenshots/claude.png" width="36%" alt="Лимиты Claude и время их сброса">
  <img src="screenshots/calendar.png" width="24%" alt="Календарь из панели Quickshell">
</p>

[Тема](scripts/.config/scripts/rice-theme.sh) меняется по местному времени. В 07:00 включается Monokai Pro Light Sun, в 19:00 — Monokai Classic.

- `Super+Enter` открывает Kitty, `Super+F` — Zen, `Super+T` — Nemo.
- `Alt+Shift+1/2/3` делает снимок монитора, области или активного окна.
- `Super+I` включает и выключает [виртуальный экран iPad](scripts/.local/bin/toggle-ipad) для Sunshine и Moonlight.

[Все сочетания Hyprland](hypr/.config/hypr/hyprcfgs/keybinds.lua) · [Раскладка мониторов](hypr/.config/hypr/hyprcfgs/hosts) · [Сочетания macOS](skhd/.config/skhd/skhdrc)

## macOS

![Рабочий стол macOS с yabai, skhd и SketchyBar](macos-demo.png)

## Установка

Понадобятся Git и уже установленная NixOS с включёнными `nix-command` и `flakes` либо macOS с Nix. На macOS сначала установите инструменты разработчика (`xcode-select --install`) и войдите в App Store.

```sh
git clone https://github.com/kartavkun/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
```

[Home Manager](home.nix) применяет пользовательские настройки при переключении системы. Оставьте репозиторий в `~/.dotfiles`. Оба flake читают файлы из корня Git, поэтому добавляйте новые конфиги через `git add` перед сборкой. Префикс `path:` скроет общий `home.nix`.

### [NixOS](nixos/flake.nix)

Перед сборкой замените `hardware-configuration.nix` в [профиле](nixos/hosts) своим файлом из `/etc/nixos`. Проверьте загрузчик, `system.stateVersion` и [дополнительные диски](nixos/hosts/bashka/filesystems.nix) у `bashka`. Замените `kartavkun` в настройках пользователя, [Home Manager](nixos/configuration.nix), [Nixcord](nixos/modules/desktop.nix) и [FlClashX](nixos/modules/flclashx.nix), а также [данные Git](nixos/configuration.nix).

Для `raptiloide` нужен загрузочный раздел Asahi с прошивкой. [Служба remember-boot-os](nixos/hosts/raptiloide/remember-boot-os.nix) при старте выбирает `UEFI boot` для последующих загрузок. [Патч](nixos/hosts/raptiloide/keyboard.nix) делает левый Option клавишей Super, обе Command — Alt, а Fn — вторым Ctrl.

Оба профиля запускают Sunshine при входе в Hyprland и [открывают порты для трансляции](nixos/modules/sunshine.nix).

Для десктопа оставьте `host=bashka`, для MacBook укажите `host=raptiloide`.

```sh
host=bashka
flake="$HOME/.dotfiles/nixos#$host"
nixos-rebuild build --no-link --flake "$flake"
```

При переходе со Stow [снимите старые ссылки](#переход-со-stow) после успешной сборки и до первого `switch`.

```sh
sudo nixos-rebuild switch --flake "$flake"
```

### [macOS](darwin/flake.nix)

Укажите свою учётную запись в [`system.primaryUser`](darwin/hosts/MacBookAir/default.nix) и проверьте [список приложений](darwin/modules/homebrew.nix). При первом запуске используйте `darwin-rebuild` из собранной системы.

```sh
flake="$HOME/.dotfiles/darwin"
system=$(nix --extra-experimental-features 'nix-command flakes' build \
  --no-link --print-out-paths "$flake#darwinConfigurations.MacBookAir.system")
```

При переходе со Stow [снимите старые ссылки](#переход-со-stow) после успешной сборки и до первого `switch`.

```sh
sudo "$system/sw/bin/darwin-rebuild" switch --flake "$flake#MacBookAir"
```

Если хотите такое же оформление терминала и подсказки, отдельно установите Oh My Zsh и плагины из [`.zshrc`](zsh/.zshrc).

### Переход со Stow

Выполните один раз из `~/.dotfiles` в Zsh или Bash без `sudo`. Проверьте список ссылок. Сохраните копии локальных файлов внутри каталогов Stow, особенно в `~/.local/bin`.

```sh
apps=(nvim kitty tmux zsh scripts)
case "$(uname -s)" in
  Linux)  apps+=(hypr quickshell sunshine systemd) ;;
  Darwin) apps+=(zsh-darwin sketchybar skhd yabai) ;;
esac
stow --simulate --verbose --delete --no-folding -t "$HOME" "${apps[@]}"
```

Если список верный, снимите ссылки и вернитесь к команде `switch` для своей системы.

```sh
stow --delete --no-folding -t "$HOME" "${apps[@]}"
```

### После установки

Войдите в систему заново. Правьте конфиги в репозитории и применяйте их через [`nrs` на NixOS или `drs` на macOS](zsh/.zshaliases). Neovim и `sunshine.conf` ссылаются прямо на рабочую копию, чтобы приложения могли их менять. Откат поколения не откатывает эти файлы.

Home Manager оставляет локальные данные Sunshine на месте. На Linux [скрипт темы](scripts/.config/scripts/rice-theme.sh) перезаписывает настройки GTK и Qt при входе.
