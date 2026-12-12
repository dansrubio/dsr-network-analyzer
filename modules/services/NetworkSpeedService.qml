/*
 * File: NetworkSpeedService.qml
 *
 * Description:
 * Polls dgop for real-time network transfer rates and exposes
 * aggregated download (rx) and upload (tx) speeds.
 *
 * Responsibilities:
 * - Execute `dgop net-rate --json` periodically.
 * - Parse JSON output and sum rates across interfaces.
 * - Emit speed updates to the UI.
 *
 * Dependencies:
 * - dgop (external binary)
 */

import QtQuick
import qs.Common
import qs.Services

QtObject {
    id: root

    property var speed: ({ rx: 0, tx: 0 })
    property bool running: false

    function refresh() {
        if (!running) return;

        Proc.runCommand("networkSpeed", ["dgop", "net-rate", "--json"], (stdout, exitCode) => {
            if (exitCode !== 0) {
                console.warn("NetworkSpeedService: dgop failed with exit code", exitCode);
                return;
            }
            try {
                const data = JSON.parse(stdout);
                let rx = 0, tx = 0;
                for (const iface of (data.interfaces || [])) {
                    rx += iface.rxrate || 0;
                    tx += iface.txrate || 0;
                }
                root.speed = { rx, tx };
            } catch (e) {
                console.warn("NetworkSpeedService: failed to parse dgop output", e);
            }
        });
    }

    property var timer: Timer {
        interval: 3000
        running: root.running
        repeat: true
        onTriggered: root.refresh()
    }

    Component.onCompleted: {
        running = true;
    }
}