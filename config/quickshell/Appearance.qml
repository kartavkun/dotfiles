import "Settings.js" as Settings
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

Scope {
    id: appearance

    property bool dark: false
    property bool schemeRead: false

    readonly property var palette: dark ? Settings.theme.dark : Settings.theme.light
    readonly property color background: palette.background
    readonly property color surface: palette.surface
    readonly property color foreground: palette.foreground
    readonly property color muted: palette.muted
    readonly property color border: palette.border
    readonly property color accent: palette.accent
    readonly property color clock: palette.clock
    readonly property color warning: palette.warning
    readonly property color critical: palette.critical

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
