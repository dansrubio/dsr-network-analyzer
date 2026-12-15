/*
 * File: PingTargetRow.qml
 *
 * Description:
 * One ping target: state, current latency, statistics and history chart.
 *
 * API:
 * - target, result, historySize (from PingService)
 * - editRequested, removeRequested
 *
 * Dependencies:
 * - utils/Helpers.js, utils/Tr.qml
 */

import QtQuick
import qs.Common
import qs.Widgets
import qs.DCommon.Widgets

import "../../utils"
import "../../utils/Helpers.js" as Helpers

Rectangle {
    id: root

    property var target: null
    property var result: null
    property int historySize: 60
    signal editRequested
    signal removeRequested

    readonly property string status: !target.valid ? "invalid" : result ? result.status : "pending"
    readonly property var stats: result ? Helpers.pingStats(result.history) : null
    readonly property color statusColor: status === "online" ? Theme.primary
        : status === "pending" ? Theme.outline : Theme.error
    readonly property string valueText: {
        if (status === "invalid") return Tr.tr("Invalid address");
        if (status === "pending") return "…";
        if (status === "online") return Math.round(result.last) + " ms";
        const errors = {
            dns: Tr.tr("Name not found"),
            unreachable: Tr.tr("Unreachable"),
            tool: Tr.tr("ping failed"),
            timeout: Tr.tr("Timeout")
        };
        return errors[result.error] || Tr.tr("Timeout");
    }

    function ms(value) {
        return value === null ? "—" : Math.round(value);
    }

    height: content.implicitHeight + Theme.spacingS * 2
    radius: Theme.cornerRadius
    color: Theme.surfaceContainerHighest

    Accessible.role: Accessible.ListItem
    Accessible.name: target.name + ": " + (status === "online" ? "online, " : status === "pending" ? "" : "offline, ") + valueText

    Column {
        id: content
        x: Theme.spacingS
        y: Theme.spacingS
        width: parent.width - Theme.spacingS * 2
        spacing: Theme.spacingXS

        Item {
            width: parent.width
            height: Math.max(names.implicitHeight, buttons.height)

            Rectangle {
                id: dot
                width: 8
                height: 8
                radius: 4
                color: root.statusColor
                anchors.verticalCenter: parent.verticalCenter
            }
            Column {
                id: names
                anchors.left: dot.right
                anchors.right: value.left
                anchors.margins: Theme.spacingS
                anchors.verticalCenter: parent.verticalCenter

                StyledText {
                    width: parent.width
                    maximumLineCount: 1
                    elide: Text.ElideRight
                    text: root.target.name
                    font.pixelSize: Theme.fontSizeMedium
                    font.weight: Font.Medium
                    color: Theme.surfaceText
                }
                StyledText {
                    width: parent.width
                    maximumLineCount: 1
                    elide: Text.ElideRight
                    text: root.target.host + " · " + root.target.interval + " s"
                    font.pixelSize: Theme.fontSizeSmall
                    color: Theme.surfaceVariantText
                }
            }
            StyledText {
                id: value
                anchors.right: buttons.left
                anchors.rightMargin: Theme.spacingXS
                anchors.verticalCenter: parent.verticalCenter
                text: root.valueText
                font.pixelSize: root.status === "online" ? Theme.fontSizeXLarge : Theme.fontSizeSmall
                font.weight: Font.DemiBold
                color: root.status === "online" && root.result.last >= 150 ? Theme.error
                    : root.status === "online" && root.result.last >= 60 ? Theme.tertiary : root.statusColor
            }
            Row {
                id: buttons
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter

                DActionButton {
                    iconName: "edit"
                    tooltipText: Tr.tr("Edit %1").arg(root.target.name)
                    onClicked: root.editRequested()
                }
                DActionButton {
                    iconName: "delete"
                    tooltipText: Tr.tr("Delete %1").arg(root.target.name)
                    onClicked: root.removeRequested()
                }
            }
        }

        Item {
            // Con una sola muestra no hay línea que dibujar
            visible: root.result !== null && root.result.history.length > 1
            width: parent.width
            height: 48

            DSparkline {
                id: chart
                anchors.fill: parent
                values: root.result ? root.result.history : []
                historyLength: root.historySize
                maximum: root.stats && root.stats.max !== null ? Math.max(1, root.stats.max * 1.15) : 1
                lineColor: Theme.primary
            }
            // Escala del eje vertical: arriba el máximo, abajo cero
            StyledText {
                anchors.top: parent.top
                text: Math.round(chart.maximum) + " ms"
                font.pixelSize: Theme.fontSizeSmall - 2
                color: Theme.surfaceVariantText
            }
            StyledText {
                anchors.bottom: parent.bottom
                text: "0"
                font.pixelSize: Theme.fontSizeSmall - 2
                color: Theme.surfaceVariantText
            }
        }

        StyledText {
            width: parent.width
            visible: root.stats !== null
            wrapMode: Text.WordWrap
            text: root.stats ? "Min " + root.ms(root.stats.min) + " · " + Tr.tr("Avg") + " " + root.ms(root.stats.avg)
                + " · Max " + root.ms(root.stats.max) + " · Jitter " + root.ms(root.stats.jitter) + " ms · "
                + Math.round(root.stats.loss) + "% " + Tr.tr("lost") : ""
            font.pixelSize: Theme.fontSizeSmall
            color: Theme.surfaceVariantText
        }
    }
}
