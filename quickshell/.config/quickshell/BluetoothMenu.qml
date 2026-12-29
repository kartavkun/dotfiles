pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth

PopupWindow {
    id: menu

    required property Item trigger
    required property Appearance theme

    readonly property BluetoothAdapter adapter: Bluetooth.defaultAdapter
    readonly property var devices: adapter?.devices.values.filter(isKnown) ?? []
    readonly property var nearby: showNearby ? adapter?.devices.values.filter(device => device && !isKnown(device) && !device.blocked) ?? [] : []
    readonly property bool hasConnection: devices.some(device => device?.connected)
    readonly property string status: adapter ? "Bluetooth · " + BluetoothAdapterState.toString(adapter.state) : "No Bluetooth adapter"
    property bool showNearby: false
    property BluetoothAdapter scanAdapter: null

    function isKnown(device) {
        return (device?.paired || device?.bonded || device?.connected) ?? false;
    }

    function scan() {
        if (!adapter?.enabled)
            return;
        showNearby = true;
        if (!adapter.discovering && !scanTimeout.running) {
            scanAdapter = adapter;
            scanAdapter.discovering = true;
            scanTimeout.start();
        }
    }

    function stopScan() {
        if (scanAdapter?.enabled)
            scanAdapter.discovering = false;
        scanAdapter = null;
        scanTimeout.stop();
    }

    function pair(device) {
        if (!device || !adapter?.enabled || device.adapter !== adapter || isKnown(device) || device.blocked
            || !/^\/org\/bluez\/hci\d+\/dev_(?:[\dA-F]{2}_){5}[\dA-F]{2}$/i.test(device.dbusPath))
            return;

        // An init script starts pairing while leaving bluetoothctl interactive for PIN prompts.
        Quickshell.execDetached(["kitty", "--title", "Bluetooth pairing", "bash", "-c",
            "exec bluetoothctl --agent KeyboardDisplay --init-script <(printf 'pair %s\\n' \"$1\")",
            "bluetooth-pair", device.dbusPath]);
        visible = false;
    }

    visible: false
    anchor.item: trigger
    anchor.edges: Edges.Bottom | Edges.Right
    anchor.gravity: Edges.Bottom | Edges.Left
    implicitWidth: 330
    implicitHeight: body.implicitHeight + 28
    color: "transparent"
    grabFocus: true

    onVisibleChanged: {
        if (visible)
            body.forceActiveFocus();
        else
            showNearby = false;
    }
    onAdapterChanged: {
        stopScan();
        showNearby = false;
        if (!adapter)
            visible = false;
    }
    Component.onDestruction: stopScan()

    Timer {
        id: scanTimeout
        interval: 20000
        onTriggered: menu.stopScan()
    }

    component MenuText: Text {
        color: menu.theme.foreground
        font.pixelSize: 13
        textFormat: Text.PlainText
    }

    component MenuButton: Button {
        id: button
        property bool selected: false
        property string batteryText: ""

        implicitHeight: 32
        leftPadding: 9
        rightPadding: 9
        hoverEnabled: true

        background: Rectangle {
            radius: 5
            color: button.hovered || button.down ? menu.theme.border : menu.theme.surface
            border.color: button.visualFocus || button.selected ? menu.theme.accent : "transparent"
        }

        contentItem: Item {
            implicitWidth: label.implicitWidth + (battery.visible ? battery.implicitWidth + 8 : 0)
            implicitHeight: label.implicitHeight

            MenuText {
                id: label
                anchors.left: parent.left
                anchors.right: battery.visible ? battery.left : parent.right
                anchors.rightMargin: battery.visible ? 8 : 0
                anchors.verticalCenter: parent.verticalCenter
                text: button.text
                color: button.selected ? menu.theme.accent : button.enabled ? menu.theme.foreground : menu.theme.muted
                elide: Text.ElideRight
            }

            MenuText {
                id: battery
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                visible: text.length > 0
                text: button.batteryText
                color: label.color
            }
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
                text: menu.status
                font.bold: true
            }

            RowLayout {
                Layout.fillWidth: true

                MenuButton {
                    Layout.fillWidth: true
                    enabled: menu.adapter?.state === BluetoothAdapterState.Enabled || menu.adapter?.state === BluetoothAdapterState.Disabled
                    text: menu.adapter?.enabled ? "Turn Bluetooth off" : "Turn Bluetooth on"
                    onClicked: {
                        menu.stopScan();
                        menu.showNearby = false;
                        menu.adapter.enabled = !menu.adapter.enabled;
                    }
                }

                MenuButton {
                    enabled: (menu.adapter?.enabled ?? false) && !(menu.showNearby && (scanTimeout.running || menu.adapter.discovering))
                    text: "Find devices"
                    onClicked: menu.scan()
                }
            }

            MenuText {
                Layout.fillWidth: true
                visible: (menu.adapter?.enabled ?? false) && (menu.showNearby || !deviceList.count)
                text: !menu.showNearby ? "No paired devices"
                    : scanTimeout.running || menu.adapter?.discovering ? "Searching… Put your device in pairing mode."
                    : menu.nearby.length ? "Select a device to pair." : "No new devices found."
                color: menu.theme.muted
                wrapMode: Text.Wrap
            }

            ListView {
                id: deviceList
                visible: (menu.adapter?.enabled ?? false) && count > 0
                Layout.fillWidth: true
                Layout.preferredHeight: Math.max(0, Math.min(6, count) * 36 - 4)
                model: menu.devices.concat(menu.nearby)
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                spacing: 4
                ScrollBar.vertical: ScrollBar {}

                delegate: MenuButton {
                    required property BluetoothDevice modelData
                    readonly property bool known: menu.isKnown(modelData)
                    width: deviceList.width - (deviceList.count > 6 ? 12 : 0)
                    height: 32
                    selected: modelData?.connected ?? false
                    enabled: !!modelData && !modelData.blocked && !modelData.pairing
                        && (modelData.state === BluetoothDeviceState.Connected || modelData.state === BluetoothDeviceState.Disconnected)
                    text: !modelData ? "" : (known ? "" : "Pair · ") + (modelData.name || modelData.address)
                        + (known ? "  ·  " + (modelData.blocked ? "Blocked" : BluetoothDeviceState.toString(modelData.state)) : "")
                    batteryText: modelData?.connected && modelData.batteryAvailable ? Math.round(modelData.battery * 100) + "%" : ""
                    Accessible.name: batteryText ? text + " · " + batteryText : text
                    Accessible.description: enabled && known ? (selected ? "Disconnect device" : "Connect device") : ""
                    onClicked: {
                        if (modelData && known)
                            modelData.connected = !modelData.connected;
                        else
                            menu.pair(modelData);
                    }
                }
            }

            MenuButton {
                Layout.fillWidth: true
                text: "Open Bluetooth settings"
                onClicked: {
                    menu.visible = false;
                    Quickshell.execDetached(["blueman-manager"]);
                }
            }
        }
    }
}
