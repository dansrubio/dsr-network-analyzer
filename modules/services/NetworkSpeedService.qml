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

    // ── Estado público ──────────────────────────────────────────────
    property var speed: ({ rx: 0, tx: 0 })
    property bool running: false
    property bool hasError: false
    property string errorMessage: ""

    // ── Inicialización ──────────────────────────────────────────────
    Component.onCompleted: {
        // Primera llamada para establecer la línea base de dgop
        _baselineCall();
        running = true;
    }

    function _baselineCall() {
        Proc.runCommand("networkSpeedBaseline", ["dgop", "net-rate", "--json"], (stdout, exitCode) => {
            // La primera llamada solo establece la base; no se usa el resultado
            if (exitCode !== 0) {
                hasError = true;
                errorMessage = "dgop no está instalado o falló (código " + exitCode + ")";
                console.warn("NetworkSpeedService:", errorMessage);
            }
        });
    }

    // ── Refresco periódico ──────────────────────────────────────────
    function refresh() {
        if (!running) return;

        Proc.runCommand("networkSpeed", ["dgop", "net-rate", "--json"], (stdout, exitCode) => {
            // Bloque de manejo de errores
            if (exitCode !== 0) {
                hasError = true;
                errorMessage = "dgop falló con código " + exitCode;
                return;
            }

            // Bloque de parseo seguro
            try {
                const data = JSON.parse(stdout);
                const interfaces = data.interfaces || [];
                let rx = 0;
                let tx = 0;

                for (let i = 0; i < interfaces.length; i++) {
                    rx += (interfaces[i].rxrate || 0);
                    tx += (interfaces[i].txrate || 0);
                }

                hasError = false;
                errorMessage = "";
                speed = { rx: rx, tx: tx };
            } catch (e) {
                hasError = true;
                errorMessage = "Error al parsear la salida de dgop";
                console.warn("NetworkSpeedService: parse error", e);
            }
        });
    }

    // ── Timer de polling ────────────────────────────────────────────
    property var timer: Timer {
        interval: 3000
        running: root.running
        repeat: true
        onTriggered: root.refresh()
    }
}