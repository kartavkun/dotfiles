//@ pragma UseQApplication
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Pipewire

ShellRoot {
    id: shell
    property string keyboardLayout: ""

    Appearance {
        id: appearance
    }

    Launcher {
        theme: appearance
    }

    PowerMenu {
        theme: appearance
    }

    Notifications {
        theme: appearance
    }

    CodexUsage {
        id: codexUsageModel
    }

    ClaudeUsage {
        id: claudeUsageModel
    }

    Network {
        id: networkModel
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    PwObjectTracker {
        objects: Pipewire.defaultAudioSink ? [Pipewire.defaultAudioSink] : []
    }

    Process {
        id: readKeyboard
        running: true
        command: ["hyprctl", "-j", "devices"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const keyboard = JSON.parse(text).keyboards.find(device => device.main);
                    shell.keyboardLayout = keyboard?.active_keymap ?? "";
                } catch (error) {
                    if (text.trim())
                        console.warn("Could not read the Hyprland keyboard layout:", error);
                }
            }
        }
    }

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "activelayout" || event.name === "configreloaded")
                refreshKeyboard.restart();
        }
    }

    Timer {
        id: refreshKeyboard
        interval: 80
        onTriggered: readKeyboard.running = true
    }

    Variants {
        model: Quickshell.screens

        Bar {
            required property ShellScreen modelData
            screen: modelData
            theme: appearance
            codexUsage: codexUsageModel
            claudeUsage: claudeUsageModel
            network: networkModel
            date: clock.date
            keyboardLayout: shell.keyboardLayout
        }
    }
}
