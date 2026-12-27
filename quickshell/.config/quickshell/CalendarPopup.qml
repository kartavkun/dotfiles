pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell

PopupWindow {
    id: popup
    required property Item trigger
    required property Appearance theme
    required property date today

    readonly property int year: today.getFullYear()
    readonly property int month: today.getMonth()
    readonly property int daysInMonth: new Date(year, month + 1, 0).getDate()
    readonly property int offset: (new Date(year, month, 1).getDay() + 6) % 7

    anchor.item: trigger
    anchor.edges: Edges.Bottom | Edges.Right
    anchor.gravity: Edges.Bottom | Edges.Left
    implicitWidth: 250
    implicitHeight: body.implicitHeight + 28
    color: "transparent"
    grabFocus: true

    onVisibleChanged: {
        if (visible)
            body.forceActiveFocus();
    }

    Rectangle {
        anchors.fill: parent
        color: popup.theme.background
        border.color: popup.theme.border
        radius: 10

        ColumnLayout {
            id: body
            anchors.fill: parent
            anchors.margins: 14
            spacing: 10

            Keys.onEscapePressed: popup.visible = false

            Text {
                Layout.fillWidth: true
                text: Qt.formatDateTime(new Date(popup.year, popup.month, 1), "MMMM yyyy")
                color: popup.theme.foreground
                font.pixelSize: 16
                font.bold: true
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 7
                columnSpacing: 4
                rowSpacing: 4

                Repeater {
                    model: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]

                    Text {
                        required property string modelData
                        Layout.preferredWidth: 28
                        Layout.preferredHeight: 22
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: modelData
                        color: popup.theme.muted
                        font.pixelSize: 11
                    }
                }

                Repeater {
                    model: popup.offset + popup.daysInMonth

                    Rectangle {
                        id: cell
                        required property int index
                        readonly property int day: index - popup.offset + 1
                        readonly property bool isToday: day === popup.today.getDate()

                        visible: day >= 1
                        Layout.preferredWidth: 28
                        Layout.preferredHeight: 26
                        radius: 5
                        color: cell.isToday ? popup.theme.accent : "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: cell.day
                            color: cell.isToday ? popup.theme.background : popup.theme.foreground
                            font.pixelSize: 13
                            font.bold: cell.isToday
                        }
                    }
                }
            }
        }
    }
}
