/*
 * File: NetworkPopup.qml
 *
 * Description:
 * Popout view with two clearly separated blocks. Each block has a
 * colored accent bar on the left and a thin outline to guarantee
 * visual separation across themes.
 *
 * Responsibilities:
 * - Show speed with graph and IP.
 * - List connected devices.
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
    implicitHeight: 520

    Column {
        anchors.fill: parent
        anchors.margins: Theme.spacingM
        spacing: Theme.spacingM

        // ═══════════════════════════════════════════════════════════
        // BLOQUE 1: Velocidad + IP
        // ═══════════════════════════════════════════════════════════
        Rectangle {
            id: speedBlock
            width: parent.width
            height: speedContent.implicitHeight + Theme.spacingL * 2
            radius: Theme.cornerRadius
            color: Theme.surfaceContainerHigh
            border.width: 1
            border.color: Theme.outline

            // Barra de acento izquierda
            Rectangle {
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: 4
                color: Theme.primary
                radius: parent.radius
            }

            Column {
                id: speedContent
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.leftMargin: Theme.spacingL + 8
                anchors.rightMargin: Theme.spacingL
                anchors.topMargin: Theme.spacingL
                spacing: Theme.spacingM

                StyledText {
                    text: I18n.trFor("networkAnalyzer", "Network Speed")
                    font.pixelSize: Theme.fontSizeMedium
                    font.weight: Font.DemiBold
                    color: Theme.surfaceText
                }

                Row {
                    spacing: Theme.spacingL

                    SpeedGraph {
                        speed: root.speed
                        barWidth: 14
                        barSpacing: 6
                        implicitHeight: 56
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Column {
                        spacing: Theme.spacingS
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

                StyledText {
                    text: I18n.trFor("networkAnalyzer", "Your IP:") + "  " + (root.localIP || "—")
                    color: Theme.surfaceVariantText
                    font.pixelSize: Theme.fontSizeSmall
                }
            }
        }

        // ═══════════════════════════════════════════════════════════
        // BLOQUE 2: Dispositivos
        // ═══════════════════════════════════════════════════════════
        Rectangle {
            id: devicesBlock
            width: parent.width
            height: devicesContent.implicitHeight + Theme.spacingL * 2
            radius: Theme.cornerRadius
            color: Theme.surfaceContainerHigh
            border.width: 1
            border.color: Theme.outline

            // Barra de acento izquierda
            Rectangle {
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: 4
                color: Theme.tertiary
                radius: parent.radius
            }

            Column {
                id: devicesContent
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.leftMargin: Theme.spacingL + 8
                anchors.rightMargin: Theme.spacingL
                anchors.topMargin: Theme.spacingL
                spacing: Theme.spacingS

                Row {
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

                Rectangle {
                    width: parent.width
                    height: 1
                    color: Theme.outline
                    opacity: 0.6
                }

                ListView {
                    id: devicesList
                    width: parent.width
                    height: Math.max(44, Math.min(280, root.devices.length * 44))
                    clip: true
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
                    }
                }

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