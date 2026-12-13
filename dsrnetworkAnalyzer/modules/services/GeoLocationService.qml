/*
 * File: GeoLocationService.qml
 *
 * Description:
 * Public IP, virtual location (what the Internet sees) and real location.
 * With a VPN on, the real location is never looked up outside the tunnel:
 * the manual setting or the last one seen without VPN is used.
 *
 * Responsibilities:
 * - Query https://ipwho.is/ (only if the user allows it).
 * - Remember the last location detected without VPN.
 *
 * Dependencies:
 * - curl
 * - modules/services/ConnectionService.qml
 * - utils/Helpers.js
 */

import QtQuick
import qs.Common

import "../../utils/Helpers.js" as Helpers

QtObject {
    id: root

    // ── Entradas ────────────────────────────────────────────────────
    property var connection: null
    property var pluginService: null
    property string pluginId: ""
    property bool lookupEnabled: false
    property string manualLocation: ""

    // ── Estado público ──────────────────────────────────────────────
    property var publicInfo: null
    property var lastReal: null
    property bool loading: false
    property bool failed: false
    readonly property bool throughVpn: connection !== null && connection.vpnState === "on"
    readonly property string realPlace: manualLocation.trim() || (lastReal ? lastReal.place : "")
    // "manual" | "now" | "saved" | "unknown"
    readonly property string realSource: {
        if (manualLocation.trim()) return "manual";
        if (!lastReal) return "unknown";
        return (!throughVpn && publicInfo && publicInfo.place === lastReal.place) ? "now" : "saved";
    }

    // ── Estado interno ──────────────────────────────────────────────
    property var _pending: null
    property int _request: 0

    function refresh() {
        if (!lookupEnabled || !connection || !connection.ready) return;

        const signature = connection.signature;
        const request = ++_request;
        loading = true;

        Proc.runCommand(null, ["curl", "-fsS", "--max-time", "8", "https://ipwho.is/"], (stdout, exitCode) => {
            if (request !== root._request) return;
            root.loading = false;
            // Si la red cambió durante la consulta, la respuesta ya no vale
            if (!root.lookupEnabled || signature !== root.connection.signature) return;

            const info = exitCode === 0 ? Helpers.parseIpWho(stdout) : null;
            root.failed = !info;
            root.publicInfo = info;

            if (info && info.place && !root.throughVpn) {
                // Se confirma en el siguiente muestreo, por si la VPN acaba de conectar
                root._pending = { signature: signature, place: info.place };
                root.connection.refresh();
            }
        }, 50, 12000);
    }

    function _confirmReal() {
        if (!_pending || _pending.signature !== connection.signature || throughVpn) return;
        lastReal = { place: _pending.place };
        _pending = null;
        if (pluginService)
            pluginService.savePluginState(pluginId, "lastReal", lastReal);
    }

    function _loadReal() {
        if (pluginService && pluginId)
            lastReal = pluginService.loadPluginState(pluginId, "lastReal", null);
    }

    function _restart() {
        _request++;
        _pending = null;
        publicInfo = null;
        failed = false;
        loading = false;
        debounce.restart();
    }

    onPluginServiceChanged: _loadReal()
    onPluginIdChanged: _loadReal()
    onLookupEnabledChanged: _restart()

    property var watcher: Connections {
        target: root.connection
        function onSignatureChanged() { root._restart(); }
        function onReadyChanged() { root._restart(); }
        function onSampled() { root._confirmReal(); }
    }

    // Espera a que la red se estabilice tras un cambio
    property var debounce: Timer {
        interval: 2000
        onTriggered: root.refresh()
    }

    // El servicio gratuito limita las consultas diarias
    property var timer: Timer {
        interval: 600000
        running: true
        repeat: true
        onTriggered: root.refresh()
    }
}
