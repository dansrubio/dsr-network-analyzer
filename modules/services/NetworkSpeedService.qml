/*
 * File: NetworkSpeedService.qml
 *
 * Description:
 * Reads /proc/net/dev directly and computes rx/tx rates from the
 * delta between consecutive samples. Independent of dgop and of
 * any shell-specific service.
 *
 * Responsibilities:
 * - Poll /proc/net/dev every `interval` milliseconds.
 * - Compute per-second byte rates, skipping loopback and virtual interfaces.
 * - Expose the aggregated result as { rx, tx } plus a rolling history.
 * - Count the data used per day and month and keep it across restarts,
 *   including traffic while the shell was not running (same boot).
 *
 * Dependencies:
 * - /proc/net/dev and boot_id (Linux kernel)
 */

import QtQuick
import qs.Common

import "../../utils/Helpers.js" as Helpers

QtObject {
    id: root

    // ── Estado público ──────────────────────────────────────────────
    property var speed: ({ rx: 0, tx: 0 })
    property bool hasError: false
    property string errorMessage: ""
    property int interval: 3000
    property int historySize: 60
    property var history: []
    property var usage: ({ date: "", rx: 0, tx: 0, period: "", monthRx: 0, monthTx: 0, alerted: 0 })
    property real monthlyLimit: 0    // GB, 0 = sin límite
    property int resetDay: 1
    signal limitReached(int level)
    property var pluginService: null
    property string pluginId: ""

    // ── Estado interno ──────────────────────────────────────────────
    property real _prevRx: -1
    property real _prevTx: -1
    property real _prevTime: 0
    property var _saved: null    // contadores guardados, pendientes de recuperar
    // Interfaces virtuales: su tráfico ya pasa por la interfaz física
    readonly property var _ignored: /^(lo$|veth|docker|br-|virbr|vnet|tun|tap|wg|tailscale|zt|ifb|dummy)/

    // ── Consumo ─────────────────────────────────────────────────────
    function _loadUsage() {
        if (!pluginService || !pluginId) return;
        const saved = pluginService.loadPluginState(pluginId, "usage", null);
        if (saved) {
            usage = saved;   // lo vencido se descarta en la siguiente muestra, ya con los ajustes
            _saved = saved.counters || null;
        }
    }

    function _addUsage(rx, tx) {
        const next = Helpers.addUsage(usage, rx, tx, new Date(), resetDay);
        const level = Helpers.limitLevel(next.monthRx + next.monthTx, monthlyLimit);
        // Se consulta lo guardado para que solo avise una de las barras
        const saved = pluginService ? pluginService.loadPluginState(pluginId, "usage", null) : null;
        const told = saved && saved.period === next.period ? Math.max(next.alerted, saved.alerted || 0) : next.alerted;
        next.alerted = Math.max(told, level);
        usage = next;
        if (level > told) {
            _saveUsage();
            limitReached(level);
        }
    }

    function _saveUsage() {
        if (pluginService && usage.date)
            pluginService.savePluginState(pluginId, "usage", usage);
    }

    onPluginServiceChanged: _loadUsage()
    onPluginIdChanged: _loadUsage()
    Component.onDestruction: _saveUsage()

    property var saveTimer: Timer {
        interval: 30000
        running: true
        repeat: true
        onTriggered: root._saveUsage()
    }

    // ── Lectura y cálculo ───────────────────────────────────────────
    function _sample() {
        // id null: un id fijo se comparte entre todas las instancias de la barra
        Proc.runCommand(null, ["cat", "/proc/net/dev", "/proc/sys/kernel/random/boot_id"], (stdout, exitCode) => {
            // Bloque: errores de lectura
            if (exitCode !== 0) {
                hasError = true;
                errorMessage = "No se pudo leer /proc/net/dev";
                return;
            }

            // Sin ajustes aún no se sabe qué hay guardado
            if (!root.pluginService) return;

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
                if (root._ignored.test(iface)) continue;

                const nums = line.substring(colon + 1).trim().split(/\s+/);
                if (nums.length < 9) continue;

                rx += parseInt(nums[0], 10) || 0;
                tx += parseInt(nums[8], 10) || 0;
            }

            // Bloque: lo transferido mientras el shell no corría
            const boot = lines.filter(l => l.trim() !== "").pop().trim();
            if (root._saved && root._prevRx < 0) {
                const gap = Helpers.counterGap(root._saved, boot, rx, tx);
                if (gap)
                    root._addUsage(gap.rx, gap.tx);
                root._saved = null;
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
                    root._addUsage(drx, dtx);
                    root.usage.counters = { boot: boot, rx: rx, tx: tx };
                    root.history = root.history.concat([root.speed]).slice(-root.historySize);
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
        interval: root.interval
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root._sample()
    }
}