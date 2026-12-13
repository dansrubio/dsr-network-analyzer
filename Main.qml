/*
 * File: Main.qml
 *
 * Description:
 * Entry point for the Network Analyzer widget. Orchestrates the speed
 * and device services and provides the bar pill and popout content.
 *
 * Responsibilities:
 * - Instantiate network speed and device scanner services.
 * - Expose bar pill text and icon.
 * - Render the popout when the widget is clicked.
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

// Componentes locales
import "modules/services"
import "modules/handler"
import "ui/popups"

// Utilidades JS
import "utils/Helpers.js" as Helpers

PluginComponent {
    id: root

    property var speedService: NetworkSpeedService {}
    property var deviceService: DeviceScannerService {}

    pillIcon: "network_check"
    pillText: {
        const s = speedService.speed;
        return `↓ ${Helpers.formatSpeed(s.rx)} ↑ ${Helpers.formatSpeed(s.tx)}`;
    }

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