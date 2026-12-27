pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell

ColumnLayout {
    id: section
    required property Appearance theme
    required property string title
    required property var usage
    required property real now

    Layout.fillWidth: true
    spacing: 10

    Text {
        Layout.fillWidth: true
        visible: !section.usage.limits.length
        text: section.usage.refreshing ? "Reading " + section.title + " limits…" : section.title + " limits unavailable"
        color: section.theme.muted
        font.pixelSize: 13
    }

    Repeater {
        model: section.usage.limits

        Rectangle {
            id: row
            required property var modelData
            readonly property real used: 1 - modelData.remaining / 100
            readonly property real elapsed: modelData.minutes && modelData.resetsAt ? 1 - (modelData.resetsAt * 1000 - section.now) / (modelData.minutes * 60000) : -1

            Layout.fillWidth: true
            implicitHeight: meter.implicitHeight + 22
            color: section.theme.surface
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
                        color: section.theme.foreground
                        font.bold: true
                        font.pixelSize: 13
                    }
                    Text {
                        text: Math.round(row.modelData.remaining) + "% left"
                        color: section.theme.foreground
                        font.pixelSize: 13
                    }
                }

                Rectangle {
                    id: track
                    Layout.fillWidth: true
                    height: 7
                    radius: 3
                    color: section.theme.border

                    Rectangle {
                        width: track.width * row.used
                        height: parent.height
                        radius: track.radius
                        color: row.modelData.remaining <= 10 ? section.theme.critical : row.modelData.remaining <= 25 ? section.theme.warning : section.theme.accent
                    }

                    Rectangle {
                        visible: row.elapsed >= 0 && row.elapsed <= 1
                        x: (track.width - width) * Math.max(0, Math.min(1, row.elapsed))
                        width: 2
                        height: track.height
                        color: section.theme.foreground
                    }
                }

                Text {
                    visible: Boolean(row.modelData.resetsAt)
                    text: "Resets " + Qt.formatDateTime(new Date(row.modelData.resetsAt * 1000), "dd/MM HH:mm")
                    color: section.theme.muted
                    font.pixelSize: 11
                }
            }
        }
    }
}
