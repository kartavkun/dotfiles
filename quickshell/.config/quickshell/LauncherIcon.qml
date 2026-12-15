pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: slot
    required property var entry
    implicitWidth: 28
    implicitHeight: 28

    readonly property string preview: {
        if (entry.kind === "clipboard")
            return entry.media ? "clipboard" : "";
        if (entry.kind !== "file" || entry.directory) return "";
        if (/\.(avif|bmp|gif|ico|jpeg|jpg|png|svg|tif|tiff|webp)$/i.test(entry.title))
            return "image";
        if (/\.(avi|flv|heic|m2ts|m4v|mkv|mov|mp4|mpeg|mpg|mts|ogv|ts|webm|wmv)$/i.test(entry.title))
            return "file";
        return "";
    }
    readonly property bool needsThumbnail: preview === "clipboard" || preview === "file"

    function fileUrl(path) {
        return "file://" + path.split("/").map(encodeURIComponent).join("/");
    }

    Image {
        id: icon
        anchors.fill: parent
        asynchronous: true
        fillMode: Image.PreserveAspectFit
        sourceSize: Qt.size(56, 56)
        visible: status === Image.Ready
        source: {
            if (slot.needsThumbnail) return "";
            if (slot.preview === "image") return slot.fileUrl(slot.entry.path);
            const name = slot.entry.icon;
            if (!name) return "";
            if (name.startsWith("/")) return slot.fileUrl(name);
            return Quickshell.hasThemeIcon(name) ? Quickshell.iconPath(name) : "";
        }
    }

    // A fresh loader keeps old thumbnails from being reused across search results.
    Loader {
        anchors.fill: parent
        active: slot.needsThumbnail
        sourceComponent: Image {
            id: thumbnail
            asynchronous: true
            cache: false
            fillMode: Image.PreserveAspectFit
            visible: status === Image.Ready

            Timer {
                interval: 150
                running: true
                onTriggered: generate.running = true
            }

            Process {
                id: generate
                command: ["sh", Quickshell.shellDir + "/launcher-thumbnail.sh",
                    slot.preview, slot.preview === "file" ? slot.entry.path : slot.entry.value]
                stdout: StdioCollector {
                    onStreamFinished: {
                        if (text) thumbnail.source = "data:image/png;base64," + text;
                    }
                }
            }
        }
    }
}
