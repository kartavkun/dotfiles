pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire

StatusButton {
    id: widget

    readonly property var players: Mpris.players.values.filter(player => player.canControl && player.dbusName !== "org.mpris.MediaPlayer2.playerctld")
    readonly property MprisPlayer playingPlayer: players.find(player => player.isPlaying) ?? null
    property MprisPlayer lastPlayingPlayer: null
    readonly property MprisPlayer player: playingPlayer ?? (players.includes(lastPlayingPlayer) ? lastPlayingPlayer : players[0] ?? null)
    readonly property string title: player?.trackTitle || player?.identity || "Media"

    // Chromium publishes a Volume property without controlling the audio through it.
    readonly property string browserPid: player?.dbusName.match(/^org\.mpris\.MediaPlayer2\.chromium\.instance([0-9]+)$/)?.[1] ?? ""
    readonly property var playbackStreams: popup.visible && browserPid
        ? Pipewire.nodes.values.filter(node => node.isStream && node.isSink && node.audio)
        : []
    property var processParents: new Map()
    readonly property var browserAudio: playbackStreams.filter(node => {
        if (!node.ready || !node.audio.volumes.length)
            return false;
        const pid = String(node.properties["application.process.id"] ?? "");
        // shortcut: Chromium's audio service is a direct child, follow ancestors if it moves deeper.
        return pid === browserPid || processParents.get(pid) === browserPid;
    }).map(node => node.audio)

    onPlaybackStreamsChanged: refreshProcesses.restart()
    onPlayingPlayerChanged: {
        if (playingPlayer)
            lastPlayingPlayer = playingPlayer;
    }

    visible: player !== null
    glyph: "󰎈"
    indicatorActive: player?.isPlaying ?? false
    highlighted: popup.visible
    Accessible.name: "Media controls"
    Accessible.description: title
    onClicked: popup.visible = !popup.visible
    onVisibleChanged: {
        if (!visible)
            popup.visible = false;
    }

    PwObjectTracker {
        objects: widget.playbackStreams
    }

    Timer {
        id: refreshProcesses
        interval: 50
        onTriggered: {
            if (!widget.playbackStreams.length)
                return;
            if (readProcesses.running)
                restart();
            else
                readProcesses.running = true;
        }
    }

    Process {
        id: readProcesses
        command: ["ps", "-e", "-o", "pid=,ppid="]
        stdout: StdioCollector {
            onStreamFinished: widget.processParents = new Map(text.trim().split("\n").map(line => line.trim().split(/\s+/)))
        }
    }

    PopupWindow {
        id: popup
        visible: false
        anchor.item: widget
        anchor.edges: Edges.Bottom | Edges.Right
        anchor.gravity: Edges.Bottom | Edges.Left
        implicitWidth: 280
        implicitHeight: body.implicitHeight + 28
        color: "transparent"
        grabFocus: true

        onVisibleChanged: {
            if (visible)
                body.forceActiveFocus();
        }

        Rectangle {
            anchors.fill: parent
            color: widget.theme.background
            border.color: widget.theme.border
            radius: 10

            ColumnLayout {
                id: body
                anchors.fill: parent
                anchors.margins: 14
                spacing: 6
                Keys.onEscapePressed: popup.visible = false

                Image {
                    Layout.fillWidth: true
                    Layout.preferredHeight: body.width
                    visible: status === Image.Ready
                    source: popup.visible ? widget.player?.trackArtUrl || "" : ""
                    sourceSize: Qt.size(512, 512)
                    asynchronous: true
                    fillMode: Image.PreserveAspectCrop
                    clip: true
                }

                Text {
                    Layout.fillWidth: true
                    text: widget.title
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: widget.theme.foreground
                    font.pixelSize: 14
                    font.bold: true
                }

                Text {
                    Layout.fillWidth: true
                    visible: text.length > 0
                    text: widget.player?.trackArtist || (widget.player?.trackTitle ? widget.player.identity : "")
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: widget.theme.muted
                    font.pixelSize: 13
                }

                RowLayout {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: 16

                    StatusButton {
                        theme: widget.theme
                        glyph: "󰒮"
                        indicatorActive: enabled
                        enabled: widget.player?.canGoPrevious ?? false
                        Accessible.name: "Previous track"
                        onClicked: widget.player?.previous()
                    }

                    StatusButton {
                        theme: widget.theme
                        glyph: widget.indicatorActive ? "󰏤" : "󰐊"
                        indicatorActive: enabled
                        enabled: widget.player?.canTogglePlaying ?? false
                        Accessible.name: widget.indicatorActive ? "Pause" : "Play"
                        onClicked: widget.player?.togglePlaying()
                    }

                    StatusButton {
                        theme: widget.theme
                        glyph: "󰒭"
                        indicatorActive: enabled
                        enabled: widget.player?.canGoNext ?? false
                        Accessible.name: "Next track"
                        onClicked: widget.player?.next()
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    visible: widget.browserPid ? widget.browserAudio.length > 0 : (widget.player?.volumeSupported ?? false)

                    Slider {
                        id: volume
                        Layout.fillWidth: true
                        value: widget.browserPid ? (widget.browserAudio[0]?.volume ?? 0) : (widget.player?.volume ?? 0)
                        stepSize: 0.01
                        palette.window: widget.theme.accent
                        palette.light: widget.theme.accent
                        palette.dark: widget.theme.accent
                        palette.mid: widget.theme.border
                        palette.midlight: widget.theme.border
                        palette.highlight: widget.theme.foreground
                        Accessible.name: "Player volume"
                        onMoved: {
                            if (widget.browserPid) {
                                for (const audio of widget.browserAudio)
                                    audio.volume = value;
                            } else if (widget.player?.volumeSupported) {
                                widget.player.volume = value;
                            }
                        }
                    }

                    Text {
                        Layout.minimumWidth: 50
                        horizontalAlignment: Text.AlignRight
                        text: "󰕾 " + Math.round(volume.value * 100) + "%"
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 13
                        color: widget.theme.foreground
                    }
                }
            }
        }
    }
}
