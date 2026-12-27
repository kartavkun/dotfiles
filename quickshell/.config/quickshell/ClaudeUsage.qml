import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: usage

    property var limits: []
    property bool stale: false
    readonly property bool refreshing: request.running
    readonly property int remaining: limits.length ? Math.min(...limits.map(limit => limit.remaining)) : -1

    function refresh() {
        if (!request.running) {
            deadline.restart();
            request.running = true;
        }
    }

    function epochSeconds(value) {
        if (value === null || value === undefined || value === "")
            return null;
        const parsed = typeof value === "number" ? value * 1000 : Date.parse(value);
        return Number.isFinite(parsed) ? Math.floor(parsed / 1000) : null;
    }

    function windowMinutes(kind) {
        if (kind === "session")
            return 300;
        if (String(kind).startsWith("weekly"))
            return 10080;
        return null;
    }

    function limitName(limit) {
        const names = {
            session: "5-hour",
            weekly_all: "Weekly",
            weekly_opus: "Weekly Opus",
            weekly_sonnet: "Weekly Sonnet"
        };
        const base = names[limit.kind] || String(limit.kind || "Limit").replace(/_/g, " ").replace(/^\w/, letter => letter.toUpperCase());
        const scope = typeof limit.scope === "string" ? limit.scope : limit.scope?.display_name || limit.scope?.name;
        return scope ? base + " · " + scope : base;
    }

    function makeRow(name, usedPercent, minutes, resetsAt) {
        const used = Number(usedPercent);
        if (!Number.isFinite(used))
            return null;
        return {
            name,
            remaining: Math.max(0, Math.min(100, 100 - used)),
            minutes,
            resetsAt: epochSeconds(resetsAt)
        };
    }

    function acceptUsage(result) {
        const rows = [];
        if (Array.isArray(result?.limits)) {
            for (const limit of result.limits) {
                if (!limit)
                    continue;
                const used = Number.isFinite(limit.percent_precise) ? limit.percent_precise : limit.percent;
                const row = makeRow(limitName(limit), used, windowMinutes(limit.kind), limit.resets_at);
                if (row)
                    rows.push(row);
            }
        }
        if (!rows.length) {
            for (const [name, window, minutes] of [["5-hour", result?.five_hour, 300], ["Weekly", result?.seven_day, 10080]]) {
                if (!window)
                    continue;
                const used = Number.isFinite(window.utilization_precise) ? window.utilization_precise : window.utilization;
                const row = makeRow(name, used, minutes, window.resets_at);
                if (row)
                    rows.push(row);
            }
        }
        limits = rows;
        stale = false;
    }

    Process {
        id: request
        command: ["sh", Quickshell.shellDir + "/claude-usage.sh"]

        onExited: (exitCode, exitStatus) => {
            deadline.stop();
            if (exitCode !== 0 || exitStatus !== 0)
                usage.stale = true;
        }

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    usage.acceptUsage(JSON.parse(text));
                } catch (_) {
                    usage.stale = true;
                }
            }
        }
    }

    Timer {
        id: deadline
        interval: 15000
        onTriggered: {
            usage.stale = true;
            request.running = false;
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
