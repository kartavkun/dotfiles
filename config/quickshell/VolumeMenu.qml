pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire

PopupWindow {
    id: menu

    required property Item trigger
    required property Appearance theme
    required property PwNodeAudio outputAudio

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property var outputs: visible ? Pipewire.nodes.values.filter(node => node?.audio && node.isSink && !node.isStream) : []
    readonly property var inputs: visible ? Pipewire.nodes.values.filter(node => node?.audio && !node.isSink && !node.isStream) : []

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
    }

    PwObjectTracker {
        objects: menu.visible && menu.source ? [menu.source] : []
    }

    component MenuText: Text {
        color: menu.theme.foreground
        font.pixelSize: 13
        textFormat: Text.PlainText
    }

    component MenuButton: Button {
        id: button
        property bool selected: false
        property bool centered: false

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
            font: button.font
            color: button.selected ? menu.theme.accent : menu.theme.foreground
            elide: Text.ElideRight
            horizontalAlignment: button.centered ? Text.AlignHCenter : Text.AlignLeft
            verticalAlignment: Text.AlignVCenter
        }
    }

    component VolumeControl: ColumnLayout {
        id: control
        required property PwNodeAudio audio
        required property string label
        required property string icon
        required property string mutedIcon
        readonly property bool muted: audio?.muted ?? false

        Layout.fillWidth: true
        spacing: 2

        RowLayout {
            Layout.fillWidth: true

            MenuText {
                Layout.fillWidth: true
                text: control.label
                font.bold: true
            }

            MenuText {
                text: Math.round((control.audio?.volume ?? 0) * 100) + "%"
                color: control.muted ? menu.theme.muted : menu.theme.foreground
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            MenuButton {
                Layout.preferredWidth: 34
                centered: true
                selected: control.muted
                text: control.muted ? control.mutedIcon : control.icon
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 17
                enabled: control.audio !== null
                Accessible.name: control.label + (control.muted ? " — unmute" : " — mute")
                onClicked: control.audio.muted = !control.muted
            }

            Slider {
                id: slider
                Layout.fillWidth: true
                implicitHeight: 32
                leftPadding: 2
                rightPadding: 2
                value: control.audio?.volume ?? 0
                stepSize: 0.01
                enabled: control.audio !== null
                Accessible.name: control.label + " volume"
                onMoved: control.audio.volume = value

                background: Rectangle {
                    x: slider.leftPadding
                    y: (slider.height - height) / 2
                    width: slider.availableWidth
                    height: 6
                    radius: 3
                    color: menu.theme.border

                    Rectangle {
                        width: parent.width * slider.position
                        height: parent.height
                        radius: parent.radius
                        color: control.muted ? menu.theme.muted : menu.theme.accent
                    }
                }

                handle: Rectangle {
                    x: slider.leftPadding + slider.visualPosition * (slider.availableWidth - width)
                    y: (slider.height - height) / 2
                    implicitWidth: 15
                    implicitHeight: 15
                    radius: width / 2
                    color: control.muted ? menu.theme.muted : menu.theme.accent
                    border.width: slider.visualFocus ? 2 : 0
                    border.color: menu.theme.foreground
                }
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
            spacing: 11
            Keys.onEscapePressed: menu.visible = false

            Repeater {
                model: ["output", "input"]

                ColumnLayout {
                    id: section
                    required property string modelData
                    readonly property bool input: modelData === "input"
                    readonly property var devices: input ? menu.inputs : menu.outputs
                    readonly property PwNode currentDevice: input ? menu.source : menu.sink

                    Layout.fillWidth: true
                    spacing: 11

                    VolumeControl {
                        visible: audio !== null
                        audio: section.input ? (menu.source?.ready ? menu.source.audio : null) : menu.outputAudio
                        label: section.input ? "Microphone" : "Output volume"
                        icon: section.input ? "󰍬" : "󰕾"
                        mutedIcon: section.input ? "󰍭" : "󰝟"
                    }

                    MenuText {
                        visible: !section.input && !menu.outputs.length && !menu.outputAudio
                        text: Pipewire.ready ? "No audio output available" : "Connecting to PipeWire…"
                        color: menu.theme.muted
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        visible: list.count > 0
                        spacing: 6

                        MenuText {
                            text: section.input ? "Input device" : "Output device"
                            color: menu.theme.muted
                        }

                        ListView {
                            id: list
                            Layout.fillWidth: true
                            Layout.preferredHeight: Math.min(4, count) * 34
                            model: section.devices
                            clip: true
                            boundsBehavior: Flickable.StopAtBounds
                            spacing: 4
                            ScrollBar.vertical: ScrollBar {}

                            delegate: MenuButton {
                                required property PwNode modelData
                                width: list.width - (list.count > 4 ? 10 : 0)
                                height: 30
                                selected: modelData !== null && modelData === section.currentDevice
                                enabled: modelData !== null
                                text: modelData?.description || modelData?.nickname || modelData?.name || ""
                                Accessible.description: (selected ? "Current " : "Set as ") + section.modelData + " device"
                                onClicked: {
                                    if (!modelData)
                                        return;
                                    if (section.input)
                                        Pipewire.preferredDefaultAudioSource = modelData;
                                    else
                                        Pipewire.preferredDefaultAudioSink = modelData;
                                }
                            }
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: menu.theme.border
            }

            MenuButton {
                Layout.fillWidth: true
                text: "Open audio settings"
                onClicked: {
                    menu.visible = false;
                    Quickshell.execDetached(["pavucontrol"]);
                }
            }
        }
    }
}
