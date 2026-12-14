/*
 * File: OutageLogService.qml
 *
 * Description:
 * Log of the times the Internet was down, to claim from the provider.
 *
 * Responsibilities:
 * - Confirm a failure with two checks in a row.
 * - Keep the log in the plugin state (shared by every bar instance).
 * - Announce when an outage starts and ends.
 *
 * Dependencies:
 * - InternetStatusService.qml
 * - utils/Helpers.js
 */

import QtQuick

import "../../utils/Helpers.js" as Helpers

QtObject {
    id: root

    property var internet: null
    property var pluginService: null
    property string pluginId: ""
    property var outages: []
    signal started(var outage)
    signal ended(var outage)

    property real _firstFail: 0
    property int _fails: 0
    property real _lastCheck: 0

    function record(state) {
        const now = Date.now();
        // Tras una suspensión, el fallo anterior ya no cuenta
        if (now - _lastCheck > 180000)
            _fails = 0;
        _lastCheck = now;
        if (state === "ok") {
            _fails = 0;
        } else if (_fails++ === 0) {
            _firstFail = now;
        }
        // Se parte de lo guardado: otra barra puede haberlo anotado ya
        const saved = pluginService ? pluginService.loadPluginState(pluginId, "outages", []) : outages;
        const next = Helpers.updateOutages(saved, state, now, _fails >= 2 ? _firstFail : 0);
        outages = next.list;
        if (pluginService && JSON.stringify(next.list) !== JSON.stringify(saved))
            pluginService.savePluginState(pluginId, "outages", next.list);
        if (next.opened)
            started(next.opened);
        if (next.closed)
            ended(next.closed);
    }

    function clear() {
        outages = [];
        if (pluginService)
            pluginService.savePluginState(pluginId, "outages", []);
    }

    function _load() {
        if (pluginService && pluginId)
            outages = pluginService.loadPluginState(pluginId, "outages", []);
    }

    onPluginServiceChanged: _load()
    onPluginIdChanged: _load()

    property var watcher: Connections {
        target: root.internet
        function onChecked(state) { root.record(state); }
    }
}
