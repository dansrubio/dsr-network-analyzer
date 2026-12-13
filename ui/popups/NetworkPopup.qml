/*
 * File: NetworkPopup.qml
 *
 * Description:
 * Popout view split into framed modules: current speed, speed history,
 * connection, location and connected devices. Scrolls if too tall.
 *
 * Responsibilities:
 * - Show current speeds and their history.
 * - Compose the connection, location and devices modules.
 *
 * Dependencies:
 * - utils/Helpers.js
 * - ui/components/ModuleCard.qml
 * - ui/components/SpeedGraph.qml
 * - ui/components/ConnectionModule.qml
 * - ui/components/LocationModule.qml
 * - ui/components/DevicesModule.qml
 * - ui/components/PingModule.qml
 * - modules/handler/PluginHandler.qml
 */

import QtQuick
import QtQuick.Window
import qs.Common
import qs.Widgets
import qs.DCommon.Widgets

import "../../utils/Helpers.js" as Helpers
import "../components"
import "../../modules/handler"

Item {
    id: root

    property var speed: ({ rx: 0, tx: 0 })
    property var history: []
    property int historySize: 60
    property var connectionService: null
    property var geoService: null
    property var deviceService: null
    property var pingService: null
    property var usage: ({ rx: 0, tx: 0 })
    property var config: Helpers.readConfig({})

    readonly property bool _empty: !(config.showSpeed || config.showHistory || config.showPing
        || config.showConnection || config.showLocation || config.showDevices)

    PluginHandler {
        id: actions
    }

    // El popout del shell ajusta su alto a este valor y ya añade el margen
    implicitWidth: 360
    implicitHeight: Screen.height > 0 ? Math.min(modules.implicitHeight, Screen.height * 0.75) : modules.implicitHeight

    // ── Recuadro de velocidad actual ────────────────────────────────
    component SpeedTile: Rectangle {
        id: tile

        property string label: ""
        property string iconName: ""
        property color accentColor: Theme.primary
        property real value: 0

        height: tileContent.implicitHeight + Theme.spacingS * 2
        radius: Theme.cornerRadius
        color: Theme.surfaceContainerHighest

        Column {
            id: tileContent
            anchors.centerIn: parent
            spacing: Theme.spacingXXS

            Row {
                spacing: Theme.spacingXS
                anchors.horizontalCenter: parent.horizontalCenter

                DIcon {
                    name: tile.iconName
                    size: Theme.iconSizeSmall
                    color: tile.accentColor
                    anchors.verticalCenter: parent.verticalCenter
                }
                StyledText {
                    text: tile.label
                    font.pixelSize: Theme.fontSizeSmall
                    color: Theme.surfaceVariantText
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
            StyledText {
                text: Helpers.formatSpeed(tile.value)
                font.pixelSize: Theme.fontSizeXLarge
                font.weight: Font.DemiBold
                color: tile.accentColor
                anchors.horizontalCenter: parent.horizontalCenter
            }
        }
    }

    DFlickable {
        id: scroller
        anchors.fill: parent
        contentHeight: modules.implicitHeight
        clip: true

        Column {
            id: modules
            width: scroller.width
            spacing: Theme.spacingM

            StyledText {
                width: parent.width
                visible: root._empty
                text: I18n.trFor("dsrnetworkAnalyzer", "All modules are off. Turn them on in the plugin settings.")
                color: Theme.surfaceVariantText
            }

            // ═══ MÓDULO 1: Velocidad actual ═════════════════════════════
            ModuleCard {
                width: parent.width
                iconName: "speed"
                title: I18n.trFor("dsrnetworkAnalyzer", "Network Speed")
                visible: root.config.showSpeed

                Row {
                    id: tiles
                    width: parent.width
                    spacing: Theme.spacingS

                    SpeedTile {
                        width: (tiles.width - tiles.spacing) / 2
                        label: I18n.trFor("dsrnetworkAnalyzer", "Download")
                        iconName: "arrow_downward"
                        value: root.speed.rx
                    }
                    SpeedTile {
                        width: (tiles.width - tiles.spacing) / 2
                        label: I18n.trFor("dsrnetworkAnalyzer", "Upload")
                        iconName: "arrow_upward"
                        accentColor: Theme.tertiary
                        value: root.speed.tx
                    }
                }

                StyledText {
                    width: parent.width
                    text: I18n.trFor("dsrnetworkAnalyzer", "Today") + ":  ↓ " + Helpers.formatBytes(root.usage.rx) + "   ↑ " + Helpers.formatBytes(root.usage.tx)
                    font.pixelSize: Theme.fontSizeSmall
                    color: Theme.surfaceVariantText
                }
            }

            // ═══ MÓDULO 2: Historial ════════════════════════════════════
            ModuleCard {
                width: parent.width
                iconName: "show_chart"
                title: I18n.trFor("dsrnetworkAnalyzer", "History")
                visible: root.config.showHistory
                trailingText: I18n.trFor("dsrnetworkAnalyzer", "Peak") + ": " + Helpers.formatSpeed(graph.peak)

                SpeedGraph {
                    id: graph
                    width: parent.width
                    history: root.history
                    historySize: root.historySize
                }
            }

            // ═══ MÓDULO 3: Ping ═════════════════════════════════════════
            PingModule {
                width: parent.width
                visible: root.config.showPing
                ping: root.pingService
            }

            // ═══ MÓDULO 4: Conexión y VPN ═══════════════════════════════
            ConnectionModule {
                visible: root.config.showConnection
                width: parent.width
                connection: root.connectionService
                geo: root.geoService
                handler: actions
            }

            // ═══ MÓDULO 5: Ubicación ════════════════════════════════════
            LocationModule {
                visible: root.config.showLocation
                width: parent.width
                geo: root.geoService
            }

            // ═══ MÓDULO 6: Dispositivos ═════════════════════════════════
            DevicesModule {
                visible: root.config.showDevices
                aliases: Helpers.aliasMap(root.config.deviceNames)
                width: parent.width
                scanner: root.deviceService
                handler: actions
            }
        }
    }
}
