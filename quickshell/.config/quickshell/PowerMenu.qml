pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland

PanelWindow {
    id: powerMenu
    required property Appearance theme

    visible: false
    color: "transparent"
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace: "power-menu"

    FileView {
        id: hostname
        path: "/proc/sys/kernel/hostname"
    }

    IpcHandler {
        target: "powermenu"

        function toggle(): void {
            if (powerMenu.visible) {
                powerMenu.visible = false;
                return;
            }
            powerMenu.screen = Quickshell.screens.find(s => Hyprland.monitorFor(s)?.focused)
                ?? Quickshell.screens[0];
            powerMenu.visible = true;
        }
    }

    Shortcut {
        sequence: "Escape"
        enabled: powerMenu.visible
        onActivated: powerMenu.visible = false
    }

    MouseArea {
        anchors.fill: parent
        onClicked: powerMenu.visible = false
    }

    Rectangle {
        anchors.centerIn: parent
        width: Math.min(520, parent.width - 32)
        height: column.implicitHeight + 32
        color: powerMenu.theme.background
        border.color: powerMenu.theme.border
        radius: 12

        MouseArea { anchors.fill: parent }

        ColumnLayout {
            id: column
            anchors.fill: parent
            anchors.margins: 16
            spacing: 8

            Text {
                text: "Power Menu"
                color: powerMenu.theme.foreground
                font.pixelSize: 18
                font.bold: true
                Layout.bottomMargin: 4
            }

            Repeater {
                id: buttons
                model: [
                    { label: "Poweroff", action: "poweroff", critical: true },
                    { label: "Reboot", action: "reboot", critical: true },
                    { label: "Lock", action: "lock", critical: false },
                    hostname.text().trim() === "raptiloide" &&
                        { label: "Reboot MacOS", action: "macos-reboot", critical: false },
                    { label: "Leave from Hyprland", action: "logout", critical: true }
                ].filter(Boolean)

                delegate: Rectangle {
                    id: button
                    required property var modelData
                    required property int index
                    property bool hovered: false
                    activeFocusOnTab: true
                    focus: index === 0 && powerMenu.visible
                    Layout.fillWidth: true
                    Layout.preferredHeight: 48
                    radius: 8
                    color: activeFocus || hovered ? powerMenu.theme.surface : "transparent"
                    border.color: activeFocus || hovered ? powerMenu.theme.accent : powerMenu.theme.border

                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 14
                        anchors.verticalCenter: parent.verticalCenter
                        text: button.modelData.label
                        color: button.modelData.critical ? powerMenu.theme.critical : powerMenu.theme.foreground
                        font.pixelSize: 15
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onEntered: button.hovered = true
                        onExited: button.hovered = false
                        onClicked: {
                            button.forceActiveFocus();
                            powerMenu.activate(button.modelData.action);
                        }
                    }

                    Keys.onPressed: event => {
                        if ([Qt.Key_Up, Qt.Key_K, Qt.Key_Left, Qt.Key_H].includes(event.key)) {
                            powerMenu.focusButton(button.index - 1);
                            event.accepted = true;
                        } else if ([Qt.Key_Down, Qt.Key_J, Qt.Key_Right, Qt.Key_L].includes(event.key)) {
                            powerMenu.focusButton(button.index + 1);
                            event.accepted = true;
                        } else if ([Qt.Key_Return, Qt.Key_Enter, Qt.Key_Space].includes(event.key)) {
                            powerMenu.activate(button.modelData.action);
                            event.accepted = true;
                        }
                    }
                }
            }
        }
    }

    Process {
        id: selectMacOS
        command: ["/run/wrappers/bin/pkexec", "/run/current-system/sw/bin/asahi-bless",
                  "--next", "--set-boot-macos", "--yes"]
        stderr: StdioCollector { id: bootError }
        onExited: (code, status) => {
            if (status === 0 && code === 0) {
                rebootToMacOS.running = true;
            } else if (status !== 0 || code !== 126) { // pkexec returns 126 on cancellation.
                Quickshell.execDetached(["notify-send", "-u", "critical", "Could not select macOS",
                                         bootError.text.trim() || "Check polkit and asahi-bless."]);
            }
        }
    }

    Process {
        id: rebootToMacOS
        command: ["systemctl", "reboot"]
        onExited: (code, status) => {
            if (code !== 0 || status !== 0)
                Quickshell.execDetached(["notify-send", "-u", "critical", "Reboot failed",
                                         "macOS is still selected for the next boot."]);
        }
    }

    function focusButton(index) {
        const count = buttons.count;
        buttons.itemAt((index + count) % count).forceActiveFocus();
    }

    function activate(action) {
        visible = false;
        switch (action) {
        case "poweroff":
            Quickshell.execDetached(["systemctl", "poweroff"]);
            break;
        case "reboot":
            Quickshell.execDetached(["systemctl", "reboot"]);
            break;
        case "lock":
            Quickshell.execDetached(["hyprlock"]);
            break;
        case "macos-reboot":
            if (!selectMacOS.running && !rebootToMacOS.running)
                selectMacOS.running = true;
            break;
        case "logout":
            Hyprland.dispatch("hl.dsp.exit()");
            break;
        }
    }
}
