/*
 * File: DeviceScannerService.qml
 *
 * Description:
 * Discovers devices on the local network using arp-scan and exposes
 * them with vendor and host name when available.
 *
 * Responsibilities:
 * - Scan the local network using `arp-scan --localnet`.
 * - Without permissions, fall back to the neighbor table and say why.
 * - Detect devices never seen before.
 * - Resolve host names with `getent hosts`.
 * - Ping a single device on demand.
 *
 * Dependencies:
 * - arp-scan (external binary)
 * - getent, ping, iproute2
 * - utils/Helpers.js
 */

import QtQuick
import qs.Common

import "../../utils/Helpers.js" as Helpers

QtObject {
    id: root

    property string interfaceName: ""
    property string gateway: ""
    property var devices: []
    property var pingResults: ({})   // ip → ms, -1 sin respuesta, -2 en curso
    property bool scanning: false
    property string error: ""         // "" | "permission" | "missing" | "other"
    property bool _rescan: false

    property bool active: false
    property var pluginService: null
    property string pluginId: ""
    property var newMacs: []

    signal newDevices(var devices)

    // arp-scan suele estar en sbin, fuera del PATH del usuario
    readonly property string _script: 'PATH="$PATH:/usr/sbin:/sbin"; command -v arp-scan >/dev/null || exit 127; exec arp-scan "$@" 2>&1'

    function scanDevices() {
        if (!active || scanning) return;
        scanning = true;

        const command = ["sh", "-c", _script, "arp-scan", "--localnet"];
        if (interfaceName)
            command.push("--interface=" + interfaceName);

        Proc.runCommand(null, command, (stdout, exitCode) => {
            if (exitCode !== 0) {
                root.error = exitCode === 127 ? "missing"
                    : /permi|root|cap_net_raw/i.test(stdout) ? "permission" : "other";
                console.warn("DeviceScannerService: arp-scan failed with exit code", exitCode);
                root._scanNeighbors();
                return;
            }
            root.error = "";
            root._resolveNames(Helpers.parseArpScan(stdout));
        }, 50, 20000);
    }

    function _scanNeighbors() {
        const command = ["ip", "-j", "neigh", "show"];
        if (interfaceName)
            command.push("dev", interfaceName);
        Proc.runCommand(null, command, stdout => root._resolveNames(Helpers.parseNeighbors(stdout)));
    }

    function _resolveNames(found) {
        if (found.length === 0) {
            _publish(found);
            return;
        }
        Proc.runCommand(null, ["getent", "hosts"].concat(found.map(d => d.ip)), stdout => {
            // getent devuelve error si falta algún nombre: se usa lo que haya
            const names = Helpers.parseHosts(stdout);
            root._publish(found.map(d => Object.assign({}, d, { host: names[d.ip] || "" })));
        });
    }

    function _publish(list) {
        // Solo reasigna si cambió, para no redibujar la lista abierta
        if (JSON.stringify(list) !== JSON.stringify(devices))
            devices = list;
        _trackNew(list);
        _finish();
    }

    // Solo con el escaneo completo: la tabla de vecinos cambia sola
    function _trackNew(list) {
        if (error || !pluginService || list.length === 0) return;

        const known = pluginService.loadPluginState(pluginId, "knownDevices", null);
        const found = list.map(d => d.mac.toUpperCase());
        const fresh = known ? found.filter(mac => known.indexOf(mac) < 0) : [];

        if (!known || fresh.length > 0)
            pluginService.savePluginState(pluginId, "knownDevices", known ? known.concat(fresh) : found);
        if (fresh.length > 0) {
            newMacs = newMacs.concat(fresh);
            newDevices(list.filter(d => fresh.indexOf(d.mac.toUpperCase()) >= 0));
        }
    }

    function _finish() {
        scanning = false;
        if (_rescan) {
            _rescan = false;
            devices = [];
            scanDevices();
        }
    }

    function ping(ip) {
        _setPing(ip, -2);
        Proc.runCommand(null, Helpers.pingCommand(ip), (stdout, exitCode) => {
            root._setPing(ip, exitCode === 0 ? Helpers.parsePing(stdout) : -1);
        });
    }

    function _setPing(ip, value) {
        pingResults = Object.assign({}, pingResults, { [ip]: value });
    }

    onInterfaceNameChanged: {
        if (scanning) {
            _rescan = true;
            return;
        }
        devices = [];
        scanDevices();
    }

    onActiveChanged: scanDevices()

    property var timer: Timer {
        interval: 30000
        running: root.active
        repeat: true
        onTriggered: root.scanDevices()
    }
}
