/*
 * File: NetworkPopup.qml
 *
 * Description:
 * Detailed popout view organized in two visual blocks:
 * one for speed and IP, one for the connected devices list.
 *
 * Responsibilities:
 * - Display upload/download speeds with a graph.
 * - Show the local machine IP address.
 * - List devices with IP and MAC address.
 *
 * Dependencies:
 * - utils/Helpers.js
 * - ui/components/SpeedGraph.qml
 */

import QtQuick
import qs.Common
import qs.Widgets
import qs.DCommon.Widgets
import qs.Modules.Plugins

import "../../utils/Helpers.js" as Helpers
import "../components"

Item {
    id: root

    property var speed: ({ rx: 0, tx: 0 })
    property var devices: []
    property string localIP: ""

    implicitWidth: 360
    implicitHeight: 480

    Column {
        anchors.fill: parent
        anchors.margins: Theme.spacingM
        spacing: Theme.spacingM

        // ── BLOQUE 1: Velocidad + IP ───────────────────────────────
        Rectangle {
            id: infoBlock
            width: parent.width
            height: infoContent.implicitHeight + Theme.spacingM * 2
            radius: Theme.cornerRadius
            color: Theme.surfaceContainerHigh

            Column {
                id: infoContent
                anchors.fill: parent
                anchors.margins: Theme.spacingM
                spacing: Theme.spacingS

                StyledText {
                    text: I18n.trFor("networkAnalyzer", "Network Speed")
                    font.pixelSize: Theme.fontSizeMedium
                    font.weight: Font.Medium
                    color: Theme.surfaceText
                }

                Row {
                    spacing: Theme.spacingM

                    SpeedGraph {
                        speed: root.speed
                        barWidth: 10
                        barSpacing: 4
                        implicitHeight: 36
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Column {
                        spacing: 2
                        anchors.verticalCenter: parent.verticalCenter

                        StyledText {
                            text: `↓ ${Helpers.formatSpeed(root.speed.rx)}`
                            color: Theme.primary
                            font.pixelSize: Theme.fontSizeMedium
                        }

                        StyledText {
                            text: `↑ ${Helpers.formatSpeed(root.speed.tx)}`
                            color: Theme.tertiary
                            font.pixelSize: Theme.fontSizeMedium
                        }
                    }
                }

                StyledText {
                    text: I18n.trFor("networkAnalyzer", "Your IP:") + " " + (root.localIP || "—")
                    color: Theme.surfaceVariantText
                    font.pixelSize: Theme.fontSizeSmall
                }
            }
        }

        // ── BLOQUE 2: Dispositivos ─────────────────────────────────
        Rectangle {
            id: devicesBlock
            width: parent.width
            height: devicesContent.implicitHeight + Theme.spacingM * 2
            radius: Theme.cornerRadius
            color: Theme.surfaceContainerHigh

            Column {
                id: devicesContent
                anchors.fill: parent
                anchors.margins: Theme.spacingM
                spacing: Theme.spacingS

                StyledText {
                    text: I18n.trFor("networkAnalyzer", "Connected Devices") + " (" + root.devices.length + ")"
                    font.pixelSize: Theme.fontSizeMedium
                    font.weight: Font.Medium
                    color: Theme.surfaceText
                }

                ListView {
                    width: parent.width
                    height: Math.min(320, contentHeight)
                    clip: true
                    spacing: 4
                    model: root.devices

                    delegate: Item {
                        width: ListView.view.width
                        height: 40

                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 1

                            StyledText {
                                text: modelData.ip
                                color: Theme.surfaceText
                                font.pixelSize: Theme.fontSizeSmall
                            }

                            StyledText {
                                text: Helpers.formatMac(modelData.mac)
                                color: Theme.surfaceVariantText
                                font.pixelSize: Theme.fontSizeExtraSmall
                            }
                        }
                    }
                }
            }
        }
    }
}