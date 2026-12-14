/*
 * File: ReportBar.qml
 *
 * Description:
 * Buttons that copy a report of everything the popout knows, as Markdown
 * or JSON. Public IP and location are left out unless enabled.
 *
 * Dependencies:
 * - modules services passed by NetworkPopup
 * - modules/handler/PluginHandler.qml
 * - DMSNetworkService (shell)
 * - utils/Helpers.js, utils/Tr.qml
 */

import QtQuick
import qs.Common
import qs.DCommon.Widgets
import qs.Services

import "../../utils"
import "../../utils/Helpers.js" as Helpers

Row {
    id: root

    property var popup: null      // NetworkPopup, con los servicios
    property var handler: null

    spacing: Theme.spacingXS

    function build() {
        const p = popup;
        const c = p.connectionService;
        const stamp = ms => ms ? Qt.formatDateTime(new Date(ms), "yyyy-MM-dd hh:mm") : "";
        const names = Object.assign({}, Helpers.aliasMap(p.config.deviceNames), p.deviceService.labels);
        const report = {
            connection: {
                date: stamp(Date.now()),
                internet: p.internetService.state,
                vpn: c.vpnState,
                interface: c.lanInterface,
                localIP: c.localIP,
                gateway: c.gateway,
                wifi: DMSNetworkService.wifiConnected ? DMSNetworkService.currentWifiSSID + " (" + DMSNetworkService.wifiSignalStrength + "%)" : ""
            },
            usage: {
                today: Helpers.formatBytes((p.usage.rx || 0) + (p.usage.tx || 0)),
                month: Helpers.formatBytes((p.usage.monthRx || 0) + (p.usage.monthTx || 0)),
                speedTestDown: p.speedTestService.download >= 0 ? Helpers.formatSpeed(p.speedTestService.download) : "",
                speedTestUp: p.speedTestService.upload >= 0 ? Helpers.formatSpeed(p.speedTestService.upload) : ""
            },
            ping: p.config.pingServers.map(server => {
                const result = p.pingService.results[(server.host || "").trim()];
                return { name: server.name, host: server.host, ms: result && result.last >= 0 ? result.last : "" };
            }),
            devices: p.deviceService.devices.map(d => ({
                ip: d.ip, mac: d.mac.toUpperCase(), name: names[Helpers.normalizeMac(d.mac)] || d.host || "", vendor: d.vendor
            })),
            outages: p.outageLog.outages.map(o => ({
                start: stamp(o.start), end: stamp(o.end), duration: o.end ? Helpers.formatDuration(o.end - o.start) : "", cause: o.cause
            }))
        };
        const info = p.geoService.publicInfo;
        if (p.config.reportPublicInfo && info)
            report["public"] = { ip: info.ip, place: info.place, provider: info.isp };
        return report;
    }

    DButton {
        variant: "tonal"
        iconName: "summarize"
        text: Tr.tr("Copy report")
        onClicked: root.handler.copy(Helpers.reportMarkdown(root.build()), Tr.tr("Report copied"))
    }
    DButton {
        variant: "tonal"
        iconName: "data_object"
        text: "JSON"
        onClicked: root.handler.copy(JSON.stringify(root.build(), null, 2), Tr.tr("Report copied"))
    }
}
