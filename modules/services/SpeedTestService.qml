/*
 * File: SpeedTestService.qml
 *
 * Description:
 * Download and upload test against speed.cloudflare.com, on demand or on a
 * schedule, with a saved history.
 *
 * Public API:
 * - start(): manual test
 * - history: [{ time, down, up, source }] newest first (bytes/s), saved between runs
 * - scheduleHours: 0 = off; otherwise a test is run when that many hours passed
 *
 * Dependencies:
 * - curl
 * - utils/DataExport.js
 */

import QtQuick
import qs.Common

import "../../utils/DataExport.js" as DataExport

QtObject {
    id: root

    property int sizeMB: 10          // bajada; la subida usa la mitad
    property bool running: false
    property bool failed: false
    property real download: -1       // bytes por segundo
    property real upload: -1
    readonly property int totalMB: sizeMB + Math.ceil(sizeMB / 2)

    property int scheduleHours: 0
    property var pluginService: null
    property string pluginId: ""
    property var history: []
    // Con varias barras solo una debe lanzar la prueba programada
    property var canRun: () => true
    property var runner: (command, callback, timeoutMs) => Proc.runCommand(null, command, callback, 50, timeoutMs)
    property var now: () => Date.now()
    property string _source: "manual"

    Component.onCompleted: {
        if (pluginService && pluginId)
            history = pluginService.loadPluginState(pluginId, "speedHistory", []);
    }

    function _finish() {
        running = false;
        if (failed || download < 0 || upload < 0) return;
        history = DataExport.recordSpeed(history, { time: now(), down: download, up: upload, source: _source });
        if (pluginService && pluginId)
            pluginService.savePluginState(pluginId, "speedHistory", history);
    }

    function clearHistory() {
        history = [];
        if (pluginService && pluginId)
            pluginService.savePluginState(pluginId, "speedHistory", []);
    }

    // Una vez por minuto basta: las pruebas se separan por horas
    function checkSchedule() {
        if (running || !DataExport.isDue(history.length ? history[0].time : 0, now(), scheduleHours)) return;
        if (!canRun()) return;
        _source = "scheduled";
        _run();
    }

    property var scheduler: Timer {
        interval: 60000
        running: root.scheduleHours > 0
        repeat: true
        triggeredOnStart: true
        onTriggered: root.checkSchedule()
    }

    function start() {
        _source = "manual";
        _run();
    }

    function _run() {
        if (running) return;
        running = true;
        failed = false;
        download = -1;
        upload = -1;

        const down = Math.round(sizeMB) * 1000000;
        const up = Math.ceil(sizeMB / 2) * 1000000;
        _curl(["curl", "-fsS", "--max-time", "60", "-o", "/dev/null", "-w", "%{speed_download}",
               "https://speed.cloudflare.com/__down?bytes=" + down], speed => {
            root.download = speed;
            // Los tamaños son números calculados aquí: no hay texto del usuario en la orden
            root._curl(["sh", "-c", "head -c " + up + " /dev/zero | curl -fsS --max-time 60 -o /dev/null -w '%{speed_upload}' --data-binary @- https://speed.cloudflare.com/__up"], result => {
                root.upload = result;
                root._finish();
            });
        });
    }

    function _curl(command, next) {
        runner(["env", "LC_ALL=C"].concat(command), (stdout, exitCode) => {
            const speed = parseFloat(stdout);
            if (exitCode !== 0 || !(speed > 0)) {
                root.failed = true;
                root.running = false;
                return;
            }
            next(speed);
        }, 70000);
    }
}
