# Мои dotfiles

Конфигурации для Arch Linux, NixOS и macOS. [English version](README.en.md)

## Скриншоты

### Arch Linux

![Рабочий стол Arch Linux](linux.png)

### macOS

![Рабочий стол macOS](macos-demo.png)

### NixOS на MacBook Air

![Рабочий стол NixOS](nixos.png)

## Установка

Запустите установщик:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/kartavkun/dotfiles/main/install.sh)
```

Чтобы только связать конфигурации из уже клонированного репозитория, выполните `./link.sh --simulate`, затем `./link.sh`. Stow покажет конфликты с существующими файлами.

На NixOS конфигурация системы находится в `nixos/`. Для хоста `raptiloide` сборка и применение выглядят так:

```bash
nixos-rebuild build --flake "path:$HOME/.dotfiles/nixos#raptiloide"
sudo nixos-rebuild switch --flake "path:$HOME/.dotfiles/nixos#raptiloide"
```

## Основные сочетания клавиш в Hyprland

`Super` — клавиша Windows. Бинды относятся к Linux/Hyprland; конфигурации macOS находятся отдельно.

| Сочетание | Действие |
|---|---|
| `Super+Return` | Открыть терминал |
| `Super+Q` | Закрыть окно |
| `Alt+Space` | Открыть меню приложений |
| `Super+Shift+R` | Открыть лаунчер приложений |
| `Super+Shift+L` | Открыть меню питания |
| `Super+F` / `Super+T` | Открыть браузер / файловый менеджер |
| `Super+A` / `Super+Shift+A` | Показать / очистить историю буфера обмена |
| `Super+V` | Переключить плавающий режим окна |
| `Super+M` | Переключить полноэкранный режим |
| `Super+H/J/K/L` | Переместить фокус влево / вправо / вверх / вниз |
| `Super+1…0` | Переключиться на рабочее пространство 1…10 |
| `Super+Shift+1…0` | Переместить окно на рабочее пространство 1…10 |
| `Super+Tab` / `Super+Shift+Tab` | Перейти на следующее / предыдущее пространство |
| `Super+S` / `Super+Shift+S` | Показать спецпространство / переместить туда окно |
| `Super+I` | Включить или выключить виртуальный дисплей iPad |
| `Alt+Shift+1/2/3` | Снимок экрана / области / окна |

Полный список настроек — в [`keybinds.lua`](hypr/.config/hypr/hyprcfgs/keybinds.lua).
