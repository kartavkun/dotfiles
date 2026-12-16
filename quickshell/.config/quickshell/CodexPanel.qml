pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell

PopupWindow {
    id: popup
    required property Item trigger
    required property Appearance theme
    required property CodexUsage usage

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
                        popup.usage.refresh();
                        event.accepted = true;
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    Image {
                        Layout.preferredWidth: 40
                        Layout.preferredHeight: 40
                        source: "codex.svg"
                        sourceSize: Qt.size(width, height)
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 1

                        Text {
                            text: "Codex"
                            color: popup.theme.foreground
                            font.pixelSize: 20
                            font.bold: true
                        }

                        Text {
                            text: popup.usage.refreshing ? "Updating…" : popup.usage.stale ? "Last refresh failed" : "Subscription limits"
                            color: popup.theme.muted
                            font.pixelSize: 12
                        }
                    }

                    ToolButton {
                        id: refreshButton
                        text: "󰑐"
                        font.family: "JetBrainsMono Nerd Font"
                        enabled: !popup.usage.refreshing
                        Accessible.name: "Refresh Codex limits"
                        onClicked: popup.usage.refresh()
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

                Text {
                    Layout.fillWidth: true
                    visible: !popup.usage.limits.length
                    text: popup.usage.refreshing ? "Reading Codex limits…" : "Codex limits unavailable"
                    color: popup.theme.muted
                    font.pixelSize: 13
                }

                Repeater {
                    model: popup.usage.limits

                    Rectangle {
                        id: row
                        required property var modelData
                        readonly property real used: 1 - modelData.remaining / 100
                        readonly property real elapsed: modelData.minutes && modelData.resetsAt ? 1 - (modelData.resetsAt * 1000 - popup.now) / (modelData.minutes * 60000) : -1

                        Layout.fillWidth: true
                        implicitHeight: meter.implicitHeight + 22
                        color: popup.theme.surface
                        radius: 7

                        ColumnLayout {
                            id: meter
                            anchors.fill: parent
                            anchors.margins: 11
                            spacing: 7

                            RowLayout {
                                Layout.fillWidth: true
                                Text {
                                    Layout.fillWidth: true
                                    text: row.modelData.name
                                    textFormat: Text.PlainText
                                    elide: Text.ElideRight
                                    color: popup.theme.foreground
                                    font.bold: true
                                    font.pixelSize: 13
                                }
                                Text {
                                    text: row.modelData.remaining + "% left"
                                    color: popup.theme.foreground
                                    font.pixelSize: 13
                                }
                            }

                            Rectangle {
                                id: track
                                Layout.fillWidth: true
                                height: 7
                                radius: 3
                                color: popup.theme.border

                                Rectangle {
                                    width: track.width * row.used
                                    height: parent.height
                                    radius: track.radius
                                    color: row.modelData.remaining <= 10 ? popup.theme.critical : row.modelData.remaining <= 25 ? popup.theme.warning : popup.theme.accent
                                }

                                Rectangle {
                                    visible: row.elapsed >= 0 && row.elapsed <= 1
                                    x: (track.width - width) * Math.max(0, Math.min(1, row.elapsed))
                                    width: 2
                                    height: track.height
                                    color: popup.theme.foreground
                                }
                            }

                            Text {
                                visible: Boolean(row.modelData.resetsAt)
                                text: "Resets " + Qt.formatDateTime(new Date(row.modelData.resetsAt * 1000), "dd/MM HH:mm")
                                color: popup.theme.muted
                                font.pixelSize: 11
                            }
                        }
                    }
                }
            }
        }
    }
}
