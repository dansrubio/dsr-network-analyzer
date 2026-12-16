/*
 * File: DeviceRow.qml
 *
 * Description:
 * One device of the local network. Tapping it shows label and actions;
 * right click shows only the actions menu; tapping the IP copies it.
 *
 * Responsibilities:
 * - Show name, vendor, IP and MAC.
 * - Request label, copy, ping, traceroute, SSH, web and wake actions.
 *
 * Dependencies:
 * - utils/Tr.qml
 */

import QtQuick
import qs.Common
import qs.Widgets
import qs.DCommon.Widgets

import "../../utils"

Rectangle {
    id: root

    property var device: null
    property string alias: ""
    property string label: ""
    property bool isNew: false
    property bool isGateway: false
    property string mode: ""          // "" cerrado | "details" | "menu"
    property var pingResult: undefined
    property string traceResult: ""
    property var wakeResult: undefined

    signal modeRequested(string mode)
    signal labelEdited(string text)
    signal copyRequested(string text)
    signal pingRequested
    signal traceRequested
    signal sshRequested
    signal openRequested
    signal wakeRequested

    readonly property bool offline: device.offline === true
    readonly property string deviceName: alias || device.host || device.vendor || Tr.tr("Unknown device")
    readonly property string vendorText: offline ? Tr.tr("Not responding") : device.vendor || (device.privateMac
        ? Tr.tr("Private (random) MAC")
        : Tr.tr("Unknown brand"))

    readonly property var actions: {
        const mac = device.mac.toUpperCase();
        const list = [];
        if (offline)
            list.push({ icon: "power_settings_new", text: "Wake-on-LAN", run: () => root.wakeRequested() });
        if (device.ip) {
            list.push({ icon: "network_ping", text: "Ping", run: () => root.pingRequested() },
                      { icon: "route", text: "Traceroute", run: () => root.traceRequested() },
                      { icon: "terminal", text: "SSH", run: () => root.sshRequested() },
                      { icon: "open_in_browser", text: Tr.tr("Open web"), run: () => root.openRequested() },
                      { icon: "content_copy", text: Tr.tr("Copy IP"), run: () => root.copyRequested(root.device.ip) });
        }
        list.push({ icon: "content_copy", text: Tr.tr("Copy MAC"), run: () => root.copyRequested(mac) });
        return list;
    }

    height: header.height + (mode !== "" ? details.implicitHeight + Theme.spacingS : 0)
    radius: Theme.cornerRadius
    color: Theme.surfaceContainerHighest
    opacity: offline && mode === "" ? 0.6 : 1

    Item {
        id: header
        width: parent.width
        height: 48

        // Debajo del texto: así la IP recibe su propio clic
        StateLayer {
            cornerRadius: root.radius
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: mouse => {
                const wanted = mouse.button === Qt.RightButton ? "menu" : "details";
                root.modeRequested(root.mode === wanted ? "" : wanted);
            }
        }
        DIcon {
            id: kind
            name: root.isGateway ? "router" : root.offline ? "power_off" : "devices_other"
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
                text: (root.isNew ? "● " + Tr.tr("New") + " · " : "") + (root.isGateway ? "Router · " : "") + root.deviceName
                maximumLineCount: 1
                font.pixelSize: Theme.fontSizeSmall
                font.weight: Font.Medium
                color: Theme.surfaceText
            }
            Row {
                width: parent.width
                spacing: Theme.spacingXS

                StyledText {
                    id: address
                    visible: text !== ""
                    text: root.device.ip
                    font.pixelSize: Theme.fontSizeSmall
                    color: Theme.primary

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        activeFocusOnTab: true
                        Accessible.role: Accessible.Button
                        Accessible.name: Tr.tr("Copy IP") + " " + root.device.ip
                        Accessible.onPressAction: root.copyRequested(root.device.ip)
                        Keys.onReturnPressed: root.copyRequested(root.device.ip)
                        Keys.onSpacePressed: root.copyRequested(root.device.ip)
                        onClicked: root.copyRequested(root.device.ip)
                    }
                }
                StyledText {
                    visible: !!root.device.ip6 && root.device.ip6.length > 0
                    text: visible ? "· " + root.device.ip6[0] : ""
                    font.pixelSize: Theme.fontSizeSmall
                    color: Theme.primary

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        activeFocusOnTab: true
                        Accessible.role: Accessible.Button
                        Accessible.name: Tr.tr("Copy IP") + " " + root.device.ip6[0]
                        Accessible.onPressAction: root.copyRequested(root.device.ip6[0])
                        Keys.onReturnPressed: root.copyRequested(root.device.ip6[0])
                        Keys.onSpacePressed: root.copyRequested(root.device.ip6[0])
                        onClicked: root.copyRequested(root.device.ip6[0])
                    }
                }
                StyledText {
                    // Si la marca ya es el título, no se repite
                    visible: root.deviceName !== root.vendorText
                    width: parent.width - address.width - Theme.spacingXS
                    text: (address.visible ? "· " : "") + root.vendorText
                    maximumLineCount: 1
                    font.pixelSize: Theme.fontSizeSmall
                    color: Theme.surfaceVariantText
                }
            }
        }
        DIcon {
            id: chevron
            name: root.mode !== "" ? "expand_less" : "expand_more"
            size: Theme.iconSizeSmall
            color: Theme.surfaceVariantText
            anchors.right: parent.right
            anchors.rightMargin: Theme.spacingS
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    Column {
        id: details
        visible: root.mode !== ""
        anchors.top: header.bottom
        x: Theme.spacingS
        width: parent.width - Theme.spacingS * 2
        spacing: Theme.spacingS

        StyledText {
            width: parent.width
            visible: root.mode === "details"
            text: "MAC: " + root.device.mac.toUpperCase()
            font.pixelSize: Theme.fontSizeSmall
            color: Theme.surfaceVariantText
        }
        Row {
            width: parent.width
            spacing: Theme.spacingXS
            visible: root.mode === "details"

            DTextField {
                id: labelField
                width: parent.width - save.width - Theme.spacingXS
                placeholderText: Tr.tr("Label (e.g. Living room TV)")
                text: root.label
                onAccepted: root.labelEdited(text)
            }
            DButton {
                id: save
                variant: "tonal"
                iconName: "save"
                text: Tr.tr("Save")
                anchors.verticalCenter: parent.verticalCenter
                onClicked: root.labelEdited(labelField.text)
            }
        }

        Flow {
            width: parent.width
            spacing: Theme.spacingXS

            Repeater {
                model: root.actions

                DButton {
                    required property var modelData

                    variant: "tonal"
                    iconName: modelData.icon
                    text: modelData.text
                    onClicked: modelData.run()
                }
            }
        }
        StyledText {
            width: parent.width
            visible: root.pingResult !== undefined
            text: root.pingResult === -2 ? "Ping…"
                : root.pingResult === -1 ? Tr.tr("No ping reply")
                : "Ping: " + root.pingResult + " ms"
            font.pixelSize: Theme.fontSizeSmall
            color: Theme.surfaceText
        }
        StyledText {
            width: parent.width
            visible: root.wakeResult !== undefined
            text: root.wakeResult ? Tr.tr("Wake-up packet sent") : Tr.tr("Could not send the wake-up packet")
            font.pixelSize: Theme.fontSizeSmall
            color: root.wakeResult ? Theme.surfaceText : Theme.error
        }
        StyledText {
            width: parent.width
            visible: root.traceResult !== ""
            text: root.traceResult
            font.pixelSize: Theme.fontSizeSmall
            font.family: "monospace"
            color: Theme.surfaceText
        }
    }
}
