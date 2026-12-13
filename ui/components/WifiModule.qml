/*
 * File: WifiModule.qml
 *
 * Description:
 * Wi-Fi network name and signal strength.
 *
 * Dependencies:
 * - ModuleCard.qml
 * - DMSNetworkService (shell)
 */

import QtQuick
import qs.Common
import qs.Widgets
import qs.DCommon.Widgets
import qs.Services

ModuleCard {
    id: root

    readonly property bool connected: DMSNetworkService.wifiConnected
    readonly property int strength: DMSNetworkService.wifiSignalStrength

    iconName: connected ? "wifi" : "wifi_off"
    title: "Wi-Fi"
    trailingText: connected ? strength + "%" : ""

    StyledText {
        width: parent.width
        text: root.connected ? DMSNetworkService.currentWifiSSID : I18n.trFor("dsrnetworkAnalyzer", "Not connected over Wi-Fi")
        font.pixelSize: Theme.fontSizeMedium
        color: Theme.surfaceText
    }
    Rectangle {
        visible: root.connected
        width: parent.width
        height: 8
        radius: 4
        color: Theme.surfaceContainerHighest

        Rectangle {
            width: parent.width * root.strength / 100
            height: parent.height
            radius: parent.radius
            color: root.strength >= 60 ? Theme.primary : root.strength >= 35 ? Theme.tertiary : Theme.error
        }
    }
}
