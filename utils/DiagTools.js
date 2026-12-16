/*
 * File: DiagTools.js
 *
 * Description:
 * Commands and output parsing for the on-demand diagnostic tools
 * (traceroute, DNS lookup, port check). No I/O: DiagnosticsService runs them.
 *
 * Responsibilities:
 * - Turn what the user typed into a safe command (host as an argument).
 * - Turn the command output into a result the interface can show.
 *
 * Dependencies:
 * - utils/Helpers.js (parseTarget)
 */

.import "Helpers.js" as Helpers

var KINDS = ["trace", "dns", "port"];

// Puerto por defecto de una URL sin puerto explícito
function _defaultPort(text) {
    return /^https:/i.test(text) ? 443 : /^http:/i.test(text) ? 80 : 0;
}

// → { ok, host, port, error: "" | "empty" | "scheme" | "invalid" | "port" }
function parseInput(kind, text) {
    const raw = (text || "").trim();
    let port = 0;
    let hostText = raw;
    if (kind === "port") {
        // "host:puerto", "host puerto" o URL (https → 443)
        const spaced = raw.match(/^(.+?)\s+(\d+)$/);
        const colon = raw.match(/^(?:[A-Za-z][A-Za-z0-9+.-]*:\/\/)?([^\/:\s]+|\[[^\]]+\]):(\d+)(?:\/.*)?$/);
        if (spaced) {
            hostText = spaced[1];
            port = Number(spaced[2]);
        } else if (colon) {
            hostText = colon[1];
            port = Number(colon[2]);
        } else {
            port = _defaultPort(raw);
        }
        if (port === 0 && raw !== "") return { ok: false, host: "", port: 0, error: "port" };
        if (port < 1 || port > 65535) return raw === "" ? { ok: false, host: "", port: 0, error: "empty" }
            : { ok: false, host: "", port: port, error: "port" };
    }
    const parsed = Helpers.parseTarget(hostText);
    if (!parsed.ok) return { ok: false, host: "", port: 0, error: parsed.error };
    return { ok: true, host: parsed.host, port: port, family: parsed.family, error: "" };
}

// Siempre con el host como argumento; LC_ALL=C para leer la salida
function command(kind, host, port, timeout) {
    const t = String(timeout || 3);
    if (kind === "trace") {
        const script = 'exec 2>&1; PATH="$PATH:/usr/sbin:/sbin"; if command -v traceroute >/dev/null; '
            + 'then exec traceroute -n -q 1 -w 1 -m 20 "$1"; else exec tracepath -n -m 20 "$1"; fi';
        return ["env", "LC_ALL=C", "sh", "-c", script, "trace", host];
    }
    if (kind === "dns")
        return ["env", "LC_ALL=C", "getent", "ahosts", host];
    const script = 'exec 2>&1; if command -v nc >/dev/null; then exec nc -z -w "$3" "$1" "$2"; fi; '
        + 'exec timeout "$3" bash -c \'exec 3<>/dev/tcp/"$0"/"$1"\' "$1" "$2"';
    return ["env", "LC_ALL=C", "sh", "-c", script, "port", host, String(port), t];
}

// getent ahosts: "93.184.216.34  STREAM example.com" (una línea por tipo de socket)
function parseDns(output) {
    const seen = [];
    for (const line of (output || "").split("\n")) {
        const address = line.trim().split(/\s+/)[0];
        if (address && seen.indexOf(address) < 0 && (Helpers.isIPv4(address) || Helpers.isIPv6(address)))
            seen.push(address);
    }
    return seen.map(address => ({ address: address, family: address.indexOf(":") >= 0 ? 6 : 4 }));
}

// Líneas de traceroute/tracepath → [{ hop, address, ms }]; "*" = sin respuesta
function parseTrace(output) {
    const hops = [];
    for (const line of (output || "").split("\n")) {
        const match = line.match(/^\s*(\d+)\??:?\s+(.*)$/);
        if (!match) continue;
        const rest = match[2];
        const address = rest.match(/([0-9]{1,3}(?:\.[0-9]{1,3}){3}|[0-9a-fA-F:]{3,}[0-9a-fA-F])/);
        const ms = rest.match(/([\d.]+)\s*ms/);
        if (/^\s*\*/.test(rest) || /no reply/.test(rest))
            hops.push({ hop: Number(match[1]), address: "", ms: -1 });
        else if (address)
            hops.push({ hop: Number(match[1]), address: address[1], ms: ms ? Number(ms[1]) : -1 });
    }
    return hops;
}

// → { state: "open" | "closed" | "error", detail }
function parsePort(output, exitCode) {
    if (exitCode === 0) return { state: "open", detail: "" };
    if (/name or service not known|unknown host|bad address|resolve/i.test(output)) return { state: "error", detail: "dns" };
    if (exitCode === 127 || /not found/i.test(output)) return { state: "error", detail: "tool" };
    return { state: "closed", detail: /refused/i.test(output) ? "refused" : "timeout" };
}
