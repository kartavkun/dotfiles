import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: usage

    property var limits: []
    property bool stale: false
    readonly property bool refreshing: server.running
    readonly property int remaining: limits.length ? Math.min(...limits.map(limit => limit.remaining)) : -1

    function refresh() {
        if (!server.running) {
            deadline.restart();
            server.running = true;
        }
    }

    function duration(minutes) {
        if (minutes && minutes % 1440 === 0)
            return minutes / 1440 + "d";
        if (minutes && minutes % 60 === 0)
            return minutes / 60 + "h";
        return minutes ? minutes + "m" : "";
    }

    function acceptLimits(result) {
        const buckets = result.rateLimitsByLimitId ?? {};
        const snapshots = Object.keys(buckets).length ? Object.entries(buckets) : [["codex", result.rateLimits]];
        const rows = [];
        for (const [id, bucket] of snapshots) {
            if (!bucket)
                continue;

            const label = bucket.limitName || (id === "codex" ? "Codex" : id);
            for (const [name, window] of [["primary", bucket.primary], ["secondary", bucket.secondary]]) {
                if (Number.isFinite(window?.usedPercent))
                    rows.push({
                        name: label + " " + (duration(window.windowDurationMins) || name),
                        remaining: Math.max(0, Math.min(100, 100 - window.usedPercent)),
                        minutes: window.windowDurationMins,
                        resetsAt: window.resetsAt
                    });
            }
            const spend = bucket.individualLimit;
            if (Number.isFinite(spend?.remainingPercent))
                rows.push({
                    name: label + " spend",
                    remaining: spend.remainingPercent,
                    resetsAt: spend.resetsAt
                });
        }
        limits = rows;
        stale = false;
    }

    Process {
        id: server
        command: ["codex", "app-server"]
        stdinEnabled: true

        onStarted: write(JSON.stringify({
            id: 1,
            method: "initialize",
            params: {
                clientInfo: {
                    name: "quickshell-usage",
                    version: "1.0"
                }
            }
        }) + "\n")

        onExited: {
            if (deadline.running) {
                deadline.stop();
                usage.stale = true;
            }
        }

        stdout: SplitParser {
            onRead: line => {
                let message;
                try {
                    message = JSON.parse(line);
                } catch (_) {
                    return;
                }
                if (message.id === 1 && message.result) {
                    server.write('{"method":"initialized"}\n' + '{"id":2,"method":"account/rateLimits/read"}\n');
                } else if (message.id === 2 || (message.id === 1 && message.error)) {
                    deadline.stop();
                    if (message.result)
                        usage.acceptLimits(message.result);
                    else
                        usage.stale = true;
                    server.running = false;
                }
            }
        }
    }

    Timer {
        id: deadline
        interval: 15000
        onTriggered: {
            usage.stale = true;
            server.running = false;
        }
    }

    Timer {
        interval: 300000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: usage.refresh()
    }
}
