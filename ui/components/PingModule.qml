/*
 * File: PingModule.qml
 *
 * Description:
 * Popout module with the latency to each configured server.
 *
 * Responsibilities:
 * - Show last latency, packet loss and a small history per server.
 *
 * Dependencies:
 * - ui/components/ModuleCard.qml
 * - DSparkline (shell widget library)
 * - utils/Helpers.js
 */

import QtQuick
import qs.Common
import qs.Widgets
import qs.DCommon.Widgets

import "../../utils/Helpers.js" as Helpers

ModuleCard {
    id: root

    property var ping: null

    iconName: "network_ping"
    title: "Ping"

    Repeater {
        model: root.ping ? root.ping.servers : []

        Rectangle {
            id: row

            required property var modelData

            readonly property string host: (modelData.host || "").trim()
            readonly property var result: root.ping.results[host]
            readonly property var stats: result ? Helpers.pingStats(result.history) : null
            readonly property int lost: result ? result.history.filter(v => v === null).length : 0

            width: parent.width
            height: content.implicitHeight + Theme.spacingS * 2
            radius: Theme.cornerRadius
            color: Theme.surfaceContainerHighest

            Column {
                id: content
                x: Theme.spacingS
                y: Theme.spacingS
                width: parent.width - Theme.spacingS * 2
                spacing: Theme.spacingXS

                Item {
                    width: parent.width
                    height: names.implicitHeight

                    Column {
                        id: names
                        width: parent.width - 100

                        StyledText {
                            width: parent.width
                            maximumLineCount: 1
                            text: row.modelData.name || row.host
                            font.pixelSize: Theme.fontSizeMedium
                            font.weight: Font.Medium
                            color: Theme.surfaceText
                        }
                        StyledText {
                            width: parent.width
                            maximumLineCount: 1
                            text: row.host
                            font.pixelSize: Theme.fontSizeSmall
                            color: Theme.surfaceVariantText
                        }
                    }
                    StyledText {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        text: !Helpers.isValidHost(row.host) ? I18n.trFor("dsrnetworkAnalyzer", "Invalid")
                            : !row.result ? "…"
                            : row.result.last < 0 ? I18n.trFor("dsrnetworkAnalyzer", "Timeout")
                            : Math.round(row.result.last) + " ms"
                        font.pixelSize: Theme.fontSizeXLarge
                        font.weight: Font.DemiBold
                        color: !row.result ? Theme.surfaceVariantText
                            : row.result.last < 0 || row.result.last >= 150 ? Theme.error
                            : row.result.last >= 60 ? Theme.tertiary : Theme.primary
                    }
                }

                DSparkline {
                    // Con una sola muestra no hay línea que dibujar
                    visible: row.result !== undefined && row.result.history.length > 1
                    width: parent.width
                    height: 64
                    values: row.result ? row.result.history : []
                    historyLength: root.ping.historySize
                    lineColor: Theme.primary
                }

                StyledText {
                    width: parent.width
                    visible: row.result !== undefined
                    text: (row.stats ? "Min " + Math.round(row.stats.min) + " · " + I18n.trFor("dsrnetworkAnalyzer", "Avg") + " " + Math.round(row.stats.avg) + " · Max " + Math.round(row.stats.max) + " ms   " : "")
                        + (row.lost ? Math.round(100 * row.lost / row.result.history.length) + "% " + I18n.trFor("dsrnetworkAnalyzer", "lost") : "")
                    font.pixelSize: Theme.fontSizeSmall
                    color: Theme.surfaceVariantText
                }
            }
        }
    }

    StyledText {
        width: parent.width
        visible: !root.ping || root.ping.servers.length === 0
        text: I18n.trFor("dsrnetworkAnalyzer", "Add servers in the plugin settings")
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.surfaceVariantText
    }
}
