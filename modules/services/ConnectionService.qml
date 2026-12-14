/*
 * File: ConnectionService.qml
 *
 * Description:
 * Describes the current connection: VPN state, physical interface,
 * local IP and gateway.
 *
 * Responsibilities:
 * - Poll `ip` for routes and addresses.
 * - Detect VPN tunnels (interfaces) and NetworkManager VPNs (shell).
 *
 * Dependencies:
 * - iproute2
 * - DMSNetworkService (shell)
 * - utils/Helpers.js
 */

import QtQuick
import qs.Common
import qs.Services

import "../../utils/Helpers.js" as Helpers

QtObject {
    id: root

    // ── Estado público ──────────────────────────────────────────────
    property bool active: false
    property bool ready: false
    property string lanInterface: ""
    property string localIP: ""
    property string gateway: ""
    property string broadcast: ""

    // "on": el tráfico sale por la VPN · "split": hay túnel pero no lo usa · "off"
    readonly property string vpnState: (_routedTunnel || DMSNetworkService.vpnConnected) ? "on" : (_idleTunnel ? "split" : "off")
    readonly property string vpnInterface: _routedTunnel || _idleTunnel
    readonly property string vpnName: DMSNetworkService.activeName || ""
    // Cambia cuando cambia la red o la VPN
    readonly property string signature: [vpnState, vpnInterface, lanInterface, localIP].join("|")

    signal sampled

    // ── Estado interno ──────────────────────────────────────────────
    property string _routedTunnel: ""
    property string _idleTunnel: ""

    function refresh() {
        const script = "r=$(ip -j route get 1.1.1.1 2>/dev/null); echo \"${r:-[]}\"; "
            + "r=$(ip -j route show default); echo \"${r:-[]}\"; "
            + "r=$(ip -j addr show up); echo \"${r:-[]}\"";
        Proc.runCommand(null, ["sh", "-c", script], (stdout, exitCode) => {
            if (exitCode !== 0) {
                console.warn("ConnectionService: ip failed with exit code", exitCode);
                return;
            }
            const state = Helpers.parseNetworkState(stdout);
            root._routedTunnel = state.routedTunnel;
            root._idleTunnel = state.idleTunnel;
            root.lanInterface = state.lanInterface;
            root.gateway = state.gateway;
            root.localIP = state.localIP;
            root.broadcast = state.broadcast;
            root.ready = true;
            root.sampled();
        });
    }

    property var timer: Timer {
        interval: 10000
        running: root.active
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
