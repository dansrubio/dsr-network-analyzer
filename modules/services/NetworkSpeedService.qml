/*
 * File: NetworkSpeedService.qml
 *
 * Description:
 * Polls dgop for real-time network transfer rates, preserving the
 * cursor between calls so that dgop can compute deltas correctly.
 *
 * Responsibilities:
 * - Execute `dgop net-rate --json` periodically with cursor continuity.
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

    // ── Estado interno ──────────────────────────────────────────────
    property string _cursor: ""

    // ── Inicialización ──────────────────────────────────────────────
    Component.onCompleted: {
        _fetch();      // 1ª llamada: establece la línea base y guarda el cursor
        running = true;
    }

    // ── Refresco periódico ──────────────────────────────────────────
    function refresh() {
        if (running) _fetch();
    }

    // ── Núcleo: consulta a dgop ─────────────────────────────────────
    function _fetch() {
        const args = ["dgop", "net-rate", "--json"];
        if (_cursor !== "") {
            // ✅ CORRECTO: --cursor y el valor como argumentos separados
            args.push("--cursor", _cursor);
        }

        Proc.runCommand("networkSpeed", args, (stdout, exitCode) => {
            // Bloque: errores de ejecución
            if (exitCode !== 0) {
                hasError = true;
                errorMessage = "dgop falló (código " + exitCode + ")";
                console.warn("NetworkSpeedService:", errorMessage);
                return;
            }

            // Bloque: parseo seguro
            try {
                const data = JSON.parse(stdout);

                // Guardar el nuevo cursor para la siguiente llamada
                if (data.cursor) {
                    _cursor = data.cursor;
                }

                // Sumar tasas de todas las interfaces
                let rx = 0;
                let tx = 0;
                const interfaces = data.interfaces || [];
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
                console.warn("NetworkSpeedService:", e);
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