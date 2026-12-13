/*
 * File: DeviceRow.qml
 *
 * Description:
 * One device of the local network. Tapping it shows details and actions.
 *
 * Responsibilities:
 * - Show name, vendor, IP and MAC.
 * - Request copy, ping and open-web actions.
 *
 * Dependencies:
 * - None (only shell theme and widgets).
 */

import QtQuick
import qs.Common
import qs.Widgets
import qs.DCommon.Widgets

Rectangle {
    id: root

    property var device: null
    property string alias: ""
    property bool isNew: false
    property bool isGateway: false
    property bool expanded: false
    property var pingResult: undefined

    signal toggled
    signal copyRequested(string text)
    signal pingRequested
    signal openRequested

    readonly property string deviceName: alias || device.host || device.vendor || I18n.trFor("dsrnetworkAnalyzer", "Unknown device")
    readonly property string vendorText: device.vendor || (device.privateMac
        ? I18n.trFor("dsrnetworkAnalyzer", "Private (random) MAC")
        : I18n.trFor("dsrnetworkAnalyzer", "Unknown brand"))

    height: header.height + (expanded ? details.implicitHeight + Theme.spacingS : 0)
    radius: Theme.cornerRadius
    color: Theme.surfaceContainerHighest

    Item {
        id: header
        width: parent.width
        height: 48

        DIcon {
            id: kind
            name: root.isGateway ? "router" : "devices_other"
            size: Theme.iconSizeSmall
            color: root.isGateway ? Theme.primary : Theme.tertiary
            x: Theme.spacingS
            anchors.verticalCenter: parent.verticalCenter
        }
        Column {
            anchors.left: kind.right
            anchors.right: chevron.left
            anchors.margins: Theme.spacingS
            anchors.verticalCenter: parent.verticalCenter

            StyledText {
                width: parent.width
                text: (root.isNew ? "● " + I18n.trFor("dsrnetworkAnalyzer", "New") + " · " : "") + (root.isGateway ? "Router · " : "") + root.deviceName
                maximumLineCount: 1
                font.pixelSize: Theme.fontSizeSmall
                font.weight: Font.Medium
                color: Theme.surfaceText
            }
            StyledText {
                width: parent.width
                // Si la marca ya es el título, no se repite
                text: root.deviceName === root.vendorText ? root.device.ip : root.device.ip + " · " + root.vendorText
                maximumLineCount: 1
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.surfaceVariantText
            }
        }
        DIcon {
            id: chevron
            name: root.expanded ? "expand_less" : "expand_more"
            size: Theme.iconSizeSmall
            color: Theme.surfaceVariantText
            anchors.right: parent.right
            anchors.rightMargin: Theme.spacingS
            anchors.verticalCenter: parent.verticalCenter
        }
        StateLayer {
            cornerRadius: root.radius
            onClicked: root.toggled()
        }
    }

    Column {
        id: details
        visible: root.expanded
        anchors.top: header.bottom
        x: Theme.spacingS
        width: parent.width - Theme.spacingS * 2
        spacing: Theme.spacingS

        StyledText {
            width: parent.width
            text: "MAC: " + root.device.mac.toUpperCase()
            font.pixelSize: Theme.fontSizeSmall
            color: Theme.surfaceVariantText
        }
        Flow {
            width: parent.width
            spacing: Theme.spacingXS

            DButton {
                variant: "tonal"
                iconName: "content_copy"
                text: I18n.trFor("dsrnetworkAnalyzer", "Copy IP")
                onClicked: root.copyRequested(root.device.ip)
            }
            DButton {
                variant: "tonal"
                iconName: "content_copy"
                text: I18n.trFor("dsrnetworkAnalyzer", "Copy MAC")
                onClicked: root.copyRequested(root.device.mac.toUpperCase())
            }
            DButton {
                variant: "tonal"
                iconName: "network_ping"
                text: "Ping"
                onClicked: root.pingRequested()
            }
            DButton {
                variant: "tonal"
                iconName: "open_in_browser"
                text: I18n.trFor("dsrnetworkAnalyzer", "Open web")
                onClicked: root.openRequested()
            }
        }
        StyledText {
            width: parent.width
            visible: root.pingResult !== undefined
            text: root.pingResult === -2 ? "Ping…"
                : root.pingResult === -1 ? I18n.trFor("dsrnetworkAnalyzer", "No ping reply")
                : "Ping: " + root.pingResult + " ms"
            font.pixelSize: Theme.fontSizeSmall
            color: Theme.surfaceText
        }
    }
}
