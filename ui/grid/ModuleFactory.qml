/*
 * File: ModuleFactory.qml
 *
 * Description:
 * One Component per module of ModuleRegistry, wired to the services.
 *
 * API:
 * - popup: NetworkPopup, which holds the services and the configuration
 * - handler: PluginHandler
 * - componentFor(id)
 *
 * Dependencies:
 * - ui/components/*Module.qml
 * - utils/ModuleRegistry.js, utils/Helpers.js
 */

import QtQuick

import "../components"
import "../../utils"
import "../../utils/Helpers.js" as Helpers
import "../../utils/ModuleRegistry.js" as Registry

QtObject {
    id: root

    property var popup: null
    property var handler: null

    function componentFor(id) {
        const info = Registry.find(id);
        return info ? _components[info.component] : null;
    }

    readonly property var _components: ({
        InternetModule: internet, SpeedModule: speed, HistoryModule: history, WifiModule: wifi,
        HotspotModule: hotspot, ConnectionModule: connection, LocationModule: location, PingModule: ping,
        SpeedTestModule: speedTest, DevicesModule: devices, UsageModule: usage,
        ConsumptionModule: consumption, ProcessesModule: processes, OutagesModule: outages,
        AlertHistoryModule: alertHistory, TraceModule: trace, DnsModule: dns, PortModule: port, SocketsModule: sockets
    })

    property Component internet: Component { InternetModule { internet: root.popup.internetService } }
    property Component speed: Component { SpeedModule { speed: root.popup.speed } }
    property Component history: Component { HistoryModule { history: root.popup.history; historySize: root.popup.historySize } }
    property Component wifi: Component { WifiModule { handler: root.handler } }
    property Component hotspot: Component { HotspotModule {} }
    property Component connection: Component { ConnectionModule { connection: root.popup.connectionService; geo: root.popup.geoService; handler: root.handler } }
    property Component location: Component { LocationModule { geo: root.popup.geoService } }
    property Component ping: Component { PingModule { ping: root.popup.pingService; handler: root.handler } }
    property Component speedTest: Component { SpeedTestModule { tester: root.popup.speedTestService; handler: root.handler } }
    property Component devices: Component {
        DevicesModule {
            scanner: root.popup.deviceService
            handler: root.handler
            aliases: Helpers.aliasMap(root.popup.config.deviceNames)
            sshUser: root.popup.config.sshUser
        }
    }
    property Component usage: Component { UsageModule { usage: root.popup.usage; limitGB: root.popup.config.monthlyLimit } }
    property Component consumption: Component { ConsumptionModule { usage: root.popup.usage; handler: root.handler } }
    property Component processes: Component { ProcessesModule { service: root.popup.processService } }
    property Component trace: Component { DiagToolModule { kind: "trace"; title: Tr.tr("Traceroute"); iconName: "route"; service: root.popup.diagnosticsService } }
    property Component dns: Component { DiagToolModule { kind: "dns"; title: Tr.tr("DNS lookup"); iconName: "dns"; service: root.popup.diagnosticsService } }
    property Component port: Component { DiagToolModule { kind: "port"; title: Tr.tr("Port check"); iconName: "lan"; service: root.popup.diagnosticsService } }
    property Component sockets: Component { SocketsModule { service: root.popup.socketsService } }
    property Component alertHistory: Component { AlertHistoryModule { alerts: root.popup.alertService } }
    property Component outages: Component { OutagesModule { log: root.popup.outageLog; handler: root.handler } }
}
