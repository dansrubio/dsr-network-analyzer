/*
 * File: Helpers.js
 *
 * Description:
 * Reusable formatting and utility functions for the plugin.
 *
 * Responsibilities:
 * - Human-readable speed formatting.
 * - MAC address formatting.
 * - Parsers and pure logic used by the services (testable without the shell).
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
    showConsumption: true,
    showOutages: true,
    showProcesses: true,
    showHotspot: true,
    language: "auto",
    summaryOrder: ["internet", "speed", "history", "usage", "speedtest"],
    networkOrder: ["wifi", "connection", "location", "hotspot"],
    activityOrder: ["consumption", "outages", "processes"],
    monthlyLimit: 0,
    resetDay: 1,
    testSize: "10",
    testEveryHours: "0",    // 0 = sin pruebas programadas
    barStyle: "stacked",
    barIcon: true,
    barPing: false,
    refreshInterval: 3,
    pingInterval: 10,
    pingServers: [
        { name: "Cloudflare DNS", host: "1.1.1.1" },
        { name: "Google DNS", host: "8.8.8.8" },
        { name: "Google", host: "google.com" },
        { name: "Cloudflare", host: "cloudflare.com" }
    ],
    layout: null,    // null = se deriva de los ajustes v1 (ver LayoutModel.js)
    publicLookup: true,
    realLocation: "",
    alertNewDevices: true,
    deviceNames: [],
    scanInterval: 30,
    adaptiveScan: true,
    checkInterval: 30,
    notifyStyle: "desktop",
    alertConnection: true,
    alertVpn: true,
    alertInterface: true,
    alertLatency: 0,
    alertIpChange: true,
    alertProcessMB: 0,    // MB/s por programa, 0 = desactivado
    latencySamples: 3,
    processCount: 5,
    sshUser: "",
    reportPublicInfo: false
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
        localIP: address ? address.local : "",
        broadcast: address ? (address.broadcast || "") : ""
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

// ── Orden guardado (ajustes v1) ──────────────────────────────────
// Sin claves desconocidas y con las nuevas al final
function orderedKeys(saved, defaults) {
    const keys = (saved || []).filter((k, i) => defaults.indexOf(k) >= 0 && saved.indexOf(k) === i);
    return keys.concat(defaults.filter(k => keys.indexOf(k) < 0));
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
    const before = { rx: sameDay ? usage.rx : 0, tx: sameDay ? usage.tx : 0 };
    return {
        days: _accumulate(usage.days, dayKey(date), before, rx, tx, 62),
        months: _accumulate(usage.months, dayKey(date).substring(0, 7), before, rx, tx, 12),
        counters: usage.counters,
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

function dayKey(date) {
    const two = n => (n < 10 ? "0" : "") + n;
    return date.getFullYear() + "-" + two(date.getMonth() + 1) + "-" + two(date.getDate());
}

// Suma a la entrada `key` de [{ key, rx, tx }] y conserva las `keep` últimas.
// `before` es lo ya contado hoy por una versión sin historial.
function _accumulate(list, key, before, rx, tx, keep) {
    const items = (list || []).slice();
    const last = items[items.length - 1];
    if (last && last.key === key)
        items[items.length - 1] = { key: key, rx: last.rx + rx, tx: last.tx + tx };
    else
        items.push({ key: key, rx: (items.length ? 0 : before.rx) + rx, tx: (items.length ? 0 : before.tx) + tx });
    return items.slice(-keep);
}

// Un valor por cada día del mes de `date`
function monthDays(days, date) {
    const byKey = {};
    for (const item of days || [])
        byKey[item.key] = item;
    const count = new Date(date.getFullYear(), date.getMonth() + 1, 0).getDate();
    const prefix = dayKey(date).substring(0, 8);
    const result = [];
    for (let day = 1; day <= count; day++) {
        const item = byKey[prefix + (day < 10 ? "0" : "") + day];
        result.push({ label: String(day), rx: item ? item.rx : 0, tx: item ? item.tx : 0 });
    }
    return result;
}

// Tráfico desde la última muestra guardada, si el equipo no se ha reiniciado
function counterGap(saved, boot, rx, tx) {
    if (!saved || !boot || saved.boot !== boot || rx < saved.rx || tx < saved.tx) return null;
    return { rx: rx - saved.rx, tx: tx - saved.tx };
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

// history: [ms | null], null = paquete perdido
function pingStats(history) {
    if (!history || history.length === 0) return null;
    const values = history.filter(v => v !== null);
    const loss = 100 * (history.length - values.length) / history.length;
    if (values.length === 0) return { min: null, avg: null, max: null, jitter: null, loss: loss };
    // Jitter: diferencia media entre respuestas consecutivas
    let changes = 0;
    for (let i = 1; i < values.length; i++)
        changes += Math.abs(values[i] - values[i - 1]);
    return {
        min: Math.min(...values),
        avg: values.reduce((a, b) => a + b, 0) / values.length,
        max: Math.max(...values),
        jitter: values.length > 1 ? changes / (values.length - 1) : 0,
        loss: loss
    };
}

// ── Ping ─────────────────────────────────────────────────────────
// Rechaza cualquier cosa que ping pudiera leer como opción
function isValidHost(host) {
    return /^[A-Za-z0-9][A-Za-z0-9.\-:_]*$/.test(host || "");
}

function isIPv6(address) {
    const parts = (address || "").split("%");
    if (parts.length > 2 || (parts.length === 2 && !/^[A-Za-z0-9._-]+$/.test(parts[1]))) return false;
    let text = parts[0];
    // Forma mixta (::ffff:1.2.3.4): el final IPv4 ocupa dos grupos
    const mixed = text.match(/^(.*:)(\d+\.\d+\.\d+\.\d+)$/);
    if (mixed) {
        if (!isIPv4(mixed[2])) return false;
        text = mixed[1] + "0:0";
    }
    const halves = text.split("::");
    if (halves.length > 2) return false;
    const groups = halves.join(":").split(":").filter(g => g !== "");
    if (!groups.every(g => /^[0-9A-Fa-f]{1,4}$/.test(g))) return false;
    if (halves.length === 2) return groups.length < 8;
    return groups.length === 8 && text.split(":").length === 8;
}

function isIPv4(address) {
    const parts = (address || "").split(".");
    return parts.length === 4 && parts.every(p => /^\d{1,3}$/.test(p) && Number(p) <= 255);
}

// Convierte lo que escribe el usuario en el nombre que entiende ping.
// Acepta host, IP, URL http(s) y "Etiqueta - URL".
// → { ok, name, host, family: 0 | 4 | 6, error: "" | "empty" | "scheme" | "invalid" }
function parseTarget(input, name) {
    let text = (input || "").trim();
    let label = (name || "").trim();
    const fail = error => ({ ok: false, name: label, host: "", family: 0, error: error });

    const markdown = text.match(/^\[[^\]]*\]\(([^)]*)\)$/);
    if (markdown) text = markdown[1].trim();
    // El guion debe ir entre espacios: "mi-servidor.com" no se parte
    const labelled = text.match(/^(.*?)\s+[-–—]\s+(\S+)$/);
    if (labelled) {
        label = label || labelled[1].trim();
        text = labelled[2];
    }
    if (!text) return fail("empty");

    let host = text;
    if (/^[A-Za-z][A-Za-z0-9+.-]*:\/\//.test(text)) {
        if (!/^https?:\/\//i.test(text)) return fail("scheme");
        try {
            host = new URL(text).hostname;
        } catch (e) {
            return fail("invalid");
        }
    } else if (text.charAt(0) === "[") {
        const bracket = text.match(/^\[([^\]]+)\](:\d+)?(\/.*)?$/);
        if (!bracket) return fail("invalid");
        host = bracket[1];
    } else if (text.split(":").length < 3) {
        host = text.replace(/\/.*$/, "").replace(/:\d+$/, "");
    }
    host = host.replace(/^\[|\]$/g, "").replace(/\.$/, "");

    let family = 0;
    if (host.indexOf(":") >= 0) {
        if (!isIPv6(host)) return fail("invalid");
        family = 6;
    } else if (/^[\d.]+$/.test(host)) {
        if (!isIPv4(host)) return fail("invalid");
        family = 4;
    } else {
        if (!isValidHost(host) || host.length > 253 || host.indexOf("..") >= 0) return fail("invalid");
        host = host.toLowerCase();
    }
    return { ok: true, name: label, host: host, family: family, error: "" };
}

var PING_INTERVALS = [2, 5, 10, 30];   // segundos
var PING_TIMEOUTS = [1, 2, 3, 5];      // segundos, enteros por BusyBox

// Lista guardada [{ name, host, interval?, timeout? }] → la que usa la interfaz.
// Las entradas antiguas con URL en `host` se arreglan aquí, sin reescribirlas.
function normalizeTargets(servers, defaultInterval) {
    return (servers || []).map(server => {
        const parsed = parseTarget(server.host, server.name);
        return {
            name: parsed.name || parsed.host || server.host || "",
            host: parsed.ok ? parsed.host : (server.host || "").trim(),
            family: parsed.family,
            interval: server.interval > 0 ? server.interval : defaultInterval,
            timeout: server.timeout > 0 ? server.timeout : 2,
            alertMs: server.alertMs > 0 ? server.alertMs : 0,
            valid: parsed.ok,
            error: parsed.error
        };
    });
}

// El host va como argumento, nunca dentro del texto del script.
// LC_ALL=C: en español responde "tiempo=" y no se podría leer.
// 2>&1: Proc solo entrega stdout y los errores (DNS, red) salen por stderr.
function pingCommand(host, timeout, family) {
    const script = 'exec 2>&1; if [ "$1" = -6 ] && command -v ping6 >/dev/null; then shift; exec ping6 "$@"; fi; exec ping "$@"';
    return ["env", "LC_ALL=C", "sh", "-c", script, "ping"]
        .concat(family === 6 ? ["-6"] : [], ["-n", "-c", "1", "-W", String(timeout || 2), host]);
}

// Salida de iputils, BusyBox o ping6 → { ms: número | -1, error: "" | "dns" | "unreachable" | "tool" | "timeout" }
function pingOutcome(output, exitCode) {
    const ms = exitCode === 0 ? parsePing(output) : -1;
    if (ms >= 0) return { ms: ms, error: "" };
    if (/name or service not known|unknown host|bad address|name resolution|no address associated/i.test(output))
        return { ms: -1, error: "dns" };
    if (/unreachable/i.test(output))
        return { ms: -1, error: "unreachable" };
    if (exitCode === 127 || /not found|invalid option|unrecognized option|operation not permitted/i.test(output))
        return { ms: -1, error: "tool" };
    return { ms: -1, error: "timeout" };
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

// Vecinos IPv6 (`ip -j -6 neigh show`): solo los que tienen MAC y no fallaron
function parseNeighbors6(text) {
    return _json((text || "").trim())
        .filter(n => n.lladdr && /:/.test(n.dst || "") && (n.state || []).indexOf("FAILED") < 0)
        .map(n => ({ ip: n.dst, mac: n.lladdr }));
}

// Une las direcciones IPv6 a cada dispositivo por MAC. Primero las globales, luego fe80.
function attachIPv6(devices, neighbors) {
    return devices.map(d => {
        const mac = normalizeMac(d.mac);
        const own = neighbors.filter(n => normalizeMac(n.mac) === mac).map(n => n.ip);
        own.sort((a, b) => (/^fe80/i.test(a) ? 1 : 0) - (/^fe80/i.test(b) ? 1 : 0));
        return Object.assign({}, d, { ip6: own });
    });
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
            isp: (data.connection && data.connection.isp) || "",
            coordinates: typeof data.latitude === "number" && typeof data.longitude === "number"
                ? data.latitude + "," + data.longitude : ""
        };
    } catch (e) {
        return null;
    }
}

// ── Cortes de Internet ───────────────────────────────────────────
// Lista [{ start, end, seen, cause }], la más reciente primero. end 0 = sigue.
// `failStart` es el inicio de un fallo ya confirmado, o 0.
function updateOutages(list, state, now, failStart) {
    const items = (list || []).slice();
    let opened = null;
    let closed = null;
    // Sin comprobaciones durante un rato (equipo suspendido o apagado)
    if (items.length && !items[0].end && now - items[0].seen > 180000)
        items[0] = Object.assign({}, items[0], { end: items[0].seen });

    const open = items.length && !items[0].end;
    if (open) {
        items[0] = Object.assign({}, items[0], state === "ok" ? { end: now, seen: now } : { seen: now });
        if (state === "ok") closed = items[0];
    } else if (state !== "ok" && failStart) {
        opened = { start: failStart, end: 0, seen: now, cause: state };
        items.unshift(opened);
    }
    return { list: items.slice(0, 200), opened: opened, closed: closed };
}

function formatDuration(ms) {
    const seconds = Math.max(0, Math.round(ms / 1000));
    if (seconds < 60) return seconds + " s";
    const minutes = Math.round(seconds / 60);
    if (minutes < 60) return minutes + " min";
    return Math.floor(minutes / 60) + " h " + (minutes % 60) + " min";
}

// Milisegundos sin Internet desde `since`
function downtime(list, since, now) {
    return (list || []).reduce((total, o) => total + Math.max(0, (o.end || now) - Math.max(o.start, since)), 0);
}

function outagesCsv(list) {
    const stamp = ms => ms ? new Date(ms).toISOString() : "";
    return ["start,end,seconds,cause"].concat((list || []).map(o =>
        [stamp(o.start), stamp(o.end), o.end ? Math.round((o.end - o.start) / 1000) : "", o.cause].join(","))).join("\n");
}

// ── Avisos ───────────────────────────────────────────────────────
// Las últimas `samples` medidas superan el umbral (perder el paquete cuenta)
function sustainedAbove(history, threshold, samples) {
    if (!(threshold > 0) || !history || history.length < samples) return false;
    return history.slice(-samples).every(v => v === null || v > threshold);
}

// ── Dispositivos ─────────────────────────────────────────────────
function normalizeMac(mac) {
    return (mac || "").trim().toUpperCase().replace(/-/g, ":");
}

function isValidMac(mac) {
    return /^([0-9A-F]{2}:){5}[0-9A-F]{2}$/.test(normalizeMac(mac));
}

// Equipos con etiqueta que ahora no responden: se pueden encender
function offlineDevices(names, lastIPs, online) {
    const present = online.map(d => normalizeMac(d.mac));
    return Object.keys(names).filter(mac => isValidMac(mac) && present.indexOf(mac) < 0)
        .map(mac => ({ ip: lastIPs[mac] || "", mac: mac, vendor: "", host: "", privateMac: false, offline: true }));
}

function isValidUser(user) {
    return /^[A-Za-z0-9_][A-Za-z0-9._-]*$/.test(user || "");
}

// ── Procesos ─────────────────────────────────────────────────────
// Salida de `ss -tinpHO state established` → { conexión: { name, sent, received } }
function parseSs(text) {
    const result = {};
    for (const line of text.split("\n")) {
        const user = line.match(/users:\(\("([^"]*)",pid=(\d+)/);
        if (!user) continue;
        const columns = line.trim().split(/\s+/);
        const local = columns[2];
        const peer = columns[3];
        if (/^(127\.|\[::1\]|\[::ffff:127\.)/.test(peer)) continue;   // tráfico local
        const sent = line.match(/\bbytes_acked:(\d+)/);
        const received = line.match(/\bbytes_received:(\d+)/);
        result[user[2] + " " + local + " " + peer] = {
            name: user[1],
            sent: sent ? Number(sent[1]) : 0,
            received: received ? Number(received[1]) : 0
        };
    }
    return result;
}

// Salida de `ss -H -tuanp` → { listening, connections }. Sin permisos solo salen los programas propios.
function parseSockets(text) {
    const listening = [], connections = [];
    for (const line of (text || "").split("\n")) {
        const c = line.trim().split(/\s+/);
        if (c.length < 6 || (c[0] !== "tcp" && c[0] !== "udp")) continue;
        const user = line.match(/users:\(\("([^"]*)"/);
        const name = user ? user[1] : "";
        const local = c[4].match(/^(.*):(\d+)$/), peer = c[5].match(/^(.*):(\d+)$/);
        if (!local) continue;
        const loopback = /^(127\.|\[?::1\]?$|\[::ffff:127\.)/.test(local[1]);
        const unconnected = c[5] === "*:*" || /^\[?::\]?:\*$/.test(c[5]) || !peer || peer[2] === "0";
        if (c[1] === "LISTEN" || (c[0] === "udp" && unconnected)) {
            listening.push({ proto: c[0], address: local[1], port: Number(local[2]), name: name, local: loopback });
        } else if (peer && !/^(127\.|\[::1\]|\[::ffff:127\.)/.test(c[5]) && (c[1] === "ESTAB" || c[0] === "udp")) {
            connections.push({ proto: c[0], port: Number(peer[2]), name: name });
        }
    }
    return { listening: listening, connections: connections };
}

var PORT_LABELS = { "tcp/443": "HTTPS", "udp/443": "QUIC", "tcp/80": "HTTP", "udp/53": "DNS", "tcp/53": "DNS",
                    "tcp/853": "DNS over TLS", "tcp/22": "SSH", "udp/123": "NTP", "tcp/993": "IMAP", "tcp/587": "SMTP" };

// Conexiones agrupadas por protocolo según el puerto de destino, de más a menos
function protocolSummary(connections) {
    const counts = {};
    for (const c of connections) {
        const label = PORT_LABELS[c.proto + "/" + c.port] || (c.proto.toUpperCase() + " " + c.port);
        counts[label] = (counts[label] || 0) + 1;
    }
    return Object.keys(counts).map(l => ({ label: l, count: counts[l] })).sort((a, b) => b.count - a.count);
}

// Bytes por segundo por programa entre dos lecturas
function processRates(previous, next, seconds, count) {
    const totals = {};
    for (const key in next) {
        const before = previous[key];
        if (!before) continue;
        const name = next[key].name;
        const total = totals[name] || (totals[name] = { name: name, down: 0, up: 0 });
        total.down += Math.max(0, next[key].received - before.received) / seconds;
        total.up += Math.max(0, next[key].sent - before.sent) / seconds;
    }
    return Object.keys(totals).map(name => totals[name])
        .filter(p => p.down + p.up >= 1)
        .sort((a, b) => (b.down + b.up) - (a.down + a.up))
        .slice(0, count);
}

// ── Informe ──────────────────────────────────────────────────────
function _markdownValue(value) {
    if (value === null || value === undefined || value === "") return "—";
    return String(value).replace(/\|/g, "\\|").replace(/\n/g, " ");
}

// { sección: { clave: valor } | [ { columnas } ] } → Markdown
function reportMarkdown(report) {
    const lines = ["# DSR Network Analyzer"];
    for (const section in report) {
        const data = report[section];
        lines.push("", "## " + section);
        if (Array.isArray(data)) {
            if (!data.length) { lines.push("—"); continue; }
            const columns = Object.keys(data[0]);
            lines.push("| " + columns.join(" | ") + " |", "|" + columns.map(() => "---").join("|") + "|");
            for (const row of data)
                lines.push("| " + columns.map(c => _markdownValue(row[c])).join(" | ") + " |");
        } else {
            for (const key in data)
                lines.push("- **" + key + "**: " + _markdownValue(data[key]));
        }
    }
    return lines.join("\n");
}
