/*
 * File: DevicesModule.qml
 *
 * Description:
 * Popout module listing the devices found on the local network.
 *
 * Responsibilities:
 * - Keep track of the open device and merge labels.
 * - List labelled devices that are not responding, to wake them.
 * - Forward row actions to the scanner service and the handler.
 *
 * Dependencies:
 * - ui/components/ModuleCard.qml
 * - ui/components/DeviceRow.qml
 * - utils/Helpers.js, utils/Tr.qml
 */

import QtQuick
import qs.Common
import qs.Widgets
import qs.DCommon.Widgets

import "../../utils"
import "../../utils/Helpers.js" as Helpers

ModuleCard {
    id: root

    property var scanner: null
    property var handler: null
    property string openMac: ""
    property string openMode: ""
    property var aliases: ({})           // nombres puestos en los ajustes
    property string sshUser: ""
    // La etiqueta del menú manda sobre el nombre de los ajustes
    readonly property var names: Object.assign({}, aliases, scanner ? scanner.labels : {})

    readonly property string error: scanner ? scanner.error : ""
    readonly property string fixCommand: 'sudo setcap cap_net_raw+ep "$(PATH="$PATH:/usr/sbin" command -v arp-scan)"'

    readonly property var devices: scanner
        ? scanner.devices.concat(Helpers.offlineDevices(names, scanner.lastIPs, scanner.devices)) : []

    iconName: "devices"
    accentColor: Theme.tertiary
    title: Tr.tr("Connected Devices")
    trailingText: String(scanner ? scanner.devices.length : 0)

    // Aviso visible cuando arp-scan no puede hacer su trabajo
    StyledText {
        width: parent.width
        visible: root.error !== ""
        text: root.error === "permission" ? Tr.tr("arp-scan has no permission: partial list.")
            : root.error === "missing" ? Tr.tr("arp-scan is not installed: partial list.")
            : Tr.tr("arp-scan failed: partial list.")
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.error
    }

    Flow {
        width: parent.width
        spacing: Theme.spacingXS

        DButton {
            variant: "tonal"
            iconName: "refresh"
            text: root.scanner && root.scanner.scanning ? Tr.tr("Scanning…") : Tr.tr("Scan now")
            onClicked: root.scanner.scanDevices()
        }
        DButton {
            visible: root.error === "permission"
            variant: "tonal"
            iconName: "content_copy"
            text: Tr.tr("Copy fix command")
            onClicked: root.handler.copy(root.fixCommand)
        }
    }

    Repeater {
        model: root.devices

        DeviceRow {
            required property var modelData
            readonly property string mac: Helpers.normalizeMac(modelData.mac)

            width: parent.width
            device: modelData
            alias: root.names[mac] || ""
            label: root.scanner.labels[mac] || ""
            isNew: root.scanner.newMacs.indexOf(modelData.mac.toUpperCase()) >= 0
            isGateway: modelData.ip !== "" && modelData.ip === root.scanner.gateway
            mode: mac === root.openMac ? root.openMode : ""
            pingResult: root.scanner.pingResults[modelData.ip]
            traceResult: root.scanner.traceResults[modelData.ip] || ""
            wakeResult: root.scanner.wakeResults[mac]

            onModeRequested: mode => { root.openMac = mac; root.openMode = mode; }
            onLabelEdited: text => root.scanner.setLabel(mac, text)
            onCopyRequested: text => root.handler.copy(text)
            onPingRequested: root.scanner.ping(modelData.ip)
            onTraceRequested: root.scanner.trace(modelData.ip)
            onSshRequested: root.handler.openSsh(modelData.ip, root.sshUser)
            onOpenRequested: root.handler.openWeb(modelData.ip)
            onWakeRequested: root.scanner.wake(mac)
        }
    }

    StyledText {
        width: parent.width
        visible: root.devices.length > 0
        text: Tr.tr("Right click: menu. Label a device to wake it when it is off.")
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.surfaceVariantText
    }

    StyledText {
        width: parent.width
        visible: root.devices.length === 0
        text: Tr.tr("No devices detected yet")
        color: Theme.surfaceVariantText
        font.pixelSize: Theme.fontSizeSmall
    }
}
