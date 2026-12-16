/*
 * File: PingService.qml
 *
 * Description:
 * Measures latency to the targets configured by the user, each one with
 * its own interval and timeout, and saves the changes to the list.
 *
 * Public API:
 * - targets: normalized list [{ name, host, family, interval, timeout, valid, error }]
 * - results: host → { status: "pending" | "online" | "offline", last: ms | -1,
 *            history: [ms | null], error: "" | "timeout" | "dns" | "unreachable" | "tool" }
 * - addTarget(input, name, interval, timeout, alertMs), updateTarget(index, …),
 *   removeTarget(index): return "" or "empty" | "scheme" | "invalid" | "duplicate" | "save"
 *
 * Dependencies:
 * - ping / ping6 (iputils or BusyBox)
 * - Proc (shell), replaceable through `runner` in tests
 * - utils/Helpers.js
 */

import QtQuick
import qs.Common

import "../../utils/Helpers.js" as Helpers

QtObject {
    id: root

    property bool active: false
    property int interval: 10000       // para los destinos sin intervalo propio
    property var servers: []           // lo guardado: [{ name, host, interval?, timeout? }]
    property var pluginService: null
    property string pluginId: ""
    property int historySize: 60
    property var results: ({})
    property var targets: []
    property var runner: (command, callback, timeoutMs) => Proc.runCommand(null, command, callback, 0, timeoutMs)

    property var _pending: ({})
    // La configuración se relee con cualquier ajuste (también al mover una tarjeta):
    // comparar texto evita reiniciar las mediciones si la lista no cambió.
    readonly property string _key: JSON.stringify(Helpers.normalizeTargets(servers, interval / 1000))

    on_KeyChanged: _sync()
    Component.onCompleted: _sync()

    function _sync() {
        const list = JSON.parse(_key);
        const next = {};
        for (const target of list) {
            if (target.valid)
                next[target.host] = results[target.host] || { status: "pending", last: -1, history: [], error: "" };
        }
        results = next;
        targets = list;
    }

    function ping(target) {
        const host = target.host;
        if (!target.valid || _pending[host]) return;
        _pending[host] = true;
        const command = Helpers.pingCommand(host, target.timeout, target.family);
        // Se anota la orden exacta la primera vez y al empezar a fallar
        if (results[host] && results[host].status === "pending")
            console.info("PingService:", command.join(" "));
        runner(command, (output, exitCode) => root._record(host, command, output, exitCode), (target.timeout + 3) * 1000);
    }

    function _record(host, command, output, exitCode) {
        delete _pending[host];
        const previous = results[host];
        if (!previous) return;    // se borró mientras se medía
        const outcome = Helpers.pingOutcome(output, exitCode);
        if (outcome.ms < 0 && previous.status !== "offline")
            console.warn("PingService:", outcome.error, "exit", exitCode, "-", command.join(" "), "-", (output || "").trim());
        results = Object.assign({}, results, { [host]: {
            status: outcome.ms < 0 ? "offline" : "online",
            last: outcome.ms,
            history: previous.history.concat([outcome.ms < 0 ? null : outcome.ms]).slice(-historySize),
            error: outcome.error
        } });
    }

    // ── Edición de la lista ─────────────────────────────────────────
    function _entry(input, name, interval, timeout, alertMs, skipIndex) {
        const parsed = Helpers.parseTarget(input, name);
        if (!parsed.ok) return { error: parsed.error };
        if (targets.some((t, i) => i !== skipIndex && t.host === parsed.host)) return { error: "duplicate" };
        const value = { name: parsed.name, host: parsed.host };
        if (interval > 0) value.interval = interval;
        if (timeout > 0) value.timeout = timeout;
        if (alertMs > 0) value.alertMs = alertMs;
        return { error: "", value: value };
    }

    function _save(list) {
        if (!pluginService || !pluginId) return "save";
        pluginService.savePluginData(pluginId, "pingServers", list);
        return "";
    }

    function addTarget(input, name, interval, timeout, alertMs) {
        const entry = _entry(input, name, interval, timeout, alertMs, -1);
        return entry.error || _save(servers.concat([entry.value]));
    }

    function updateTarget(index, input, name, interval, timeout, alertMs) {
        const entry = _entry(input, name, interval, timeout, alertMs, index);
        if (entry.error) return entry.error;
        const list = servers.slice();
        list[index] = entry.value;
        return _save(list);
    }

    function removeTarget(index) {
        return _save(servers.filter((server, i) => i !== index));
    }

    // Un temporizador por destino: mide al crearse, o sea, nada más añadirlo
    property var timers: Instantiator {
        model: root.active ? root.targets.filter(t => t.valid) : []
        delegate: Timer {
            required property var modelData

            interval: modelData.interval * 1000
            running: true
            repeat: true
            triggeredOnStart: true
            onTriggered: root.ping(modelData)
        }
    }
}
