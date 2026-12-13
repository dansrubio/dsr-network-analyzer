/*
 * File: NetworkPopup.qml
 *
 * Description:
 * Detailed popout view organized in two clearly separated blocks:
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
            implicitHeight: infoContent.implicitHeight + Theme.spacingL * 2
            radius: Theme.cornerRadius
            color: Theme.surfaceContainerHighest
            border.width: 1
            border.color: Theme.outlineStrong

            Column {
                id: infoContent
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: Theme.spacingL
                spacing: Theme.spacingM

                // Título del bloque
                StyledText {
                    text: I18n.trFor("networkAnalyzer", "Network Speed")
                    font.pixelSize: Theme.fontSizeMedium
                    font.weight: Font.DemiBold
                    color: Theme.surfaceText
                }

                // Separador
                Rectangle {
                    width: parent.width
                    height: 1
                    color: Theme.outlineStrong
                }

                // Gráfico + valores
                Row {
                    spacing: Theme.spacingL

                    SpeedGraph {
                        speed: root.speed
                        barWidth: 12
                        barSpacing: 4
                        implicitHeight: 44
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Column {
                        spacing: Theme.spacingXS
                        anchors.verticalCenter: parent.verticalCenter

                        StyledText {
                            text: `↓  ${Helpers.formatSpeed(root.speed.rx)}`
                            color: Theme.primary
                            font.pixelSize: Theme.fontSizeLarge
                            font.weight: Font.Medium
                        }

                        StyledText {
                            text: `↑  ${Helpers.formatSpeed(root.speed.tx)}`
                            color: Theme.tertiary
                            font.pixelSize: Theme.fontSizeLarge
                            font.weight: Font.Medium
                        }
                    }
                }

                // Separador
                Rectangle {
                    width: parent.width
                    height: 1
                    color: Theme.outlineStrong
                }

                // IP local
                Row {
                    spacing: Theme.spacingS
                    StyledText {
                        text: I18n.trFor("networkAnalyzer", "Your IP:")
                        color: Theme.surfaceVariantText
                        font.pixelSize: Theme.fontSizeSmall
                    }
                    StyledText {
                        text: root.localIP || "—"
                        color: Theme.surfaceText
                        font.pixelSize: Theme.fontSizeSmall
                        font.weight: Font.Medium
                    }
                }
            }
        }

        // ── BLOQUE 2: Dispositivos ─────────────────────────────────
        Rectangle {
            id: devicesBlock
            width: parent.width
            implicitHeight: devicesContent.implicitHeight + Theme.spacingL * 2
            radius: Theme.cornerRadius
            color: Theme.surfaceContainerHighest
            border.width: 1
            border.color: Theme.outlineStrong

            Column {
                id: devicesContent
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: Theme.spacingL
                spacing: Theme.spacingM

                // Título del bloque con contador
                Row {
                    width: parent.width
                    spacing: Theme.spacingS

                    StyledText {
                        text: I18n.trFor("networkAnalyzer", "Connected Devices")
                        font.pixelSize: Theme.fontSizeMedium
                        font.weight: Font.DemiBold
                        color: Theme.surfaceText
                    }

                    StyledText {
                        text: "(" + root.devices.length + ")"
                        font.pixelSize: Theme.fontSizeSmall
                        color: Theme.surfaceVariantText
                    }
                }

                // Separador
                Rectangle {
                    width: parent.width
                    height: 1
                    color: Theme.outlineStrong
                }

                // Lista con altura determinista
                ListView {
                    id: devicesList
                    width: parent.width
                    height: Math.max(40, Math.min(320, root.devices.length * 44))
                    clip: true
                    spacing: 0
                    model: root.devices

                    delegate: Item {
                        width: devicesList.width
                        height: 44

                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 1

                            StyledText {
                                text: modelData.ip
                                color: Theme.surfaceText
                                font.pixelSize: Theme.fontSizeSmall
                                font.weight: Font.Medium
                            }

                            StyledText {
                                text: Helpers.formatMac(modelData.mac)
                                color: Theme.surfaceVariantText
                                font.pixelSize: Theme.fontSizeExtraSmall
                            }
                        }

                        // Separador entre filas
                        Rectangle {
                            anchors.bottom: parent.bottom
                            width: parent.width
                            height: 1
                            color: Theme.outlineStrong
                            opacity: 0.5
                        }
                    }
                }

                // Estado vacío
                StyledText {
                    visible: root.devices.length === 0
                    text: I18n.trFor("networkAnalyzer", "No devices detected yet")
                    color: Theme.surfaceVariantText
                    font.pixelSize: Theme.fontSizeSmall
                }
            }
        }
    }
}