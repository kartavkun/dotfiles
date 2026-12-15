pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: sources
    readonly property string home: Quickshell.env("HOME")
    readonly property var currencies: ["USD", "EUR", "RUB", "UAH", "BYN", "KZT", "TRY"]

    property var files: []
    property var clipboard: []
    property bool clipboardEnabled: false
    property bool clipboardFailed: false
    property var rates: ({})
    property string ratesSource: ""
    property double filesUpdated: 0
    property double ratesUpdated: 0
    property double ratesAttempted: 0
    readonly property bool scanning: scan.running
    readonly property bool loadingClipboard: readClipboard.running
    readonly property bool loadingRates: fetchRates.running

    function refreshFiles() {
        if (home && Date.now() - filesUpdated > 60000)
            scan.running = true;
    }

    function refreshClipboard() {
        if (readClipboard.running) return;
        clipboardFailed = false;
        readClipboard.running = true;
    }

    function refreshRates() {
        const now = Date.now();
        if (!fetchRates.running && now - ratesUpdated > 3600000 && now - ratesAttempted > 10000) {
            ratesAttempted = now;
            fetchRates.running = true;
        }
    }

    function currencyResults(amount, base) {
        const from = rates[base];
        if (!from || !Number.isFinite(amount)) return [];
        const results = [];
        for (const code of currencies) {
            const target = rates[code];
            if (code === base || !target) continue;
            const converted = amount * target.rate / from.rate;
            if (!Number.isFinite(converted)) continue;
            const dates = [from.date, target.date].filter(Boolean).sort();
            const value = converted.toFixed(2) + " " + code;
            const detail = [ratesSource, dates[0]].filter(Boolean).join(" · ");
            results.push({ kind: "copy", title: value, detail, value });
        }
        return results;
    }

    Process {
        id: scan
        command: ["find", sources.home, "-mindepth", "1",
            "(", "-name", ".*", "-o", "-name", "node_modules", ")", "-prune", "-o",
            "(", "-type", "f", "-o", "-type", "d", "-o", "-xtype", "f", "-o", "-xtype", "d", ")",
            "-printf", "%Y%p\\0"]
        stdout: StdioCollector {
            onStreamFinished: {
                sources.files = text.split("\u0000").filter(Boolean).map(record => {
                    const path = record.slice(1);
                    const directory = record[0] === "d";
                    const title = path.slice(path.lastIndexOf("/") + 1);
                    const detail = "~" + path.slice(sources.home.length, path.lastIndexOf("/"));
                    return { kind: "file", path, directory, title, detail,
                        search: path.slice(sources.home.length + 1).toLowerCase(),
                        icon: directory ? "folder" : "text-x-generic" };
                });
                sources.filesUpdated = Date.now();
            }
        }
    }

    Process {
        id: readClipboard
        command: ["cliphist", "list"]
        onExited: (exitCode, exitStatus) => {
            sources.clipboardFailed = exitCode !== 0 || exitStatus !== 0;
            if (sources.clipboardFailed)
                console.warn("Launcher: cliphist list failed (exit code", exitCode, ")");
        }
        stdout: StdioCollector {
            onStreamFinished: {
                if (!sources.clipboardEnabled) return;
                const entries = [];
                for (const line of text.split("\n")) {
                    const match = line.match(/^([0-9]+)\t([\s\S]*)$/);
                    if (match) entries.push({
                        kind: "clipboard", title: match[2] || "Запись буфера",
                        value: match[1], icon: "edit-paste",
                        media: /^\[\[ binary data .*\s(?:avif|bmp|gif|heic|jpe?g|png|tiff?|webp|mp4|mov|webm|mkv)(?:\s|\])/i.test(match[2])
                    });
                }
                sources.clipboard = entries;
            }
        }
    }

    Process {
        id: fetchRates
        command: ["sh", Quickshell.shellDir + "/launcher-rates.sh"]
        onExited: (code, status) => {
            if (code === 0 && status === 0) sources.ratesUpdated = Date.now();
            else console.warn("Launcher: could not refresh reference exchange rates");
        }
        stdout: SplitParser {
            onRead: data => {
                try {
                    const snapshot = JSON.parse(data);
                    if (!sources.currencies.every(code =>
                        Number.isFinite(snapshot.rates?.[code]?.rate) && snapshot.rates[code].rate > 0))
                        return;
                    sources.ratesSource = snapshot.source ?? "";
                    sources.rates = snapshot.rates;
                } catch (_) {
                    // A corrupt cache must not replace the last good snapshot.
                }
            }
        }
    }
}
