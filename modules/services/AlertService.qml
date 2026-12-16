/*
 * File: AlertService.qml
 *
 * Description:
 * Watches the other services and warns the user. Each alert can be
 * turned off in the settings.
 *
 * Responsibilities:
 * - Internet down and back.
 * - VPN disconnected.
 * - Main interface disconnected and reconnected.
 * - Latency above the threshold (global or per ping target) for several samples in a row.
 * - Public IP change.
 * - A program using more bandwidth than the limit.
 * - Keep a history of every alert sent (see `history`).
 *
 * Dependencies:
 * - ConnectionService.qml, PingService.qml, OutageLogService.qml, GeoLocationService.qml,
 *   ProcessService.qml
 * - utils/AlertLog.js
 * - modules/handler/PluginHandler.qml
 * - utils/Helpers.js, utils/Tr.qml
 */

import QtQuick

import "../../utils"
import "../../utils/Helpers.js" as Helpers
import "../../utils/AlertLog.js" as AlertLog

QtObject {
    id: root

    property var connection: null
    property var ping: null
    property var outageLog: null
    property var geo: null
    property var processes: null
    property var handler: null
    property var pluginService: null
    property string pluginId: ""
    property var config: ({})

    // [{ time, title, body }], la más reciente primero. Se guarda entre reinicios.
    property var history: []

    property string _vpn: ""
    property string _lan: ""
    property bool _lostLan: false
    property var _slow: ({})
    property var _heavy: ({})
    property bool _watchingProcesses: false

    Component.onCompleted: {
        if (pluginService && pluginId)
            history = pluginService.loadPluginState(pluginId, "alertHistory", []);
    }

    function _record(title, body) {
        history = AlertLog.record(history, { time: Date.now(), title: title, body: body });
        if (pluginService && pluginId)
            pluginService.savePluginState(pluginId, "alertHistory", history);
    }

    function clearHistory() {
        history = [];
        if (pluginService && pluginId)
            pluginService.savePluginState(pluginId, "alertHistory", []);
    }

    function _checkIp() {
        const ip = geo && geo.publicInfo ? geo.publicInfo.ip : "";
        if (!ip) return;
        const previous = pluginService && pluginId ? pluginService.loadPluginState(pluginId, "lastIp", "") : _lastIp;
        if (config.alertIpChange && AlertLog.ipChanged(previous, ip) && handler.claim("ip " + ip))
            handler.notify(Tr.tr("Public IP changed"), previous + " → " + ip);
        _lastIp = ip;
        if (pluginService && pluginId)
            pluginService.savePluginState(pluginId, "lastIp", ip);
    }
    property string _lastIp: ""

    function _checkProcesses() {
        const heavy = AlertLog.heavyProcesses(processes.processes, config.alertProcessMB);
        const names = {};
        for (const p of heavy) {
            names[p.name] = true;
            if (!_heavy[p.name] && handler.claim("process " + p.name))
                handler.notify(Tr.tr("High bandwidth use"), p.name + " " + Helpers.formatSpeed(p.down + p.up));
        }
        _heavy = names;
    }

    // El muestreo de ProcessService solo corre si alguien lo observa
    function _syncProcessWatch() {
        const wanted = !!processes && config.alertProcessMB > 0;
        if (wanted === _watchingProcesses) return;
        _watchingProcesses = wanted;
        processes.watchers += wanted ? 1 : -1;
    }
    onConfigChanged: _syncProcessWatch()
    onProcessesChanged: _syncProcessWatch()

    function _checkConnection() {
        const vpn = connection.vpnState;
        const lan = connection.lanInterface;
        if (config.alertVpn && _vpn === "on" && vpn !== "on" && handler.claim("vpn"))
            handler.notify(Tr.tr("VPN disconnected"), "");
        if (config.alertInterface && _lan && !lan && handler.claim("lan-down"))
            handler.notify(Tr.tr("Network disconnected"), _lan);
        if (config.alertInterface && _lostLan && lan && handler.claim("lan-up"))
            handler.notify(Tr.tr("Network reconnected"), lan);
        _lostLan = !lan && (_lostLan || _lan !== "");
        _vpn = vpn;
        _lan = lan;
    }

    function _checkLatency() {
        for (const server of ping.targets) {
            const host = server.host;
            const result = ping.results[host];
            const limit = AlertLog.latencyLimit(server, config.alertLatency);
            if (!result) continue;
            if (Helpers.sustainedAbove(result.history, limit, config.latencySamples)) {
                if (!_slow[host] && handler.claim("latency " + host))
                    handler.notify(Tr.tr("High latency"), server.name + " > " + limit + " ms");
                _slow[host] = true;
            } else if (result.last >= 0 && result.last <= limit) {
                _slow[host] = false;
            }
        }
    }

    property var recorder: Connections {
        target: root.handler
        function onNotified(title, body) { root._record(title, body); }
    }

    property var geoWatcher: Connections {
        target: root.geo
        function onPublicInfoChanged() { root._checkIp(); }
    }

    property var processWatcher: Connections {
        target: root.processes
        function onProcessesChanged() { root._checkProcesses(); }
    }

    property var connectionWatcher: Connections {
        target: root.connection
        function onSampled() { root._checkConnection(); }
    }

    property var pingWatcher: Connections {
        target: root.ping
        function onResultsChanged() { root._checkLatency(); }
    }

    property var outageWatcher: Connections {
        target: root.outageLog
        function onStarted(outage) {
            if (root.config.alertConnection)
                root.handler.notify(Tr.tr("No Internet connection"), "");
        }
        function onEnded(outage) {
            if (root.config.alertConnection)
                root.handler.notify(Tr.tr("Internet is back"), Helpers.formatDuration(outage.end - outage.start));
        }
    }
}
