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
 * - Back off the scan interval (up to 4x) while nothing changes, if adaptive.
 * - Resolve host names with `getent hosts`, cached with a TTL.
 * - Attach IPv6 addresses from `ip -6 neigh` to each device by MAC.
 * - Ping or trace a single device on demand, and wake it (Wake-on-LAN).
 * - Keep the labels and last IP of each device.
 *
 * Dependencies:
 * - arp-scan (external binary)
 * - getent, ping, iproute2, traceroute or tracepath
 * - tools/wol.py (python3)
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
    property var labels: ({})        // MAC → etiqueta puesta desde el menú
    property var lastIPs: ({})       // MAC → última IP vista
    property var traceResults: ({})  // ip → texto, "…" en curso
    property var wakeResults: ({})   // MAC → true enviado, false falló
    property string broadcast: ""
    property int interval: 30000
    property bool adaptive: true
    property int unchanged: 0        // escaneos seguidos sin cambios
    readonly property real backoff: adaptive ? Math.min(4, 1 + Math.floor(unchanged / 3)) : 1
    property int dnsTtlMs: 600000
    property var _dnsCache: ({})     // ip → { name, at }
    property var runner: (id, command, callback, debounce, timeout) => Proc.runCommand(id, command, callback, debounce, timeout)
    property var now: () => Date.now()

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
        const t = now();
        const missing = found.map(d => d.ip).filter(ip => !_dnsCache[ip] || t - _dnsCache[ip].at > dnsTtlMs);
        if (missing.length === 0) {
            _withNames(found);
            return;
        }
        runner(null, ["getent", "hosts"].concat(missing), stdout => {
            // getent devuelve error si falta algún nombre: se usa lo que haya
            const names = Helpers.parseHosts(stdout);
            const cache = Object.assign({}, root._dnsCache);
            missing.forEach(ip => { cache[ip] = { name: names[ip] || "", at: t }; });
            root._dnsCache = cache;
            root._withNames(found);
        });
    }

    function _withNames(found) {
        const named = found.map(d => Object.assign({}, d, { host: (_dnsCache[d.ip] || {}).name || "" }));
        const command = ["ip", "-j", "-6", "neigh", "show"];
        if (interfaceName)
            command.push("dev", interfaceName);
        runner(null, command, stdout => root._publish(Helpers.attachIPv6(named, Helpers.parseNeighbors6(stdout))));
    }

    function _publish(list) {
        // Solo reasigna si cambió, para no redibujar la lista abierta
        if (JSON.stringify(list) !== JSON.stringify(devices)) {
            devices = list;
            unchanged = 0;
        } else {
            unchanged++;
        }
        _trackNew(list);
        _rememberIPs(list);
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

    // ── Etiquetas y direcciones guardadas ───────────────────────────
    function _load() {
        if (!pluginService || !pluginId) return;
        const savedLabels = pluginService.loadPluginState(pluginId, "labels", {});
        const savedIPs = pluginService.loadPluginState(pluginId, "lastIPs", {});
        if (JSON.stringify(savedLabels) !== JSON.stringify(labels))
            labels = savedLabels;
        if (JSON.stringify(savedIPs) !== JSON.stringify(lastIPs))
            lastIPs = savedIPs;
    }

    function setLabel(mac, label) {
        const next = Object.assign({}, labels);
        const key = Helpers.normalizeMac(mac);
        if (label.trim())
            next[key] = label.trim();
        else
            delete next[key];
        labels = next;
        if (pluginService)
            pluginService.savePluginState(pluginId, "labels", next);
    }

    function _rememberIPs(list) {
        const next = Object.assign({}, lastIPs);
        for (const device of list)
            next[Helpers.normalizeMac(device.mac)] = device.ip;
        if (JSON.stringify(next) === JSON.stringify(lastIPs)) return;
        lastIPs = next;
        if (pluginService)
            pluginService.savePluginState(pluginId, "lastIPs", next);
    }

    onPluginServiceChanged: _load()
    onPluginIdChanged: _load()

    // Otra barra puede haber cambiado una etiqueta
    property var stateWatcher: Connections {
        target: root.pluginService
        ignoreUnknownSignals: true
        function onPluginStateChanged(id) {
            if (id === root.pluginId)
                root._load();
        }
    }

    function _finish() {
        scanning = false;
        if (_rescan) {
            unchanged = 0;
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

    function trace(ip) {
        const script = 'PATH="$PATH:/usr/sbin:/sbin"; if command -v traceroute >/dev/null; '
            + 'then exec traceroute -n -q 1 -w 1 -m 15 "$1"; else exec tracepath -n -m 15 "$1"; fi';
        _setTrace(ip, "…");
        Proc.runCommand(null, ["sh", "-c", script, "trace", ip], (stdout, exitCode) => {
            root._setTrace(ip, stdout.trim() || "traceroute / tracepath: " + exitCode);
        }, 50, 40000);
    }

    function _setTrace(ip, value) {
        traceResults = Object.assign({}, traceResults, { [ip]: value });
    }

    function wake(mac) {
        const key = Helpers.normalizeMac(mac);
        if (!Helpers.isValidMac(key)) return;
        const script = decodeURIComponent(Qt.resolvedUrl("../../tools/wol.py").toString().replace(/^file:\/\//, ""));
        Proc.runCommand(null, ["python3", script, key, "255.255.255.255", broadcast], (stdout, exitCode) => {
            root.wakeResults = Object.assign({}, root.wakeResults, { [key]: exitCode === 0 });
        });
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
        interval: root.interval * root.backoff
        running: root.active
        repeat: true
        onTriggered: root.scanDevices()
    }
}
