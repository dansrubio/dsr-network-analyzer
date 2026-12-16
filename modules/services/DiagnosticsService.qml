/*
 * File: DiagnosticsService.qml
 *
 * Description:
 * Runs the on-demand diagnostic tools (traceroute, DNS lookup, port check),
 * one at a time per tool, and keeps the last result of each.
 *
 * Public API:
 * - results: kind → { state: "idle" | "running" | "done" | "error", input, text, rows, ms }
 * - run(kind, input): returns "" or an error code ("empty" | "scheme" | "invalid" | "port")
 *
 * Dependencies:
 * - traceroute or tracepath, getent, nc or bash (/dev/tcp)
 * - Proc (shell), replaceable through `runner` in tests
 * - utils/DiagTools.js
 */

import QtQuick
import qs.Common

import "../../utils/DiagTools.js" as DiagTools

QtObject {
    id: root

    property var results: ({})
    property var runner: (command, callback, timeoutMs) => Proc.runCommand(null, command, callback, 0, timeoutMs)

    function _set(kind, value) {
        results = Object.assign({}, results, { [kind]: value });
    }

    function run(kind, input) {
        const parsed = DiagTools.parseInput(kind, input);
        if (!parsed.ok) return parsed.error;
        if (results[kind] && results[kind].state === "running") return "";
        const command = DiagTools.command(kind, parsed.host, parsed.port, 3);
        const started = Date.now();
        console.info("DiagnosticsService:", command.join(" "));
        _set(kind, { state: "running", input: input, text: "", rows: [], ms: 0 });
        runner(command, (output, exitCode) => {
            const elapsed = Date.now() - started;
            const text = (output || "").trim();
            let value = { state: "done", input: input, text: text, rows: [], ms: elapsed };
            if (kind === "dns") {
                value.rows = DiagTools.parseDns(output);
                if (value.rows.length === 0) value.state = "error";
            } else if (kind === "trace") {
                value.rows = DiagTools.parseTrace(output);
                if (value.rows.length === 0) value.state = "error";
            } else {
                const port = DiagTools.parsePort(output, exitCode);
                value.rows = [{ host: parsed.host, port: parsed.port, state: port.state, detail: port.detail }];
                if (port.state === "error") value.state = "error";
            }
            root._set(kind, value);
        }, kind === "trace" ? 60000 : 10000);
        return "";
    }
}
