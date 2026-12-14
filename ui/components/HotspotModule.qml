/*
 * File: HotspotModule.qml
 *
 * Description:
 * Create, start and stop a Wi-Fi hotspot through the shell.
 *
 * Dependencies:
 * - ModuleCard.qml
 * - DMSNetworkService (shell hotspot support)
 * - utils/Tr.qml
 */

import QtQuick
import qs.Common
import qs.Widgets
import qs.DCommon.Widgets
import qs.Services

import "../../utils"

ModuleCard {
    id: root

    readonly property bool available: DMSNetworkService.hotspotAvailable === true
    readonly property bool on: DMSNetworkService.hotspotEnabled === true
    readonly property bool configured: DMSNetworkService.hotspotConfigured === true
    property bool editing: false

    iconName: "wifi_tethering"
    title: Tr.tr("Hotspot")
    trailingText: on ? DMSNetworkService.hotspotSSID : ""

    StyledText {
        width: parent.width
        visible: !root.available
        text: Tr.tr("This computer or shell version cannot create a hotspot.")
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.surfaceVariantText
    }
    StyledText {
        width: parent.width
        visible: root.available && DMSNetworkService.hotspotWouldDisconnectWifi === true
        text: Tr.tr("Starting it will disconnect your current Wi-Fi.")
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.error
    }

    DTextField {
        id: ssid
        width: parent.width
        visible: root.available && !root.on && (root.editing || !root.configured)
        placeholderText: Tr.tr("Network name")
        text: DMSNetworkService.hotspotSSID || ""
    }
    DTextField {
        id: password
        width: parent.width
        visible: ssid.visible
        placeholderText: Tr.tr("Password (8 characters or more)")
        echoMode: TextInput.Password
        showPasswordToggle: true
    }

    Flow {
        width: parent.width
        spacing: Theme.spacingXS
        visible: root.available

        DButton {
            variant: root.on ? "filled" : "tonal"
            enabled: DMSNetworkService.hotspotBusy !== true
                && (root.on || !ssid.visible || (ssid.text.trim() !== "" && password.text.length >= 8))
            iconName: root.on ? "stop" : "play_arrow"
            text: root.on ? Tr.tr("Stop hotspot") : Tr.tr("Start hotspot")
            onClicked: {
                if (root.on)
                    DMSNetworkService.stopHotspot();
                else if (ssid.visible)
                    DMSNetworkService.configureAndStartHotspot(ssid.text.trim(), password.text);
                else
                    DMSNetworkService.startHotspot();
                root.editing = false;
            }
        }
        DButton {
            visible: !root.on && root.configured && !root.editing
            variant: "tonal"
            iconName: "edit"
            text: Tr.tr("Change name or password")
            onClicked: root.editing = true
        }
    }
}
