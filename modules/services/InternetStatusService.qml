/*
 * File: InternetStatusService.qml
 *
 * Description:
 * Tells apart router, Internet and DNS failures. Checks more often while
 * something is failing, to time outages better.
 *
 * Dependencies:
 * - ping, getent
 * - utils/Helpers.js
 */

import QtQuick
import qs.Common
import "../../utils/Helpers.js" as Helpers

QtObject {
    id: root

    property bool active: false
    property string gateway: ""
    property string state: ""        // "" (comprobando) | "ok" | "dns" | "router" | "internet"
    property int interval: 30000
    property int _round: 0
    signal checked(string state)

    function check() {
        const round = ++_round;
        const results = {};
        const done = (key, ok) => {
            results[key] = ok;
            if (round === root._round && Object.keys(results).length === 3) {
                root.state = Helpers.internetState(results.router, results.internet, results.dns);
                root.checked(root.state);
            }
        };
        if (gateway)
            Proc.runCommand(null, Helpers.pingCommand(gateway), (out, code) => done("router", code === 0));
        else
            done("router", false);
        Proc.runCommand(null, Helpers.pingCommand("1.1.1.1"), (out, code) => done("internet", code === 0));
        Proc.runCommand(null, ["getent", "ahosts", "cloudflare.com"], (out, code) => done("dns", code === 0));
    }

    onGatewayChanged: if (active) check()

    property var timer: Timer {
        interval: root.state === "" || root.state === "ok" ? root.interval : 10000
        running: root.active
        repeat: true
        triggeredOnStart: true
        onTriggered: root.check()
    }
}
