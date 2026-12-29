pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import Quickshell.Wayland

PanelWindow {
    id: bar

    required property Appearance theme
    required property CodexUsage codexUsage
    required property ClaudeUsage claudeUsage
    required property Network network
    required property date date
    required property string keyboardLayout

    readonly property var monitor: Hyprland.monitorFor(screen)
    readonly property var outputAudio: {
        const sink = Pipewire.defaultAudioSink;
        return sink?.ready ? sink.audio : null;
    }
    readonly property var battery: UPower.displayDevice
    readonly property var workspaceApps: {
        const groups = Array.from({
            length: 10
        }, () => new Map());
        for (const window of Hyprland.toplevels.values) {
            const group = groups[(window.workspace?.id ?? 0) - 1];
            const appId = window.lastIpcObject?.class || window.wayland?.appId || window.lastIpcObject?.initialClass;
            if (!group || !appId)
                continue;

            const entry = DesktopEntries.byId(appId) ?? DesktopEntries.heuristicLookup(appId);
            group.set((entry?.id || appId).toLowerCase(), {
                name: entry?.name || appId,
                icon: entry?.icon || appId
            });
        }
        return groups.map(group => Array.from(group.values()).sort((a, b) => a.name.localeCompare(b.name)));
    }

    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: 40
    color: theme.background
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "monokai-bar"

    component BarLabel: Text {
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 13
        color: bar.theme.foreground
    }

    Rectangle {
        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
        }
        height: 1
        color: bar.theme.border
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        anchors.bottomMargin: 1
        spacing: 16

        RowLayout {
            id: workspaceRow
            spacing: 4
            readonly property int occupiedCount: bar.workspaceApps.filter(apps => apps.length > 0).length
            // Reserve room for all ten workspace numbers, margins and gaps.
            readonly property int availableForIcons: bar.width - status.implicitWidth - 370
            readonly property int iconLimit: Math.max(0, Math.min(12, Math.floor(availableForIcons / (22 * Math.max(1, occupiedCount)))))

            Repeater {
                model: 10

                Rectangle {
                    id: workspace
                    required property int index
                    readonly property int number: index + 1
                    readonly property bool active: bar.monitor?.activeWorkspace?.id === number
                    readonly property bool occupied: Hyprland.workspaces.values.some(item => item.id === number)
                    readonly property var apps: bar.workspaceApps[index]

                    implicitWidth: Math.max(29, contents.implicitWidth + 13)
                    implicitHeight: 27
                    radius: 6
                    color: active ? bar.theme.accent : workspaceMouse.containsMouse ? bar.theme.surface : "transparent"

                    Row {
                        id: contents
                        anchors.centerIn: parent
                        spacing: 4

                        BarLabel {
                            anchors.verticalCenter: parent.verticalCenter
                            text: workspace.number
                            font.bold: workspace.active
                            color: workspace.active ? bar.theme.background : workspace.occupied ? bar.theme.foreground : bar.theme.muted
                        }

                        Repeater {
                            model: workspace.apps.slice(0, workspaceRow.iconLimit)

                            Item {
                                id: app
                                required property var modelData
                                width: 18
                                height: 18

                                Image {
                                    id: appIcon
                                    anchors.centerIn: parent
                                    width: workspace.active ? 18 : 15
                                    height: width
                                    sourceSize.width: 64
                                    sourceSize.height: 64
                                    fillMode: Image.PreserveAspectFit
                                    smooth: true
                                    mipmap: true
                                    source: app.modelData.icon.startsWith("/") ? "file://" + app.modelData.icon : Quickshell.iconPath(app.modelData.icon, true)
                                }

                                BarLabel {
                                    anchors.centerIn: parent
                                    visible: appIcon.status === Image.Null || appIcon.status === Image.Error
                                    text: app.modelData.name.slice(0, 1).toUpperCase()
                                    color: workspace.active ? bar.theme.background : bar.theme.foreground
                                }
                            }
                        }
                    }

                    MouseArea {
                        id: workspaceMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Hyprland.dispatch("hl.dsp.focus({ workspace = " + workspace.number + " })")
                    }

                    ToolTip.visible: workspaceMouse.containsMouse && workspace.apps.length > 0
                    ToolTip.delay: 500
                    ToolTip.text: workspace.apps.map(app => app.name).join(", ")
                }
            }
        }

        Item {
            Layout.fillWidth: true
        }

        RowLayout {
            id: status
            spacing: 16

            RowLayout {
                spacing: 8

                Repeater {
                    model: SystemTray.items

                    Item {
                        id: trayItem
                        required property var modelData
                        implicitWidth: 20
                        implicitHeight: 26

                        Image {
                            anchors.centerIn: parent
                            width: 16
                            height: 16
                            sourceSize.width: 16
                            sourceSize.height: 16
                            source: trayItem.modelData.icon
                        }

                        MouseArea {
                            id: trayMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                            onClicked: mouse => {
                                const item = trayItem.modelData;
                                if (mouse.button === Qt.MiddleButton) {
                                    item.secondaryActivate();
                                } else if (mouse.button === Qt.RightButton || item.onlyMenu) {
                                    const position = trayItem.mapToItem(bar.contentItem, 0, trayItem.height);
                                    if (item.hasMenu)
                                        item.display(bar, position.x, position.y);
                                } else {
                                    item.activate();
                                }
                            }
                            onWheel: wheel => {
                                const delta = wheel.angleDelta;
                                trayItem.modelData.scroll(delta.y || delta.x, delta.y === 0);
                            }
                        }

                        ToolTip.visible: trayMouse.containsMouse && ToolTip.text.length > 0
                        ToolTip.text: modelData.tooltipTitle || modelData.title
                        ToolTip.delay: 500
                    }
                }
            }

            Item {
                id: usageMeter
                implicitWidth: 22
                implicitHeight: 26
                Accessible.name: "Codex and Claude limits"
                readonly property int codexRemaining: bar.codexUsage.stale ? -1 : bar.codexUsage.remaining
                readonly property int claudeRemaining: bar.claudeUsage.stale ? -1 : bar.claudeUsage.remaining
                readonly property int remaining: usagePanel.showingClaude ? claudeRemaining : codexRemaining

                BarLabel {
                    anchors.centerIn: parent
                    text: "󱚣"
                    font.pixelSize: 17
                    color: usagePanel.visible ? bar.theme.accent
                        : usageMeter.remaining < 0 ? bar.theme.muted
                        : usageMeter.remaining <= 10 ? bar.theme.critical : bar.theme.foreground
                }

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                    cursorShape: Qt.PointingHandCursor
                    onClicked: mouse => {
                        if (mouse.button === Qt.MiddleButton) {
                            bar.codexUsage.refresh();
                            bar.claudeUsage.refresh();
                        } else {
                            usagePanel.visible = !usagePanel.visible;
                        }
                    }
                }

                UsagePanel {
                    id: usagePanel
                    visible: false
                    trigger: usageMeter
                    theme: bar.theme
                    codexUsage: bar.codexUsage
                    claudeUsage: bar.claudeUsage
                }
            }

            StatusButton {
                id: networkButton
                theme: bar.theme
                glyph: bar.network.wired ? "󰈀" : bar.network.wireless ? "󰤨" : "󰤭"
                highlighted: networkMenu.visible
                indicatorActive: bar.network.wired !== null || bar.network.wireless !== null
                Accessible.name: "Network"
                Accessible.description: bar.network.status
                onClicked: networkMenu.visible = !networkMenu.visible

                NetworkMenu {
                    id: networkMenu
                    trigger: networkButton
                    theme: bar.theme
                    network: bar.network
                }
            }

            StatusButton {
                id: bluetoothButton
                theme: bar.theme
                visible: bluetoothMenu.adapter !== null
                glyph: !indicatorActive ? "󰂲" : bluetoothMenu.hasConnection ? "󰂱" : "󰂯"
                highlighted: bluetoothMenu.visible
                indicatorActive: bluetoothMenu.adapter?.enabled ?? false
                Accessible.name: "Bluetooth"
                Accessible.description: bluetoothMenu.status
                onClicked: bluetoothMenu.visible = !bluetoothMenu.visible

                BluetoothMenu {
                    id: bluetoothMenu
                    trigger: bluetoothButton
                    theme: bar.theme
                }
            }

            MediaWidget {
                theme: bar.theme
            }

            BarLabel {
                id: audio
                text: !bar.outputAudio ? "󰝟 —" : bar.outputAudio.muted ? "󰝟 Muted" : "󰕾 " + Math.round(bar.outputAudio.volume * 100) + "%"
                color: audioMouse.containsMouse || volumeMenu.visible ? bar.theme.accent : bar.outputAudio ? bar.theme.foreground : bar.theme.muted

                MouseArea {
                    id: audioMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                    onClicked: mouse => {
                        if (mouse.button === Qt.LeftButton)
                            volumeMenu.visible = !volumeMenu.visible;
                        else if (bar.outputAudio)
                            bar.outputAudio.muted = !bar.outputAudio.muted;
                    }
                    onWheel: wheel => {
                        if (!bar.outputAudio || !wheel.angleDelta.y)
                            return;
                        const step = Math.sign(wheel.angleDelta.y) * 0.05;
                        const volume = bar.outputAudio.volume;
                        bar.outputAudio.volume = Math.max(0, Math.min(Math.max(1, volume), volume + step));
                    }
                }

                VolumeMenu {
                    id: volumeMenu
                    trigger: audio
                    theme: bar.theme
                    outputAudio: bar.outputAudio
                }
            }

            BarLabel {
                visible: bar.keyboardLayout.length > 0
                text: bar.keyboardLayout.startsWith("Russian") ? "RU" : bar.keyboardLayout.startsWith("English") ? "EN" : bar.keyboardLayout
                color: bar.theme.muted
            }

            BarLabel {
                id: charge
                visible: (bar.battery?.ready ?? false) && bar.battery.isPresent
                readonly property int percent: visible ? Math.round(bar.battery.percentage * 100) : 0
                readonly property bool charging: visible && bar.battery.state === UPowerDeviceState.Charging
                text: (charging ? "󰂄 " : "󰁹 ") + percent + "%"
                color: charging ? bar.theme.accent : percent <= 20 ? bar.theme.critical : percent <= 30 ? bar.theme.warning : bar.theme.foreground
            }

            BarLabel {
                id: dateLabel
                text: Qt.formatDateTime(bar.date, "HH:mm  dd/MM")
                font.bold: true
                color: calendarPopup.visible ? bar.theme.accent : bar.theme.clock

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: calendarPopup.visible = !calendarPopup.visible
                }

                CalendarPopup {
                    id: calendarPopup
                    visible: false
                    trigger: dateLabel
                    theme: bar.theme
                    today: bar.date
                }
            }
        }
    }
}
