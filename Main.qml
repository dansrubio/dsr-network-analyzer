/*
 * File: Main.qml
 *
 * Description:
 * Entry point for the Network Analyzer widget. Orchestrates the speed
 * and device services and provides the bar pill and popout content.
 *
 * Responsibilities:
 * - Instantiate network speed and device scanner services.
 * - Render horizontal and vertical bar pills with download/upload speeds.
 * - Provide the popout when the widget is clicked.
 *
 * Dependencies:
 * - modules/services/NetworkSpeedService.qml
 * - modules/services/DeviceScannerService.qml
 * - ui/popups/NetworkPopup.qml
 * - utils/Helpers.js
 */

import QtQuick
import qs.Common
import qs.Services
import qs.Widgets
import qs.DCommon.Widgets
import qs.Modules.Plugins

import "modules/services"
import "modules/handler"
import "ui/popups"
import "utils/Helpers.js" as Helpers

PluginComponent {
    id: root

    property var speedService: NetworkSpeedService {}
    property var deviceService: DeviceScannerService {}

    // ── Pill horizontal (barras superior/inferior) ─────────────────
    horizontalBarPill: Component {
        Row {
            spacing: Theme.spacingS

            DIcon {
                name: "network_check"
                size: root.iconSize
                color: Theme.widgetIconColor
                anchors.verticalCenter: parent.verticalCenter
            }

            StyledText {
                text: `↓ ${Helpers.formatSpeed(root.speedService.speed.rx)}`
                font.pixelSize: root.textSize
                color: Theme.widgetTextColor
                anchors.verticalCenter: parent.verticalCenter
            }

            StyledText {
                text: `↑ ${Helpers.formatSpeed(root.speedService.speed.tx)}`
                font.pixelSize: root.textSize
                color: Theme.widgetTextColor
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }

    // ── Pill vertical (barras laterales / docks) ───────────────────
    verticalBarPill: Component {
        Column {
            spacing: Theme.spacingXS

            DIcon {
                name: "network_check"
                size: root.iconSize
                color: Theme.widgetIconColor
                anchors.horizontalCenter: parent.horizontalCenter
            }

            StyledText {
                text: `↓ ${Helpers.formatSpeed(root.speedService.speed.rx)}`
                font.pixelSize: root.textSize
                color: Theme.widgetTextColor
                anchors.horizontalCenter: parent.horizontalCenter
            }

            StyledText {
                text: `↑ ${Helpers.formatSpeed(root.speedService.speed.tx)}`
                font.pixelSize: root.textSize
                color: Theme.widgetTextColor
                anchors.horizontalCenter: parent.horizontalCenter
            }
        }
    }

    // ── Popout ──────────────────────────────────────────────────────
    popoutWidth: 360
    popoutHeight: 480

    popoutContent: Component {
        NetworkPopup {
            speed: root.speedService.speed
            devices: root.deviceService.devices
            localIP: root.deviceService.localIP
        }
    }
}