pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Quickshell

PopupWindow {
    id: menu

    required property Item trigger
    required property Appearance theme
    required property Network network

    visible: false
    anchor.item: trigger
    anchor.edges: Edges.Bottom | Edges.Right
    anchor.gravity: Edges.Bottom | Edges.Left
    implicitWidth: 330
    implicitHeight: body.implicitHeight + 28
    color: "transparent"
    grabFocus: true

    onVisibleChanged: {
        if (visible) {
            body.forceActiveFocus();
            network.scanWifi("auto");
        }
    }

    component MenuText: Text {
        color: menu.theme.foreground
        font.pixelSize: 13
        textFormat: Text.PlainText
    }

    component MenuButton: Button {
        id: button
        property bool selected: false

        implicitHeight: 32
        leftPadding: 9
        rightPadding: 9
        hoverEnabled: true

        background: Rectangle {
            radius: 5
            color: button.hovered || button.down ? menu.theme.border : menu.theme.surface
            border.color: button.visualFocus || button.selected ? menu.theme.accent : "transparent"
        }

        contentItem: MenuText {
            text: button.text
            color: button.selected ? menu.theme.accent : button.enabled ? menu.theme.foreground : menu.theme.muted
            elide: Text.ElideRight
            verticalAlignment: Text.AlignVCenter
        }
    }

    Rectangle {
        anchors.fill: parent
        color: menu.theme.background
        border.color: menu.theme.border
        radius: 10

        ColumnLayout {
            id: body
            anchors.fill: parent
            anchors.margins: 14
            spacing: 8
            Keys.onEscapePressed: menu.visible = false

            MenuText {
                Layout.fillWidth: true
                text: menu.network.status
                elide: Text.ElideRight
                font.bold: true
            }

            RowLayout {
                visible: menu.network.wifiAvailable
                Layout.fillWidth: true

                MenuButton {
                    Layout.fillWidth: true
                    enabled: !menu.network.busy
                    text: menu.network.wifiEnabled ? "Turn Wi-Fi off" : "Turn Wi-Fi on"
                    onClicked: menu.network.run(["radio", "wifi", menu.network.wifiEnabled ? "off" : "on"])
                }

                MenuButton {
                    enabled: menu.network.wifiEnabled && !menu.network.scanning && !menu.network.busy
                    text: "Scan"
                    onClicked: menu.network.scanWifi("yes")
                }
            }

            MenuText {
                visible: menu.network.busy || (menu.network.wifiEnabled && (menu.network.scanning || !networkList.count))
                text: menu.network.busy ? "Updating connection…" : menu.network.scanning ? "Scanning…" : "No Wi-Fi networks found"
                color: menu.theme.muted
            }

            ListView {
                id: networkList
                visible: menu.network.wifiEnabled && count > 0
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(6, count) * 36 - 4
                model: menu.network.accessPoints
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                spacing: 4
                ScrollBar.vertical: ScrollBar {}

                delegate: MenuButton {
                    required property var modelData
                    width: networkList.width - (networkList.count > 6 ? 12 : 0)
                    height: 32
                    selected: modelData.active
                    enabled: !menu.network.busy && !selected
                    text: modelData.ssid + "  ·  " + modelData.signal + "%" + (modelData.security ? "  󰌾" : "")
                    Accessible.description: selected ? "Connected" : modelData.security ? "Secured Wi-Fi network" : "Open Wi-Fi network"
                    onClicked: menu.network.run(["device", "wifi", "connect", modelData.bssid], !!modelData.security)
                }
            }

            MenuButton {
                Layout.fillWidth: true
                visible: menu.network.wireless !== null
                enabled: !menu.network.busy
                text: "Disconnect Wi-Fi"
                onClicked: menu.network.run(["device", "disconnect", menu.network.wireless[0]])
            }

            MenuText {
                Layout.fillWidth: true
                visible: text.length > 0
                text: menu.network.actionError || menu.network.scanError
                color: menu.theme.critical
                wrapMode: Text.Wrap
                maximumLineCount: 4
                elide: Text.ElideRight
            }

            MenuButton {
                Layout.fillWidth: true
                text: "Open network settings"
                onClicked: {
                    menu.visible = false;
                    Quickshell.execDetached(["kitty", "nmtui"]);
                }
            }
        }
    }
}
