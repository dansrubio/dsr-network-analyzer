/*
 * File: AlertLog.js
 *
 * Description:
 * Pure helpers for the alert history and the new alerts.
 *
 * Responsibilities:
 * - Keep a bounded history of alerts, newest first.
 * - Decide when the public IP changed and which programs use too much bandwidth.
 *
 * Dependencies:
 * - None.
 */

var MAX_ENTRIES = 100;
var LATENCY_LIMITS = [0, 50, 100, 200, 500];   // 0 = usar el umbral global

// → lista nueva, la más reciente primero
function record(list, entry, max) {
    return [entry].concat(list || []).slice(0, max || MAX_ENTRIES);
}

// Solo cuenta si había una IP conocida y ahora hay otra distinta
function ipChanged(previous, current) {
    return !!previous && !!current && previous !== current;
}

// processes: [{ name, down, up }] en bytes/s. limitMB: MB/s, 0 = desactivado
function heavyProcesses(processes, limitMB) {
    if (!(limitMB > 0)) return [];
    return (processes || []).filter(p => p.down + p.up >= limitMB * 1000000);
}

// Umbral de latencia de un destino: el suyo, o el global si no tiene
function latencyLimit(target, globalMs) {
    return target && target.alertMs > 0 ? target.alertMs : globalMs;
}
