/*
 * File: NetworkPopup.qml
 *
 * Description:
 * Detailed popout view showing network speed, local IP,
 * and a list of connected devices.
 *
 * Responsibilities:
 * - Display current upload/download speeds with a graph.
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

    implicitWidth: 340
    implicitHeight: 460

    Column {
        anchors.fill: parent
        anchors.margins: Theme.spacingM
        spacing: Theme.spacingM

        // ── Cabecera con gráfico ────────────────────────────────────
        StyledText {
            text: I18n.trFor("networkAnalyzer", "Network Speed")
            font.pixelSize: Theme.fontSizeLarge
            color: Theme.surfaceText
        }

        Row {
            spacing: Theme.spacingL

            SpeedGraph {
                speed: root.speed
                barWidth: 8
                barSpacing: 4
                implicitHeight: 32
                anchors.verticalCenter: parent.verticalCenter
            }

            Column {
                spacing: Theme.spacingXS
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

        // ── IP local ────────────────────────────────────────────────
        StyledText {
            text: I18n.trFor("networkAnalyzer", "Your IP:") + " " + (root.localIP || "—")
            color: Theme.surfaceVariantText
            font.pixelSize: Theme.fontSizeSmall
        }

        // ── Lista de dispositivos ───────────────────────────────────
        StyledText {
            text: I18n.trFor("networkAnalyzer", "Connected Devices")
            font.pixelSize: Theme.fontSizeMedium
            color: Theme.surfaceText
        }

        ListView {
            width: parent.width
            height: parent.height - 220
            clip: true
            model: root.devices

            delegate: Item {
                width: parent.width
                height: 48

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2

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