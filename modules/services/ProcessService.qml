/*
 * File: ProcessService.qml
 *
 * Description:
 * Programs using the most bandwidth, from the TCP counters of `ss`.
 * Needs no privileges, so it only sees the user's own programs and TCP
 * (not UDP or QUIC).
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
    property int count: 5
    property var processes: []
    property bool ready: false     // ya hay dos lecturas que comparar
    property bool failed: false
    property var _previous: null
    property real _time: 0

    function sample() {
        Proc.runCommand(null, ["ss", "-tinpHO", "state", "established"], (stdout, exitCode) => {
            root.failed = exitCode !== 0;
            if (root.failed) return;
            const next = Helpers.parseSs(stdout);
            const now = Date.now();
            if (root._previous && now > root._time) {
                root.processes = Helpers.processRates(root._previous, next, (now - root._time) / 1000, root.count);
                root.ready = true;
            }
            root._previous = next;
            root._time = now;
        });
    }

    onWatchersChanged: {
        if (watchers > 0) return;
        _previous = null;
        ready = false;
        processes = [];
    }

    property var timer: Timer {
        interval: 3000
        running: root.watchers > 0
        repeat: true
        triggeredOnStart: true
        onTriggered: root.sample()
    }
}
