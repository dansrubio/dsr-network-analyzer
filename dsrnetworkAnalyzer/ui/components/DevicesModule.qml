/*
 * File: DevicesModule.qml
 *
 * Description:
 * Popout module listing the devices found on the local network.
 *
 * Responsibilities:
 * - Keep track of the expanded device.
 * - Forward row actions to the scanner service and the handler.
 *
 * Dependencies:
 * - ui/components/ModuleCard.qml
 * - ui/components/DeviceRow.qml
 */

import QtQuick
import qs.Common
import qs.Widgets
import qs.DCommon.Widgets

ModuleCard {
    id: root

    property var scanner: null
    property var handler: null
    property string expandedIP: ""
    property var aliases: ({})

    readonly property string error: scanner ? scanner.error : ""
    readonly property string fixCommand: 'sudo setcap cap_net_raw+ep "$(PATH="$PATH:/usr/sbin" command -v arp-scan)"'

    readonly property var devices: scanner ? scanner.devices : []

    iconName: "devices"
    accentColor: Theme.tertiary
    title: I18n.trFor("dsrnetworkAnalyzer", "Connected Devices")
    trailingText: String(devices.length)

    // Aviso visible cuando arp-scan no puede hacer su trabajo
    StyledText {
        width: parent.width
        visible: root.error !== ""
        text: root.error === "permission" ? I18n.trFor("dsrnetworkAnalyzer", "arp-scan has no permission: partial list.")
            : root.error === "missing" ? I18n.trFor("dsrnetworkAnalyzer", "arp-scan is not installed: partial list.")
            : I18n.trFor("dsrnetworkAnalyzer", "arp-scan failed: partial list.")
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.error
    }

    Flow {
        width: parent.width
        spacing: Theme.spacingXS

        DButton {
            variant: "tonal"
            iconName: "refresh"
            text: root.scanner && root.scanner.scanning ? I18n.trFor("dsrnetworkAnalyzer", "Scanning…") : I18n.trFor("dsrnetworkAnalyzer", "Scan now")
            onClicked: root.scanner.scanDevices()
        }
        DButton {
            visible: root.error === "permission"
            variant: "tonal"
            iconName: "content_copy"
            text: I18n.trFor("dsrnetworkAnalyzer", "Copy fix command")
            onClicked: root.handler.copy(root.fixCommand)
        }
    }

    Repeater {
        model: root.devices

        DeviceRow {
            required property var modelData

            width: parent.width
            device: modelData
            alias: root.aliases[modelData.mac.toUpperCase()] || ""
            isNew: root.scanner.newMacs.indexOf(modelData.mac.toUpperCase()) >= 0
            isGateway: modelData.ip === root.scanner.gateway
            expanded: modelData.ip === root.expandedIP
            pingResult: root.scanner.pingResults[modelData.ip]

            onToggled: root.expandedIP = expanded ? "" : modelData.ip
            onCopyRequested: text => root.handler.copy(text)
            onPingRequested: root.scanner.ping(modelData.ip)
            onOpenRequested: root.handler.openWeb(modelData.ip)
        }
    }

    StyledText {
        width: parent.width
        visible: root.devices.length === 0
        text: I18n.trFor("dsrnetworkAnalyzer", "No devices detected yet")
        color: Theme.surfaceVariantText
        font.pixelSize: Theme.fontSizeSmall
    }
}
