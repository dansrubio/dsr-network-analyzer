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
    showUsage: true,
    showInternet: true,
    showWifi: true,
    showSpeedTest: true,
    summaryOrder: ["internet", "speed", "history", "usage", "speedtest"],
    networkOrder: ["wifi", "connection", "location"],
    monthlyLimit: 0,
    resetDay: 1,
    testSize: "10",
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

// ── Módulos ──────────────────────────────────────────────────────
var MODULES = {
    internet: { setting: "showInternet", label: "Internet status" },
    speed: { setting: "showSpeed", label: "Network Speed" },
    history: { setting: "showHistory", label: "History" },
    usage: { setting: "showUsage", label: "Data usage" },
    speedtest: { setting: "showSpeedTest", label: "Speed test" },
    wifi: { setting: "showWifi", label: "Wi-Fi" },
    connection: { setting: "showConnection", label: "Connection" },
    location: { setting: "showLocation", label: "Location" }
};

// Orden guardado, sin claves desconocidas y con las nuevas al final
function orderedKeys(saved, defaults) {
    const keys = (saved || []).filter((k, i) => defaults.indexOf(k) >= 0 && saved.indexOf(k) === i);
    return keys.concat(defaults.filter(k => keys.indexOf(k) < 0));
}

function visibleModules(config, order) {
    return orderedKeys(config[order], DEFAULTS[order]).filter(k => config[MODULES[k].setting]);
}

// ── Consumo ──────────────────────────────────────────────────────
// Fecha en que empezó el periodo que se renueva el día `resetDay`
function periodKey(date, resetDay) {
    const start = new Date(date.getFullYear(), date.getMonth() - (date.getDate() < resetDay ? 1 : 0), resetDay);
    return start.getFullYear() + "-" + (start.getMonth() + 1) + "-" + resetDay;
}

function addUsage(usage, rx, tx, date, resetDay) {
    const day = date.toDateString();
    const period = periodKey(date, resetDay);
    const sameDay = usage.date === day;
    const samePeriod = usage.period === period;
    return {
        date: day,
        rx: (sameDay ? usage.rx : 0) + rx,
        tx: (sameDay ? usage.tx : 0) + tx,
        period: period,
        // Sin periodo previo (versión anterior), lo de hoy ya cuenta
        monthRx: (samePeriod ? usage.monthRx : (!usage.period && sameDay ? usage.rx : 0)) + rx,
        monthTx: (samePeriod ? usage.monthTx : (!usage.period && sameDay ? usage.tx : 0)) + tx,
        alerted: samePeriod ? (usage.alerted || 0) : 0
    };
}

// 0, 80 o 100 según lo gastado del límite
function limitLevel(bytes, limitGB) {
    if (!(limitGB > 0)) return 0;
    const ratio = bytes / (limitGB * 1024 * 1024 * 1024);
    return ratio >= 1 ? 100 : ratio >= 0.8 ? 80 : 0;
}

// ── Estado de Internet ───────────────────────────────────────────
// "ok" | "dns" | "router" | "internet"
function internetState(routerOk, internetOk, dnsOk) {
    if (internetOk) return dnsOk ? "ok" : "dns";
    return routerOk ? "internet" : "router";
}

function pingStats(history) {
    const values = (history || []).filter(v => v !== null);
    if (values.length === 0) return null;
    return {
        min: Math.min(...values),
        avg: values.reduce((a, b) => a + b, 0) / values.length,
        max: Math.max(...values)
    };
}

// ── Ping ─────────────────────────────────────────────────────────
// Rechaza cualquier cosa que ping pudiera leer como opción
function isValidHost(host) {
    return /^[A-Za-z0-9][A-Za-z0-9.\-:_]*$/.test(host || "");
}

function pingCommand(host) {
    // LC_ALL=C: en español responde "tiempo=" y no se podría leer
    return ["env", "LC_ALL=C", "ping", "-n", "-c", "1", "-W", "2", host];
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
