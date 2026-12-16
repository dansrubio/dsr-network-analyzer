/*
 * File: Main.qml
 *
 * Description:
 * Entry point for the Network Analyzer widget.
 *
 * Responsibilities:
 * - Instantiate speed, ping, connection, location and device services.
 * - Apply the settings: modules in the dashboard, language and bar style.
 * - Save the dashboard layout.
 * - Log outages and raise alerts in the background.
 * - Render the bar pill using NetworkWidget.
 * - Provide the popout when the widget is clicked.
 *
 * Dependencies:
 * - modules/services/NetworkSpeedService.qml
 * - modules/services/DeviceScannerService.qml
 * - modules/services/ConnectionService.qml
 * - modules/services/GeoLocationService.qml
 * - modules/services/PingService.qml
 * - modules/services/InternetStatusService.qml
 * - modules/services/SpeedTestService.qml
 * - modules/services/OutageLogService.qml
 * - modules/services/AlertService.qml
 * - modules/services/ProcessService.qml, SocketsService.qml, DiagnosticsService.qml
 * - modules/handler/PluginHandler.qml
 * - utils/Helpers.js, utils/LayoutModel.js, utils/DataExport.js, utils/Tr.qml
 * - ui/popups/NetworkPopup.qml
 * - ui/widgets/NetworkWidget.qml
 */

import QtQuick
import qs.Common
import qs.Modules.Plugins

import "modules/services"
import "modules/handler"
import "ui/popups"
import "ui/widgets"
import "utils"
import "utils/Helpers.js" as Helpers
import "utils/LayoutModel.js" as LayoutModel

PluginComponent {
    id: root

    readonly property var config: Helpers.readConfig(pluginData)
    // Nada se ejecuta antes de tener los ajustes del usuario
    readonly property bool loaded: pluginService !== null
    // Solo se mide lo que está en alguna pestaña o alimenta un aviso
    readonly property var dashboard: LayoutModel.resolve(config)
    function uses(id) { return LayoutModel.has(dashboard, id); }
    readonly property bool watchInternet: uses("internet") || uses("outages") || config.alertConnection
    readonly property string pingText: {
        if (!config.barPing || pingService.targets.length === 0) return "";
        const result = pingService.results[pingService.targets[0].host];
        return !result || result.status === "pending" ? "…" : result.last < 0 ? "✕" : Math.round(result.last) + "ms";
    }

    property var language: Binding {
        target: Tr
        property: "language"
        value: root.config.language
    }
    property var handler: PluginHandler {
        pluginService: root.pluginService
        pluginId: root.pluginId
        desktop: root.config.notifyStyle === "desktop"
    }
    property var connectionService: ConnectionService {
        active: root.loaded && (root.uses("connection") || root.uses("location") || root.uses("devices")
            || root.watchInternet || root.config.alertVpn || root.config.alertInterface)
    }
    property var speedService: NetworkSpeedService {
        interval: root.config.refreshInterval * 1000
        pluginService: root.pluginService
        pluginId: root.pluginId
        monthlyLimit: root.config.monthlyLimit
        resetDay: root.config.resetDay
        onLimitReached: level => root.handler.notifyLimit(level)
    }
    property var internetService: InternetStatusService {
        active: root.loaded && root.watchInternet
        interval: root.config.checkInterval * 1000
        gateway: root.connectionService.gateway
    }
    property var speedTestService: SpeedTestService {
        sizeMB: parseInt(root.config.testSize, 10)
        scheduleHours: parseInt(root.config.testEveryHours, 10)
        pluginService: root.pluginService
        pluginId: root.pluginId
        canRun: () => root.handler.claim("speedtest")
    }
    property var pingService: PingService {
        active: root.loaded && (root.uses("ping") || root.config.barPing || root.config.alertLatency > 0
            || root.config.pingServers.some(server => server.alertMs > 0))
        interval: root.config.pingInterval * 1000
        servers: root.config.pingServers
        pluginService: root.pluginService
        pluginId: root.pluginId
    }
    property var deviceService: DeviceScannerService {
        active: root.loaded && root.uses("devices")
        interval: root.config.scanInterval * 1000
        adaptive: root.config.adaptiveScan
        broadcast: root.connectionService.broadcast
        interfaceName: root.connectionService.lanInterface
        gateway: root.connectionService.gateway
        pluginService: root.pluginService
        pluginId: root.pluginId
        onNewDevices: devices => {
            if (root.config.alertNewDevices)
                root.handler.notifyNewDevices(devices);
        }
    }
    property var geoService: GeoLocationService {
        connection: root.connectionService
        pluginService: root.pluginService
        pluginId: root.pluginId
        lookupEnabled: root.loaded && root.config.publicLookup && (root.uses("connection") || root.uses("location"))
        manualLocation: root.config.realLocation
    }

    property var outageLog: OutageLogService {
        internet: root.internetService
        pluginService: root.pluginService
        pluginId: root.pluginId
    }
    property var alertService: AlertService {
        connection: root.connectionService
        ping: root.pingService
        outageLog: root.outageLog
        geo: root.geoService
        processes: root.processService
        handler: root.handler
        pluginService: root.pluginService
        pluginId: root.pluginId
        config: root.config
    }
    property var diagnosticsService: DiagnosticsService {
    }
    property var socketsService: SocketsService {
    }
    property var processService: ProcessService {
        count: root.config.processCount
    }

    // ── Pill horizontal ─────────────────────────────────────────────
    horizontalBarPill: Component {
        NetworkWidget {
            speed: root.speedService.speed
            barStyle: root.config.barStyle
            showIcon: root.config.barIcon
            pingText: root.pingText
            thickness: root.widgetThickness
            vertical: false
        }
    }

    // ── Pill vertical ───────────────────────────────────────────────
    verticalBarPill: Component {
        NetworkWidget {
            speed: root.speedService.speed
            barStyle: root.config.barStyle
            showIcon: root.config.barIcon
            pingText: root.pingText
            thickness: root.widgetThickness
            vertical: true
        }
    }

    // ── Popout ──────────────────────────────────────────────────────
    popoutWidth: 580
    popoutHeight: 480

    popoutContent: Component {
        NetworkPopup {
            speed: root.speedService.speed
            history: root.speedService.history
            historySize: root.speedService.historySize
            connectionService: root.connectionService
            geoService: root.geoService
            deviceService: root.deviceService
            pingService: root.pingService
            internetService: root.internetService
            speedTestService: root.speedTestService
            outageLog: root.outageLog
            processService: root.processService
            socketsService: root.socketsService
            diagnosticsService: root.diagnosticsService
            alertService: root.alertService
            usage: root.speedService.usage
            config: root.config
            onLayoutEdited: layout => root.pluginService.savePluginData(root.pluginId, "layout", layout)
        }
    }
}