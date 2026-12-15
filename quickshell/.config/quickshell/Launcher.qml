pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import "LauncherSearch.js" as Search

PanelWindow {
    id: launcher
    required property Appearance theme

    visible: false
    color: "transparent"
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace: "app-launcher"

    property int mode: 0
    readonly property string query: search.text.trim()
    property string fileQuery: ""
    readonly property var currency: mode === 0
        ? query.match(/^([+-]?(?:\d+(?:[.,]\d+)?|[.,]\d+))\s*(USD|EUR|RUB|UAH|BYN|KZT|TRY)$/i)
        : null
    readonly property var calculation: mode === 0 && !currency ? Search.calculate(query) : null
    readonly property bool expanded: mode !== 0 || query !== ""
    readonly property var modes: ["", "Приложения", "Файлы", "Буфер обмена"]

    LauncherSources {
        id: sources
        clipboardEnabled: launcher.visible && launcher.mode === 3
        onClipboardEnabledChanged: {
            if (clipboardEnabled) refreshClipboard();
            else clipboard = [];
        }
    }

    IpcHandler {
        target: "launcher"

        function toggle(): void {
            if (launcher.visible) {
                launcher.visible = false;
                return;
            }
            launcher.screen = Quickshell.screens.find(s => Hyprland.monitorFor(s)?.focused)
                ?? Quickshell.screens[0];
            launcher.visible = true;
        }
    }

    onVisibleChanged: {
        if (visible) {
            mode = 0;
            search.clear();
            search.forceActiveFocus();
            sources.refreshFiles();
        }
    }

    onQueryChanged: fileDelay.restart()
    onCurrencyChanged: {
        if (currency) sources.refreshRates();
    }

    Timer {
        id: fileDelay
        interval: 100
        onTriggered: launcher.fileQuery = launcher.query
    }

    function switchMode(next) {
        const target = mode === next ? 0 : next;
        if (target === 3) search.clear();
        mode = target;
        if (mode === 2) sources.refreshFiles();
        search.forceActiveFocus();
    }

    Shortcut {
        sequence: "Alt+1"
        enabled: launcher.visible
        onActivated: launcher.switchMode(1)
    }

    Shortcut {
        sequence: "Alt+2"
        enabled: launcher.visible
        onActivated: launcher.switchMode(2)
    }

    Shortcut {
        sequence: "Alt+3"
        enabled: launcher.visible
        onActivated: launcher.switchMode(3)
    }

    function activate(entry) {
        if (!entry) return;
        visible = false;
        switch (entry.kind) {
        case "app":
            entry.application.execute();
            break;
        case "file":
            Quickshell.execDetached(["xdg-open", entry.path]);
            break;
        case "clipboard":
            Quickshell.execDetached(["sh", "-c", 'cliphist decode "$1" | wl-copy', "launcher", entry.value]);
            break;
        case "copy":
            Quickshell.execDetached(["wl-copy", "--", entry.value]);
            break;
        }
    }

    function applications(limit) {
        const words = Search.terms(query);
        const needle = query.toLowerCase();
        return DesktopEntries.applications.values.filter(app => {
            const fields = [app.name, app.genericName, app.id, ...app.keywords].join(" ").toLowerCase();
            return words.every(word => fields.includes(word));
        }).sort((a, b) => Search.rank(needle, a.name) - Search.rank(needle, b.name)
            || a.name.localeCompare(b.name)).slice(0, limit).map(app => ({
                kind: "app", application: app, title: app.name, icon: app.icon
            }));
    }

    readonly property var matches: {
        if (!visible || !expanded) return [];
        if (currency) return sources.currencyResults(Number(currency[1].replace(",", ".")), currency[2].toUpperCase());
        if (calculation !== null) return [{ kind: "copy", title: calculation,
            value: calculation, detail: "Enter — скопировать", icon: "accessories-calculator" }];
        if (mode === 1) return applications(Infinity);
        if (mode === 3) {
            const words = Search.terms(query);
            return sources.clipboard.filter(entry => {
                const title = entry.title.toLowerCase();
                return words.every(word => title.includes(word));
            });
        }
        const files = query === fileQuery
            ? Search.files(sources.files, query, mode === 2 ? 150 : 18) : [];
        if (mode === 2) return files;
        const needle = query.toLowerCase();
        return applications(8).concat(files).sort((a, b) =>
            Search.rank(needle, a.title) - Search.rank(needle, b.title));
    }

    readonly property string status: {
        if (currency) return sources.loadingRates ? "Загружаю курсы…" : "Курсы валют недоступны";
        if (mode === 3 && sources.loadingClipboard) return "Загружаю историю…";
        if (mode === 3 && sources.clipboardFailed) return "Не удалось прочитать историю буфера";
        if ((mode === 0 || mode === 2) && (sources.scanning || query !== fileQuery))
            return "Ищу файлы…";
        if (mode === 3 && !query) return "История буфера пуста";
        return "Ничего не найдено";
    }

    MouseArea {
        anchors.fill: parent
        onClicked: launcher.visible = false
    }

    Rectangle {
        id: panel
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.max(12, Math.min(Math.round(parent.height * 0.23), parent.height - height - 12))
        width: Math.min(620, parent.width - 24)
        height: 56 + (launcher.expanded ? Math.min(Math.max(0, parent.height - 80), 414,
            launcher.mode ? 414 : Math.max(54, results.contentHeight + 16)) : 0)
        color: launcher.theme.background
        border.color: launcher.theme.border
        radius: 10
        clip: true

        MouseArea { anchors.fill: parent }

        ColumnLayout {
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            spacing: 0

            RowLayout {
                Layout.fillWidth: true
                Layout.preferredHeight: 56
                spacing: 12

                Text {
                    text: ""
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 19
                    color: launcher.theme.accent
                }

                TextInput {
                    id: search
                    Layout.fillWidth: true
                    clip: true
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 17
                    color: launcher.theme.foreground
                    selectionColor: launcher.theme.accent
                    selectedTextColor: launcher.theme.background
                    selectByMouse: true
                    Keys.onEscapePressed: launcher.visible = false
                    Keys.onUpPressed: results.decrementCurrentIndex()
                    Keys.onDownPressed: results.incrementCurrentIndex()
                    onAccepted: launcher.activate(launcher.matches[results.currentIndex])

                    Text {
                        visible: !search.text && !search.preeditText
                        text: launcher.mode ? "Поиск · " + launcher.modes[launcher.mode] : "Поиск"
                        font: search.font
                        color: launcher.theme.muted
                    }
                }

                RowLayout {
                    spacing: 4
                    Repeater {
                        model: 3
                        delegate: Rectangle {
                            id: button
                            required property int index
                            implicitWidth: shortcutText.implicitWidth + 12
                            implicitHeight: 25
                            radius: 5
                            color: launcher.mode === index + 1 || buttonHover.hovered
                                ? launcher.theme.surface : "transparent"
                            Text {
                                id: shortcutText
                                anchors.centerIn: parent
                                text: "Alt+" + (button.index + 1)
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 11
                                color: launcher.mode === button.index + 1 ? launcher.theme.accent : launcher.theme.muted
                            }
                            HoverHandler { id: buttonHover }
                            TapHandler { onTapped: launcher.switchMode(button.index + 1) }
                        }
                    }
                }
            }

            Rectangle {
                visible: launcher.expanded
                Layout.fillWidth: true
                implicitHeight: 1
                color: launcher.theme.border
            }

            Item {
                visible: launcher.expanded
                Layout.fillWidth: true
                Layout.fillHeight: true

                Text {
                    anchors.centerIn: parent
                    visible: !results.count
                    text: launcher.status
                    color: launcher.theme.muted
                }

                ListView {
                    id: results
                    anchors.fill: parent
                    anchors.topMargin: 6
                    anchors.bottomMargin: 6
                    clip: true
                    spacing: 3
                    keyNavigationWraps: true
                    highlightMoveDuration: 0
                    model: launcher.matches
                    onModelChanged: {
                        currentIndex = model.length ? 0 : -1;
                        positionViewAtBeginning();
                    }

                    delegate: Rectangle {
                        id: row
                        required property var modelData
                        width: results.width
                        height: modelData.detail ? 49 : 40
                        radius: 6
                        color: ListView.isCurrentItem || hover.hovered ? launcher.theme.surface : "transparent"
                        border.color: ListView.isCurrentItem ? launcher.theme.accent : "transparent"

                        HoverHandler { id: hover }
                        TapHandler { onTapped: launcher.activate(row.modelData) }

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            spacing: 11

                            LauncherIcon { entry: row.modelData }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 1
                                Text {
                                    Layout.fillWidth: true
                                    text: row.modelData.title
                                    textFormat: Text.PlainText
                                    elide: Text.ElideRight
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: 14
                                    color: row.ListView.isCurrentItem ? launcher.theme.accent : launcher.theme.foreground
                                }
                                Text {
                                    visible: Boolean(row.modelData.detail)
                                    Layout.fillWidth: true
                                    text: row.modelData.detail ?? ""
                                    textFormat: Text.PlainText
                                    elide: Text.ElideMiddle
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: 11
                                    color: launcher.theme.muted
                                }
                            }

                            Text {
                                visible: row.ListView.isCurrentItem
                                text: "↵"
                                color: launcher.theme.accent
                                font.pixelSize: 17
                            }
                        }
                    }
                }
            }
        }
    }
}
