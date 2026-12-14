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
 * - Latency above the threshold for several samples in a row.
 *
 * Dependencies:
 * - ConnectionService.qml, PingService.qml, OutageLogService.qml
 * - modules/handler/PluginHandler.qml
 * - utils/Helpers.js, utils/Tr.qml
 */

import QtQuick

import "../../utils"
import "../../utils/Helpers.js" as Helpers

QtObject {
    id: root

    property var connection: null
    property var ping: null
    property var outageLog: null
    property var handler: null
    property var config: ({})

    property string _vpn: ""
    property string _lan: ""
    property bool _lostLan: false
    property var _slow: ({})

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
        for (const server of ping.servers) {
            const host = (server.host || "").trim();
            const result = ping.results[host];
            if (!result) continue;
            if (Helpers.sustainedAbove(result.history, config.alertLatency, config.latencySamples)) {
                if (!_slow[host] && handler.claim("latency " + host))
                    handler.notify(Tr.tr("High latency"), (server.name || host) + " > " + config.alertLatency + " ms");
                _slow[host] = true;
            } else if (result.last >= 0 && result.last <= config.alertLatency) {
                _slow[host] = false;
            }
        }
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
