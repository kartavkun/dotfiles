pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: network

    property bool ready: false
    property bool wifiHardware: false
    property bool wifiRadio: false
    property var devices: []
    property var accessPoints: []
    property string scanError: ""
    property string actionError: ""

    readonly property bool wifiAvailable: ready && wifiHardware && devices.some(device => device[1] === "wifi")
    readonly property bool wifiEnabled: wifiAvailable && wifiRadio
    readonly property var wired: connectedDevice("ethernet")
    readonly property var wireless: connectedDevice("wifi")
    readonly property string wirelessProfile: wireless ? wireless[0] + ":" + wireless[3] : ""
    readonly property bool scanning: scan.running
    readonly property bool busy: action.running
    readonly property string status: !ready ? "NetworkManager unavailable" : [
        wired ? "Ethernet · " + wired[3] : "",
        wireless ? "Wi-Fi · " + wireless[3] : ""
    ].filter(Boolean).join("\n") || "Disconnected"

    function connectedDevice(type) {
        return ready ? devices.find(device => device[1] === type && device[2].startsWith("connected")) ?? null : null;
    }

    function fields(line) {
        // A colon or backslash inside an nmcli field is escaped.
        const row = line + ":";
        const pattern = /((?:\\.|[^:\\])*):/g;
        const values = [];
        let match;
        while ((match = pattern.exec(row)) !== null)
            values.push(match[1].replace(/\\([:\\])/g, "$1"));
        return values;
    }

    function scanWifi(rescan) {
        if (wifiEnabled && !scan.running)
            scan.exec(["nmcli", "--wait", "10", "-t", "-f", "IN-USE,BSSID,SIGNAL,SECURITY,SSID", "device", "wifi", "list", "--rescan", rescan]);
    }

    function run(args, askForPassword = false) {
        if (!ready || busy)
            return;
        actionError = "";
        action.askForPassword = askForPassword;
        action.exec(["nmcli", "--wait", "30", ...args]);
    }

    onWifiEnabledChanged: {
        if (wifiEnabled) {
            scanWifi("no");
        } else {
            accessPoints = [];
            scanError = "";
        }
    }

    onWirelessProfileChanged: scanWifi("no")

    Timer {
        interval: 4000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: readStatus.running = true
    }

    Process {
        id: readStatus
        environment: ({ LC_ALL: "C" })
        command: ["sh", "-c", "nmcli -t -f WIFI-HW,WIFI general status && nmcli -t -f DEVICE,TYPE,STATE,CONNECTION device status"]
        stdout: StdioCollector {
            id: statusOutput
        }
        onExited: exitCode => {
            const [radio, ...lines] = statusOutput.text.split("\n");
            const [hardware, wifi] = network.fields(radio);
            network.wifiHardware = hardware === "enabled";
            network.wifiRadio = wifi === "enabled";
            network.devices = lines.filter(Boolean).map(network.fields);
            network.ready = exitCode === 0;
        }
    }

    Process {
        id: scan
        environment: ({ LC_ALL: "C" })
        stdout: StdioCollector {
            id: scanOutput
        }
        stderr: StdioCollector {
            id: scanErrors
        }
        onExited: exitCode => {
            if (!network.wifiEnabled)
                return;
            network.scanError = exitCode === 0 ? "" : scanErrors.text.trim() || "Wi-Fi scan failed";
            if (exitCode !== 0)
                return;

            const points = scanOutput.text.split("\n").map(network.fields)
                .filter(row => row.length === 5 && row[4])
                .map(([inUse, bssid, signal, security, ssid]) => ({
                    active: inUse === "*", bssid, signal: Number(signal), security: security === "--" ? "" : security, ssid
                }))
                .sort((a, b) => Number(b.active) - Number(a.active) || b.signal - a.signal);
            const unique = new Map();
            for (const ap of points) {
                const key = JSON.stringify([ap.ssid, ap.security]);
                if (!unique.has(key))
                    unique.set(key, ap);
            }
            network.accessPoints = Array.from(unique.values());
        }
    }

    Process {
        id: action
        property bool askForPassword: false
        environment: ({ LC_ALL: "C" })
        stderr: StdioCollector {
            id: actionErrors
        }
        onExited: exitCode => {
            const error = actionErrors.text.trim();
            if (exitCode !== 0) {
                if (askForPassword && /password|secrets|psk/i.test(error))
                    Quickshell.execDetached(["kitty", "--hold", "nmcli", "--ask", ...command.slice(3)]);
                else
                    network.actionError = error || "Network action failed";
            }
            readStatus.running = true;
            network.scanWifi("no");
        }
    }
}
