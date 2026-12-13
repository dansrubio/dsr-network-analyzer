/*
 * File: Helpers.js
 *
 * Description:
 * Reusable formatting and utility functions for the plugin.
 *
 * Responsibilities:
 * - Human-readable speed formatting.
 * - MAC address formatting.
 *
 * Dependencies:
 * - None.
 */

// Valores por defecto de los ajustes: los usan Main.qml y Settings.qml
var DEFAULTS = {
    showSpeed: true,
    showHistory: true,
    showPing: true,
    showConnection: true,
    showLocation: true,
    showDevices: true,
    barStyle: "stacked",
    barIcon: true,
    barPing: false,
    refreshInterval: 3,
    pingInterval: 10,
    pingServers: [{ name: "Cloudflare", host: "1.1.1.1" }],
    publicLookup: true,
    realLocation: "",
    alertNewDevices: true,
    deviceNames: []
};

function readConfig(data) {
    const config = {};
    for (const key in DEFAULTS)
        config[key] = data && data[key] !== undefined ? data[key] : DEFAULTS[key];
    return config;
}

// [{ mac, name }] → { "AA:BB:…": name }
function aliasMap(list) {
    const names = {};
    for (const item of list)
        names[item.mac.trim().toUpperCase().replace(/-/g, ":")] = item.name;
    return names;
}

function formatBytes(bytes) {
    if (bytes < 1024 * 1024) return (bytes / 1024).toFixed(0) + " KB";
    if (bytes < 1024 * 1024 * 1024) return (bytes / (1024 * 1024)).toFixed(1) + " MB";
    return (bytes / (1024 * 1024 * 1024)).toFixed(2) + " GB";
}

// Formato corto para la barra: 0K, 377K, 1.5M, 12M
function formatSpeedShort(bytesPerSecond) {
    const kb = (bytesPerSecond || 0) / 1024;
    if (kb < 999.5) return Math.round(kb) + "K";
    const mb = kb / 1024;
    return (mb < 9.95 ? mb.toFixed(1) : Math.round(mb)) + "M";
}

function formatSpeed(bytesPerSecond) {
    if (!bytesPerSecond || bytesPerSecond < 1) return "0 B/s";
    if (bytesPerSecond < 1024) {
        return bytesPerSecond.toFixed(0) + " B/s";
    }
    if (bytesPerSecond < 1024 * 1024) {
        return (bytesPerSecond / 1024).toFixed(1) + " KB/s";
    }
    return (bytesPerSecond / (1024 * 1024)).toFixed(1) + " MB/s";
}

function formatMac(mac) {
    if (!mac) return "—";
    return mac.toUpperCase();
}

// ── Red ──────────────────────────────────────────────────────────
function _json(line) {
    try {
        return JSON.parse(line || "[]");
    } catch (e) {
        return [];
    }
}

// Entrada: tres líneas JSON de `ip` (route get, route default, addr)
function parseNetworkState(text) {
    const lines = text.split("\n");
    const routed = _json(lines[0]);
    const defaults = _json(lines[1]);
    const links = _json(lines[2]).filter(l => l.ifname); // `up` deja objetos vacíos

    const hasPlainDefault = defaults.some(r => !/^ppp/.test(r.dev));
    const tunnels = links.filter(link => {
        const name = link.ifname;
        if (/^(tun|tap|wg|tailscale|zt|proton|nordlynx|mullvad)/.test(name)) return true;
        if (/^ppp/.test(name)) return hasPlainDefault; // sin otra ruta es PPPoE, no VPN
        return link.link_type === "none" && !/^wwan/.test(name);
    }).map(link => link.ifname);

    const routedDev = routed.length ? routed[0].dev : "";
    const lan = defaults.find(r => tunnels.indexOf(r.dev) < 0);
    const lanLink = lan ? links.find(link => link.ifname === lan.dev) : null;
    const address = lanLink ? (lanLink.addr_info || []).find(a => a.family === "inet") : null;

    return {
        routedTunnel: tunnels.indexOf(routedDev) >= 0 ? routedDev : "",
        idleTunnel: tunnels.find(name => name !== routedDev) || "",
        lanInterface: lan ? lan.dev : "",
        gateway: lan ? (lan.gateway || "") : "",
        localIP: address ? address.local : ""
    };
}

// ── Dispositivos ─────────────────────────────────────────────────
function parseArpScan(text) {
    const result = [];
    const seen = {};
    for (const line of text.split("\n")) {
        const match = line.trim().match(/^(\d+\.\d+\.\d+\.\d+)\s+([0-9a-fA-F:]{17})\s*(.*)$/);
        if (!match || seen[match[1]]) continue;
        seen[match[1]] = true;

        const vendor = match[3].replace(/\s*\(DUP: \d+\)\s*$/, "").trim();
        result.push({
            ip: match[1],
            mac: match[2],
            vendor: /^\(Unknown/i.test(vendor) ? "" : vendor,
            // Bit "administrada localmente": MAC aleatoria de móviles y portátiles
            privateMac: (parseInt(match[2].substring(0, 2), 16) & 2) !== 0,
            host: ""
        });
    }
    return result;
}

// Salida de `getent hosts` → { ip: nombre }
function parseHosts(text) {
    const names = {};
    for (const line of text.split("\n")) {
        const parts = line.trim().split(/\s+/);
        if (parts.length > 1) names[parts[0]] = parts[1];
    }
    return names;
}

function parsePing(text) {
    const match = text.match(/time[=<]([\d.]+) ?ms/);
    return match ? parseFloat(match[1]) : -1;
}

// ── Ping ─────────────────────────────────────────────────────────
// Rechaza cualquier cosa que ping pudiera leer como opción
function isValidHost(host) {
    return /^[A-Za-z0-9][A-Za-z0-9.\-:_]*$/.test(host || "");
}

function pingCommand(host) {
    return ["ping", "-n", "-c", "1", "-W", "2", host];
}

// Entrada: `ip -j neigh show` (lista sin privilegios)
function parseNeighbors(text) {
    return _json(text.trim())
        .filter(n => n.lladdr && /^\d+\.\d+\.\d+\.\d+$/.test(n.dst || "") && (n.state || []).indexOf("FAILED") < 0)
        .map(n => ({
            ip: n.dst,
            mac: n.lladdr,
            vendor: "",
            privateMac: (parseInt(n.lladdr.substring(0, 2), 16) & 2) !== 0,
            host: ""
        }));
}

// ── Ubicación ────────────────────────────────────────────────────
function parseIpWho(text) {
    try {
        const data = JSON.parse(text);
        if (!data.success || !data.ip) return null;
        const places = [data.city, data.region, data.country];
        return {
            ip: data.ip,
            place: places.filter((p, i) => p && places.indexOf(p) === i).join(", "),
            isp: (data.connection && data.connection.isp) || ""
        };
    } catch (e) {
        return null;
    }
}
