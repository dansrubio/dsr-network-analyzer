/*
 * File: DiagToolModule.qml
 *
 * Description:
 * Card for one on-demand tool (traceroute, DNS lookup, port check):
 * an input, a run button and the result of the last run.
 *
 * API:
 * - service: DiagnosticsService
 * - kind: "trace" | "dns" | "port"
 *
 * Dependencies:
 * - ui/components/ModuleCard.qml
 * - utils/Tr.qml
 */

import QtQuick
import qs.Common
import qs.Widgets
import qs.DCommon.Widgets

import "../../utils"

ModuleCard {
    id: root

    property var service: null
    property string kind: "dns"
    property string error: ""

    readonly property var result: service && service.results[kind] ? service.results[kind] : null
    readonly property bool running: result !== null && result.state === "running"
    readonly property var placeholders: ({
        trace: Tr.tr("Host or IP to trace"),
        dns: Tr.tr("Name to resolve"),
        port: Tr.tr("host:port or URL (e.g. example.com:443)")
    })

    function run() {
        error = service.run(kind, input.text);
    }

    function errorText(code) {
        const texts = {
            empty: Tr.tr("Write a host or a URL"),
            scheme: Tr.tr("Only http and https URLs"),
            invalid: Tr.tr("That is not a valid host, IP or URL"),
            port: Tr.tr("Write a port from 1 to 65535")
        };
        return texts[code] || "";
    }

    function rowText(row) {
        if (kind === "dns") return "IPv" + row.family + "  " + row.address;
        if (kind === "trace") return row.hop + "  " + (row.address || "*") + (row.ms >= 0 ? "  " + row.ms + " ms" : "");
        const states = { open: Tr.tr("open"), closed: Tr.tr("closed") };
        return row.host + ":" + row.port + "  " + (states[row.state] || Tr.tr("error"))
            + (row.detail === "timeout" ? " (" + Tr.tr("Timeout") + ")" : "");
    }

    trailingText: result && result.state !== "running" && result.ms > 0 ? (result.ms / 1000).toFixed(1) + " s" : ""

    DTextField {
        id: input
        width: parent.width
        placeholderText: root.placeholders[root.kind]
        enabled: !root.running
        onTextChanged: root.error = ""
        onAccepted: root.run()
    }

    DButton {
        variant: "tonal"
        iconName: root.running ? "hourglass_empty" : "play_arrow"
        text: root.running ? Tr.tr("Running…") : Tr.tr("Run")
        enabled: !root.running
        onClicked: root.run()
    }

    StyledText {
        width: parent.width
        visible: root.error !== ""
        text: root.errorText(root.error)
        Accessible.role: Accessible.AlertMessage
        Accessible.name: text
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.error
    }

    Repeater {
        model: root.result && root.result.state === "done" ? root.result.rows : []

        StyledText {
            required property var modelData

            width: parent.width
            text: root.rowText(modelData)
            font.pixelSize: Theme.fontSizeSmall
            font.family: "monospace"
            color: modelData.state === "closed" ? Theme.error : Theme.surfaceText
        }
    }

    StyledText {
        width: parent.width
        visible: root.result !== null && root.result.state === "error"
        text: root.result && root.result.text ? root.result.text : Tr.tr("No result")
        font.pixelSize: Theme.fontSizeSmall
        Accessible.role: Accessible.AlertMessage
        Accessible.name: text
        color: Theme.error
        maximumLineCount: 6
    }
}
