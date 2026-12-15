#!/usr/bin/env bash
set -euo pipefail

config_dir=${XDG_CONFIG_HOME:-"$HOME/.config"}

case ${1:-auto} in
    auto)
        hour=$(date +%H)
        if (( 10#$hour >= 7 && 10#$hour < 19 )); then
            mode=light
        else
            mode=dark
        fi
        ;;
    light|dark) mode=$1 ;;
    *) printf 'Usage: %s [auto|light|dark]\n' "$0" >&2; exit 2 ;;
esac

palette() {
    if [[ $1 == dark ]]; then
        background='#272822' surface='#3e3d32' foreground='#f8f8f2'
        muted='#a6a18b' border='#49483e' accent='#a6e22e'
        link='#66d9ef' visited='#ae81ff' danger='#f92672'
    else
        background='#f8efe7' surface='#ede3da' foreground='#2c232e'
        muted='#6d6467' border='#d9cbc3' accent='#176e5b'
        link='#205f9b' visited='#6851a2' danger='#b2365c'
    fi
}

write_config() {
    local destination=$1 temporary
    mkdir -p -- "${destination%/*}"
    temporary=$(mktemp "${destination}.XXXXXX")
    cat > "$temporary"
    if cmp -s -- "$temporary" "$destination"; then
        rm -- "$temporary"
    else
        mv -f -- "$temporary" "$destination"
    fi
}

gtk4_colors() {
    cat <<CSS
    :root {
        --window-bg-color: $background;
        --window-fg-color: $foreground;
        --view-bg-color: $background;
        --view-fg-color: $foreground;
        --headerbar-bg-color: $surface;
        --headerbar-fg-color: $foreground;
        --sidebar-bg-color: $surface;
        --sidebar-fg-color: $foreground;
        --card-bg-color: $surface;
        --card-fg-color: $foreground;
        --popover-bg-color: $surface;
        --popover-fg-color: $foreground;
        --accent-color: $accent;
        --accent-bg-color: $accent;
        --accent-fg-color: $background;
        --destructive-color: $danger;
    }
CSS
}

{
    printf '/* Managed by rice-theme.sh. */\n'
    for scheme in light dark; do
        palette "$scheme"
        printf '@media (prefers-color-scheme: %s) {\n' "$scheme"
        gtk4_colors
        printf '}\n'
    done
} | write_config "$config_dir/gtk-4.0/gtk.css"

palette "$mode"
gtk_theme=adw-gtk3
[[ $mode != dark ]] || gtk_theme=adw-gtk3-dark

write_config "$config_dir/gtk-3.0/settings.ini" <<INI
[Settings]
gtk-theme-name=$gtk_theme
INI

write_config "$config_dir/gtk-3.0/gtk.css" <<CSS
/* Managed by rice-theme.sh. */
@define-color window_bg_color $background;
@define-color window_fg_color $foreground;
@define-color view_bg_color $background;
@define-color view_fg_color $foreground;
@define-color headerbar_bg_color $surface;
@define-color headerbar_fg_color $foreground;
@define-color sidebar_bg_color $surface;
@define-color sidebar_fg_color $foreground;
@define-color card_bg_color $surface;
@define-color card_fg_color $foreground;
@define-color popover_bg_color $surface;
@define-color popover_fg_color $foreground;
@define-color accent_color $accent;
@define-color accent_bg_color $accent;
@define-color accent_fg_color $background;
@define-color destructive_color $danger;
CSS

# QPalette roles in enum order, through PlaceholderText (Qt 5) or Accent (Qt 6).
qt_colors() {
    local text=$1 version=$2
    local -a colors=(
        "$text" "$surface" "$surface" "$border" "$background" "$border" "$text"
        "$foreground" "$text" "$background" "$surface" "$background" "$accent"
        "$background" "$link" "$visited" "$surface" "$background" "$surface"
        "$text" "$muted"
    )
    if [[ $version == qt6ct ]]; then
        colors+=("$accent")
    fi
    local IFS=,
    printf '%s' "${colors[*]}"
}

for qt in qt5ct qt6ct; do
    palette_path="$config_dir/$qt/colors/monokai-$mode.conf"
    write_config "$palette_path" <<INI
[ColorScheme]
active_colors=$(qt_colors "$foreground" "$qt")
inactive_colors=$(qt_colors "$foreground" "$qt")
disabled_colors=$(qt_colors "$muted" "$qt")
INI
    write_config "$config_dir/$qt/$qt.conf" <<INI
[Appearance]
color_scheme_path=$palette_path
custom_palette=true
style=Fusion
INI
done

interface=/org/gnome/desktop/interface
for setting in "gtk-theme '$gtk_theme'" "color-scheme 'prefer-$mode'"; do
    key=${setting%% *}
    value=${setting#* }
    if [[ $(dconf read "$interface/$key") != "$value" ]]; then
        dconf write "$interface/$key" "$value"
    fi
done
