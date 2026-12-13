/*
 * File: PingService.qml
 *
 * Description:
 * Measures latency to the servers configured by the user.
 *
 * Responsibilities:
 * - Ping every server each `interval` milliseconds while active.
 * - Keep the last result and a short history per host.
 *
 * Dependencies:
 * - ping (iputils)
 * - utils/Helpers.js
 */

import QtQuick
import qs.Common

import "../../utils/Helpers.js" as Helpers

QtObject {
    id: root

    property bool active: false
    property int interval: 10000
    property var servers: []          // [{ name, host }]
    property var results: ({})        // host → { last: ms | -1, history: [ms | null] }
    property int historySize: 30
    property var _pending: ({})

    function pingAll() {
        for (const server of servers) {
            const host = (server.host || "").trim();
            if (Helpers.isValidHost(host) && !_pending[host])
                _ping(host);
        }
    }

    function _ping(host) {
        _pending[host] = true;
        Proc.runCommand(null, Helpers.pingCommand(host), (stdout, exitCode) => {
            delete root._pending[host];
            const ms = exitCode === 0 ? Helpers.parsePing(stdout) : -1;
            const previous = root.results[host] ? root.results[host].history : [];
            const history = previous.concat([ms < 0 ? null : ms]).slice(-root.historySize);
            root.results = Object.assign({}, root.results, { [host]: { last: ms, history: history } });
        });
    }

    onServersChanged: if (active) pingAll()

    property var timer: Timer {
        interval: root.interval
        running: root.active
        repeat: true
        triggeredOnStart: true
        onTriggered: root.pingAll()
    }
}
