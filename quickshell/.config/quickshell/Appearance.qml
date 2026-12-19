import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

Scope {
    id: appearance

    property bool dark: false
    property bool schemeRead: false

    readonly property color background: dark ? "#272822" : "#f8efe7"
    readonly property color surface: dark ? "#3e3d32" : "#ede3da"
    readonly property color foreground: dark ? "#f8f8f2" : "#2c232e"
    readonly property color muted: dark ? "#a6a18b" : "#6d6467"
    readonly property color border: dark ? "#49483e" : "#d9cbc3"
    readonly property color accent: dark ? "#a6e22e" : "#176e5b"
    readonly property color clock: dark ? "#66d9ef" : "#205f9b"
    readonly property color warning: dark ? "#e6db74" : "#925400"
    readonly property color critical: dark ? "#ff6188" : "#b2365c"

    function syncWindowBorders() {
        const active = String(accent).slice(1);
        const inactive = String(border).slice(1);
        Quickshell.execDetached(["hyprctl", "eval", 'hl.config({ general = { col = { active_border = "rgb(' + active + ')", inactive_border = "rgb(' + inactive + ')" } } })']);
    }

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "configreloaded" && appearance.schemeRead)
                Qt.callLater(appearance.syncWindowBorders);
        }
    }

    // The portal reports 1 for dark and 0 (no preference) or 2 for light.
    // Kitty also uses Light Sun when the preference is unspecified.
    Process {
        id: readScheme
        command: ["busctl", "--user", "--timeout=2s", "call", "org.freedesktop.portal.Desktop", "/org/freedesktop/portal/desktop", "org.freedesktop.portal.Settings", "Read", "ss", "org.freedesktop.appearance", "color-scheme"]
        stdout: StdioCollector {
            onStreamFinished: {
                const scheme = text.trim().match(/\bu ([012])$/);
                if (!scheme)
                    return;

                const dark = scheme[1] === "1";
                if (!appearance.schemeRead || appearance.dark !== dark) {
                    appearance.dark = dark;
                    appearance.schemeRead = true;
                    // Let the palette bindings update before reading the colors.
                    Qt.callLater(appearance.syncWindowBorders);
                }
            }
        }
    }

    Timer {
        interval: 3000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: readScheme.running = true
    }
}
