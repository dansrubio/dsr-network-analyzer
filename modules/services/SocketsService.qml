/*
 * File: SocketsService.qml
 *
 * Description:
 * Listening ports, UDP/QUIC sockets and a protocol summary, read from `ss`.
 * Needs no privileges, so it only sees the user's own programs. It counts
 * sockets, not bytes: Linux exposes no per-socket UDP counters without root.
 *
 * Responsibilities:
 * - Sample only while some view is watching.
 *
 * Dependencies:
 * - ss (iproute2)
 * - utils/Helpers.js
 */

import QtQuick
import qs.Common

import "../../utils/Helpers.js" as Helpers

QtObject {
    id: root

    property int watchers: 0
    property var listening: []
    property var summary: []
    property bool ready: false
    property bool failed: false
    property var runner: (id, command, callback) => Proc.runCommand(id, command, callback)

    function sample() {
        runner(null, ["ss", "-H", "-tuanp"], (stdout, exitCode) => {
            root.failed = exitCode !== 0;
            if (root.failed) return;
            const found = Helpers.parseSockets(stdout);
            root.listening = found.listening;
            root.summary = Helpers.protocolSummary(found.connections);
            root.ready = true;
        });
    }

    onWatchersChanged: {
        if (watchers > 0) return;
        ready = false;
        listening = [];
        summary = [];
    }

    property var timer: Timer {
        interval: 5000
        running: root.watchers > 0
        repeat: true
        triggeredOnStart: true
        onTriggered: root.sample()
    }
}
