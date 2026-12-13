/*
 * File: NetworkSpeedService.qml
 *
 * Description:
 * Wraps the native DMS DgopService to expose aggregate network
 * transfer rates (rx/tx) as a simple { rx, tx } object.
 *
 * Responsibilities:
 * - Subscribe to DgopService network rate updates.
 * - Aggregate rxrate/txrate across all interfaces.
 * - Expose the result reactively to the UI.
 *
 * Dependencies:
 * - qs.Services (DgopService)
 */

import QtQuick
import qs.Common
import qs.Services

QtObject {
    id: root

    // ── Estado público ──────────────────────────────────────────────
    property var speed: ({ rx: 0, tx: 0 })
    property bool hasError: false
    property string errorMessage: ""

    // ── Suma las tasas de todas las interfaces ──────────────────────
    function _aggregate(data) {
        let rx = 0;
        let tx = 0;
        const list = (data && data.interfaces) ? data.interfaces : [];
        for (let i = 0; i < list.length; i++) {
            rx += (list[i].rxrate || 0);
            tx += (list[i].txrate || 0);
        }
        return { rx: rx, tx: tx };
    }

    // ── Suscripción al servicio nativo ──────────────────────────────
    Component.onCompleted: {
        if (typeof DgopService === "undefined") {
            hasError = true;
            errorMessage = "DgopService no disponible en esta versión de DMS";
            console.warn("NetworkSpeedService:", errorMessage);
            return;
        }
        DgopService.subscribeNetRate();
    }

    // ── Escucha de señales del servicio ─────────────────────────────
    property var connection: Connections {
        target: (typeof DgopService !== "undefined") ? DgopService : null

        function onNetRateChanged(data) {
            root.speed = root._aggregate(data);
            root.hasError = false;
            root.errorMessage = "";
        }

        function onNetRateError(message) {
            root.hasError = true;
            root.errorMessage = message || "Error en DgopService";
            console.warn("NetworkSpeedService:", root.errorMessage);
        }
    }
}