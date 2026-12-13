/*
 * File: NetworkSpeedService.qml
 *
 * Description:
 * Reads /proc/net/dev directly and computes rx/tx rates from the
 * delta between consecutive samples. Independent of dgop and of
 * any shell-specific service.
 *
 * Responsibilities:
 * - Poll /proc/net/dev every 2 seconds.
 * - Compute per-second byte rates for all non-loopback interfaces.
 * - Expose the aggregated result as { rx, tx }.
 *
 * Dependencies:
 * - /proc/net/dev (Linux kernel)
 */

import QtQuick
import qs.Common

QtObject {
    id: root

    // ── Estado público ──────────────────────────────────────────────
    property var speed: ({ rx: 0, tx: 0 })
    property bool hasError: false
    property string errorMessage: ""

    // ── Estado interno ──────────────────────────────────────────────
    property real _prevRx: -1
    property real _prevTx: -1
    property real _prevTime: 0

    // ── Lectura y cálculo ───────────────────────────────────────────
    function _sample() {
        Proc.runCommand("netDev", ["cat", "/proc/net/dev"], (stdout, exitCode) => {
            // Bloque: errores de lectura
            if (exitCode !== 0) {
                hasError = true;
                errorMessage = "No se pudo leer /proc/net/dev";
                return;
            }

            // Bloque: parseo del archivo
            let rx = 0;
            let tx = 0;
            const lines = stdout.split("\n");

            for (let i = 2; i < lines.length; i++) {
                const line = lines[i].trim();
                if (line === "") continue;

                const colon = line.indexOf(":");
                if (colon < 0) continue;

                const iface = line.substring(0, colon).trim();
                if (iface === "lo") continue;  // ignorar loopback

                const nums = line.substring(colon + 1).trim().split(/\s+/);
                if (nums.length < 9) continue;

                rx += parseInt(nums[0], 10) || 0;
                tx += parseInt(nums[8], 10) || 0;
            }

            // Bloque: cálculo de tasa
            const now = Date.now();
            if (root._prevRx >= 0 && root._prevTime > 0) {
                const dt = (now - root._prevTime) / 1000.0;
                if (dt > 0) {
                    const drx = Math.max(0, rx - root._prevRx);
                    const dtx = Math.max(0, tx - root._prevTx);
                    root.speed = {
                        rx: Math.round(drx / dt),
                        tx: Math.round(dtx / dt)
                    };
                }
            }

            root._prevRx = rx;
            root._prevTx = tx;
            root._prevTime = now;
            root.hasError = false;
            root.errorMessage = "";
        });
    }

    // ── Timer de muestreo ───────────────────────────────────────────
    property var timer: Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root._sample()
    }

    Component.onCompleted: _sample()
}