pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell

PopupWindow {
    id: popup
    required property Item trigger
    required property Appearance theme
    required property var codexUsage
    required property var claudeUsage

    property bool showingClaude: false
    readonly property var currentUsage: showingClaude ? claudeUsage : codexUsage
    readonly property string providerName: showingClaude ? "Claude" : "Codex"
    readonly property string providerIcon: showingClaude ? "claude.svg" : "codex.svg"

    anchor.item: trigger
    anchor.edges: Edges.Bottom | Edges.Right
    anchor.gravity: Edges.Bottom | Edges.Left
    implicitWidth: 380
    implicitHeight: Math.min(440, body.implicitHeight + 32)
    color: "transparent"
    grabFocus: true

    onVisibleChanged: {
        if (visible) {
            body.forceActiveFocus();
            now = Date.now();
        }
    }

    property double now: Date.now()

    Timer {
        interval: 30000
        running: popup.visible
        repeat: true
        onTriggered: popup.now = Date.now()
    }

    Rectangle {
        anchors.fill: parent
        color: popup.theme.background
        border.color: popup.theme.border
        radius: 10

        ScrollView {
            id: scroll
            anchors.fill: parent
            anchors.margins: 16
            contentWidth: availableWidth
            contentHeight: body.implicitHeight
            clip: true

            ColumnLayout {
                id: body
                width: scroll.availableWidth
                spacing: 14

                Keys.onEscapePressed: popup.visible = false
                Keys.onPressed: event => {
                    if (event.key === Qt.Key_R) {
                        popup.currentUsage.refresh();
                        event.accepted = true;
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Image {
                        Layout.preferredWidth: 40
                        Layout.preferredHeight: 40
                        source: popup.providerIcon
                        sourceSize: Qt.size(width, height)
                        layer.enabled: true
                        layer.effect: MultiEffect {
                            colorization: 1
                            colorizationColor: popup.theme.accent
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 1

                        Text {
                            text: popup.providerName
                            color: popup.theme.foreground
                            font.pixelSize: 20
                            font.bold: true
                        }

                        Text {
                            text: popup.currentUsage.refreshing ? "Updating…" : popup.currentUsage.stale ? "Last refresh failed" : "Subscription limits"
                            color: popup.theme.muted
                            font.pixelSize: 12
                        }
                    }

                    ToolButton {
                        id: switchButton
                        text: "⇄"
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 15
                        Accessible.name: popup.showingClaude ? "Show Codex limits" : "Show Claude limits"
                        onClicked: popup.showingClaude = !popup.showingClaude
                        background: Rectangle {
                            radius: 5
                            color: switchButton.hovered ? popup.theme.border : popup.theme.surface
                        }
                        contentItem: Text {
                            text: switchButton.text
                            font: switchButton.font
                            color: popup.theme.foreground
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                    }

                    ToolButton {
                        id: refreshButton
                        text: "󰑐"
                        font.family: "JetBrainsMono Nerd Font"
                        enabled: !popup.currentUsage.refreshing
                        Accessible.name: "Refresh " + popup.providerName + " limits"
                        onClicked: popup.currentUsage.refresh()
                        background: Rectangle {
                            radius: 5
                            color: refreshButton.hovered ? popup.theme.border : popup.theme.surface
                        }
                        contentItem: Text {
                            text: refreshButton.text
                            font: refreshButton.font
                            color: refreshButton.enabled ? popup.theme.foreground : popup.theme.muted
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                }

                UsageSection {
                    theme: popup.theme
                    now: popup.now
                    title: popup.providerName
                    usage: popup.currentUsage
                }
            }
        }
    }
}
