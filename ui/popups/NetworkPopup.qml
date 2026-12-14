/*
 * File: NetworkPopup.qml
 *
 * Description:
 * Popout with tabs. Modules follow the order chosen in the settings.
 *
 * Dependencies:
 * - utils/Helpers.js
 * - ui/components/*Module.qml, ui/components/ReportBar.qml
 * - utils/Tr.qml
 * - modules/handler/PluginHandler.qml
 */

import QtQuick
import qs.Common
import QtQuick.Window
import qs.Widgets
import qs.DCommon.Widgets

import "../../utils"
import "../../utils/Helpers.js" as Helpers
import "../components"
import "../../modules/handler"

Item {
    id: root

    property var speed: ({ rx: 0, tx: 0 })
    property var history: []
    property int historySize: 60
    property var usage: ({ rx: 0, tx: 0, monthRx: 0, monthTx: 0 })
    property var connectionService: null
    property var geoService: null
    property var deviceService: null
    property var pingService: null
    property var internetService: null
    property var speedTestService: null
    property var outageLog: null
    property var processService: null
    property var config: Helpers.readConfig({})

    // Solo se muestran las pestañas con algo que enseñar
    readonly property var tabs: [
        { key: "summary", text: Tr.tr("Summary"), icon: "dashboard", modules: Helpers.visibleModules(config, "summaryOrder") },
        { key: "ping", text: "Ping", icon: "network_ping", modules: config.showPing ? ["ping"] : [] },
        { key: "network", text: Tr.tr("Network"), icon: "lan", modules: Helpers.visibleModules(config, "networkOrder") },
        { key: "devices", text: Tr.tr("Devices"), icon: "devices", modules: config.showDevices ? ["devices"] : [] },
        { key: "activity", text: Tr.tr("Activity"), icon: "monitoring", modules: Helpers.visibleModules(config, "activityOrder") }
    ].filter(tab => tab.modules.length > 0)
    property string currentTab: "summary"
    readonly property int tabIndex: Math.max(0, tabs.findIndex(tab => tab.key === currentTab))
    readonly property real _maxBody: Screen.height > 0 ? Screen.height * 0.7 : 640

    implicitWidth: 400
    implicitHeight: (bar.visible ? bar.height + Theme.spacingM : 0) + Math.min(modules.implicitHeight, _maxBody)
        + report.height + Theme.spacingM

    PluginHandler {
        id: actions
    }

    DTabBar {
        id: bar
        width: parent.width
        visible: root.tabs.length > 1
        model: root.tabs
        currentIndex: root.tabIndex
        spacing: Theme.spacingXS
        onTabClicked: index => {
            root.currentTab = root.tabs[index].key;
            scroller.contentY = 0;
        }
    }

    DFlickable {
        id: scroller
        anchors.top: bar.visible ? bar.bottom : parent.top
        anchors.topMargin: bar.visible ? Theme.spacingM : 0
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: report.top
        anchors.bottomMargin: Theme.spacingM
        contentHeight: modules.implicitHeight
        clip: true

        Column {
            id: modules
            width: scroller.width
            spacing: Theme.spacingM

            StyledText {
                width: parent.width
                visible: root.tabs.length === 0
                text: Tr.tr("All modules are off. Turn them on in the plugin settings.")
                color: Theme.surfaceVariantText
            }

            Repeater {
                model: root.tabs.length > 0 ? root.tabs[root.tabIndex].modules : []

                Loader {
                    required property string modelData

                    width: modules.width
                    sourceComponent: ({
                        speed: speedModule, history: historyModule, usage: usageModule,
                        internet: internetModule, speedtest: speedTestModule, ping: pingModule,
                        wifi: wifiModule, connection: connectionModule, location: locationModule,
                        devices: devicesModule, consumption: consumptionModule, outages: outagesModule,
                        processes: processesModule, hotspot: hotspotModule
                    })[modelData]
                }
            }
        }
    }

    ReportBar {
        id: report
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        popup: root
        handler: actions
    }

    Component { id: consumptionModule; ConsumptionModule { usage: root.usage } }
    Component { id: outagesModule; OutagesModule { log: root.outageLog; handler: actions } }
    Component { id: processesModule; ProcessesModule { service: root.processService } }
    Component { id: hotspotModule; HotspotModule {} }
    Component { id: speedModule; SpeedModule { speed: root.speed } }
    Component { id: historyModule; HistoryModule { history: root.history; historySize: root.historySize } }
    Component { id: usageModule; UsageModule { usage: root.usage; limitGB: root.config.monthlyLimit } }
    Component { id: internetModule; InternetModule { internet: root.internetService } }
    Component { id: speedTestModule; SpeedTestModule { tester: root.speedTestService } }
    Component { id: pingModule; PingModule { ping: root.pingService } }
    Component { id: wifiModule; WifiModule { handler: actions } }
    Component { id: connectionModule; ConnectionModule { connection: root.connectionService; geo: root.geoService; handler: actions } }
    Component { id: locationModule; LocationModule { geo: root.geoService } }
    Component { id: devicesModule; DevicesModule { scanner: root.deviceService; handler: actions; aliases: Helpers.aliasMap(root.config.deviceNames); sshUser: root.config.sshUser } }
}
