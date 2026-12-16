/*
 * File: DataExport.js
 *
 * Description:
 * Speed test history, its schedule and the CSV/JSON exports of speed,
 * latency and data usage. No I/O.
 *
 * Responsibilities:
 * - Keep a bounded speed history and decide when a scheduled test is due.
 * - Summarize the trend of the last tests.
 * - Build CSV text for speed, latency and consumption.
 *
 * Dependencies:
 * - utils/Helpers.js (pingStats)
 */

.import "Helpers.js" as Helpers

var MAX_SPEEDS = 200;
var SCHEDULES = [0, 1, 6, 24];   // horas entre pruebas, 0 = desactivado

// → lista nueva, la más reciente primero
function recordSpeed(list, entry, max) {
    return [entry].concat(list || []).slice(0, max || MAX_SPEEDS);
}

// ¿Toca una prueba programada? lastTime: marca de la última, 0 si nunca
function isDue(lastTime, now, hours) {
    return hours > 0 && now - (lastTime || 0) >= hours * 3600000;
}

// Última prueba frente a la media de las anteriores (hasta 10), en %.
// → null si hay menos de dos pruebas
function trend(list) {
    if (!list || list.length < 2) return null;
    const before = list.slice(1, 11);
    const mean = key => before.reduce((sum, e) => sum + e[key], 0) / before.length;
    const change = key => mean(key) > 0 ? Math.round(100 * (list[0][key] - mean(key)) / mean(key)) : 0;
    return { down: change("down"), up: change("up"), samples: before.length };
}

// Una celda con comas, comillas o saltos de línea va entre comillas
function cell(value) {
    const text = value === null || value === undefined ? "" : String(value);
    return /[",\n]/.test(text) ? '"' + text.replace(/"/g, '""') + '"' : text;
}

function _csv(header, rows) {
    return [header.join(",")].concat(rows.map(r => r.map(cell).join(","))).join("\n");
}

function _round(value, digits) {
    return value === null || value === undefined ? "" : Number(value.toFixed(digits));
}

// Velocidades en Mbit/s, como las muestran los test de velocidad
function speedCsv(list) {
    return _csv(["time", "download_mbps", "upload_mbps", "source"], (list || []).map(e =>
        [new Date(e.time).toISOString(), _round(e.down * 8 / 1e6, 2), _round(e.up * 8 / 1e6, 2), e.source || "manual"]));
}

// targets: PingService.targets; results: PingService.results
function latencyCsv(targets, results) {
    return _csv(["name", "host", "status", "last_ms", "min_ms", "avg_ms", "max_ms", "jitter_ms", "loss_percent", "samples"],
        (targets || []).filter(t => t.valid).map(t => {
            const r = results[t.host];
            const s = r ? Helpers.pingStats(r.history) : null;
            return [t.name, t.host, r ? r.status : "pending", r && r.last >= 0 ? _round(r.last, 1) : "",
                    s ? _round(s.min, 1) : "", s ? _round(s.avg, 1) : "", s ? _round(s.max, 1) : "",
                    s ? _round(s.jitter, 1) : "", s ? _round(s.loss, 0) : "", r ? r.history.length : 0];
        }));
}

// usage.days: [{ key: "2026-12-15", rx, tx }]; usage.months: [{ key: "2026-12", rx, tx }] (bytes)
function usageCsv(usage) {
    const rows = [];
    for (const m of (usage && usage.months) || []) rows.push(["month", m.key, m.rx, m.tx]);
    for (const d of (usage && usage.days) || []) rows.push(["day", d.key, d.rx, d.tx]);
    return _csv(["period", "date", "downloaded_bytes", "uploaded_bytes"], rows);
}

function speedJson(list) {
    return JSON.stringify((list || []).map(e => ({
        time: new Date(e.time).toISOString(), download_bytes_per_second: e.down,
        upload_bytes_per_second: e.up, source: e.source || "manual" })), null, 2);
}
