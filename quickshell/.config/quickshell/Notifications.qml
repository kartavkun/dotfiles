pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Notifications
import Quickshell.Wayland

PanelWindow {
    id: popups
    required property Appearance theme
    property string popupScreenName: ""
    readonly property ShellScreen popupScreen: Quickshell.screens.find(s => s.name === popupScreenName)
        ?? Quickshell.screens[0] ?? null

    screen: popupScreen
    visible: cardRepeater.count > 0
    color: "transparent"
    anchors { top: true; right: true }
    margins { top: 10; right: 12 }
    exclusiveZone: 0
    implicitWidth: Math.min(360, (popupScreen?.width ?? 384) - 24)
    implicitHeight: Math.max(1, Math.min(cards.implicitHeight, (popupScreen?.height ?? 900) - 64, 420))
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "monokai-notifications"

    NotificationServer {
        id: server
        actionsSupported: true
        onNotification: notification => {
            if (cardRepeater.count === 0)
                popups.popupScreenName = Quickshell.screens.find(s => Hyprland.monitorFor(s)?.focused)?.name ?? "";
            notification.tracked = true;
        }
    }

    component LabelText: Text {
        font.family: "JetBrainsMono Nerd Font"
        textFormat: Text.PlainText
        color: popups.theme.foreground
    }

    component CardButton: Button {
        id: button
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 12
        hoverEnabled: true
        background: Rectangle {
            radius: 6
            color: button.hovered ? popups.theme.surface : "transparent"
        }
        contentItem: LabelText {
            text: button.text
            font: button.font
            color: button.hovered ? popups.theme.accent : popups.theme.muted
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
    }

    Flickable {
        anchors.fill: parent
        contentHeight: cards.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        flickableDirection: Flickable.VerticalFlick

        Column {
            id: cards
            width: popups.width
            spacing: 8

            Repeater {
                id: cardRepeater
                model: server.trackedNotifications

                Rectangle {
                    id: card
                    required property Notification modelData
                    readonly property bool critical: modelData.urgency === NotificationUrgency.Critical

                    width: cards.width
                    height: content.implicitHeight + 24
                    radius: 10
                    color: popups.theme.background
                    border.color: critical ? popups.theme.critical : popups.theme.border

                    HoverHandler { id: hover }

                    Timer {
                        id: expiration
                        // Notify supplies milliseconds. Use 5 seconds for the default timeout.
                        interval: card.modelData.expireTimeout > 0 ? card.modelData.expireTimeout : 5000
                        running: !hover.hovered && !card.critical && card.modelData.expireTimeout !== 0
                        onTriggered: card.modelData.expire()
                    }

                    Connections {
                        target: card.modelData

                        function onSummaryChanged() {
                            if (expiration.running)
                                expiration.restart();
                        }

                        function onBodyChanged() {
                            if (expiration.running)
                                expiration.restart();
                        }
                    }

                    ColumnLayout {
                        id: content
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 5

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            LabelText {
                                Layout.fillWidth: true
                                text: card.modelData.appName
                                font.pixelSize: 11
                                color: card.critical ? popups.theme.critical : popups.theme.accent
                                elide: Text.ElideRight
                            }

                            CardButton {
                                Layout.preferredWidth: 24
                                Layout.preferredHeight: 22
                                text: "×"
                                Accessible.name: "Dismiss notification"
                                onClicked: card.modelData.dismiss()
                            }
                        }

                        LabelText {
                            Layout.fillWidth: true
                            visible: text.length > 0
                            text: card.modelData.summary
                            font.pixelSize: 14
                            font.bold: true
                            wrapMode: Text.Wrap
                            maximumLineCount: 2
                            elide: Text.ElideRight
                        }

                        LabelText {
                            Layout.fillWidth: true
                            visible: text.length > 0
                            text: card.modelData.body
                            font.pixelSize: 12
                            color: popups.theme.muted
                            wrapMode: Text.Wrap
                            maximumLineCount: 4
                            elide: Text.ElideRight
                        }

                        Flow {
                            Layout.fillWidth: true
                            visible: actionButtons.count > 0
                            spacing: 6

                            Repeater {
                                id: actionButtons
                                model: card.modelData.actions
                                CardButton {
                                    required property NotificationAction modelData
                                    visible: modelData !== null
                                    width: Math.min(implicitWidth, card.width - 24)
                                    text: modelData?.text || (modelData?.identifier === "default" ? "Open" : modelData?.identifier ?? "")
                                    onClicked: modelData?.invoke()
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
