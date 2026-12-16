/*
 * File: SpeedTestModule.qml
 *
 * Description:
 * Button to run a speed test (stating how much data it uses), the history
 * of tests with its trend, and CSV/JSON export.
 *
 * Dependencies:
 * - ModuleCard.qml
 * - SpeedTestService.qml, PluginHandler.qml
 * - utils/Helpers.js, utils/DataExport.js
 */

import QtQuick
import qs.Common
import qs.Widgets
import qs.DCommon.Widgets

import "../../utils/Helpers.js" as Helpers
import "../../utils/DataExport.js" as DataExport
import "../../utils"

ModuleCard {
    id: root

    property var tester: null
    property var handler: null

    readonly property var history: tester ? tester.history : []
    readonly property var trend: DataExport.trend(history)

    function arrow(percent) {
        return (percent > 0 ? "+" : "") + percent + "%";
    }

    iconName: "rocket_launch"
    title: Tr.tr("Speed test")

    StyledText {
        width: parent.width
        visible: root.tester && root.tester.download >= 0
        text: root.tester ? "↓ " + Helpers.formatSpeed(root.tester.download) + "    ↑ " + (root.tester.upload >= 0 ? Helpers.formatSpeed(root.tester.upload) : "…") : ""
        font.pixelSize: Theme.fontSizeLarge
        color: Theme.surfaceText
    }
    StyledText {
        width: parent.width
        visible: root.tester && root.tester.failed
        text: Tr.tr("The test failed")
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.error
    }
    DButton {
        variant: "tonal"
        iconName: "play_arrow"
        text: root.tester && root.tester.running ? Tr.tr("Testing…")
            : Tr.tr("Start (uses about %1 MB)").arg(root.tester ? root.tester.totalMB : 0)
        enabled: !(root.tester && root.tester.running)
        onClicked: root.tester.start()
    }

    StyledText {
        width: parent.width
        visible: root.trend !== null
        text: root.trend ? Tr.tr("Trend vs last %1 tests").arg(root.trend.samples) + ": ↓ " + root.arrow(root.trend.down)
            + "  ↑ " + root.arrow(root.trend.up) : ""
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.surfaceVariantText
    }

    // Gráfica de bajada y subida, de la prueba más antigua a la más reciente
    Item {
        visible: root.history.length > 1
        width: parent.width
        height: 56

        DSparkline {
            id: chart
            anchors.fill: parent
            values: root.history.slice(0, 30).reverse().map(e => e.down)
            secondaryValues: root.history.slice(0, 30).reverse().map(e => e.up)
            historyLength: Math.min(30, root.history.length)
            maximum: Math.max(1, ...root.history.slice(0, 30).map(e => Math.max(e.down, e.up))) * 1.1
            lineColor: Theme.primary
            secondaryLineColor: Theme.tertiary
        }
        StyledText {
            anchors.top: parent.top
            text: Helpers.formatSpeed(chart.maximum)
            font.pixelSize: Theme.fontSizeSmall - 2
            color: Theme.surfaceVariantText
        }
        StyledText {
            anchors.right: parent.right
            anchors.top: parent.top
            text: "↓ " + Tr.tr("download") + "  ↑ " + Tr.tr("upload")
            font.pixelSize: Theme.fontSizeSmall - 2
            color: Theme.surfaceVariantText
        }
    }

    Flow {
        width: parent.width
        visible: root.history.length > 0
        spacing: Theme.spacingXS

        DButton {
            variant: "tonal"
            iconName: "content_copy"
            text: "CSV"
            onClicked: root.handler.copy(DataExport.speedCsv(root.history), Tr.tr("History copied"))
        }
        DButton {
            variant: "tonal"
            iconName: "content_copy"
            text: "JSON"
            onClicked: root.handler.copy(DataExport.speedJson(root.history), Tr.tr("History copied"))
        }
        DButton {
            variant: "tonal"
            iconName: "delete_sweep"
            text: Tr.tr("Clear history")
            onClicked: root.tester.clearHistory()
        }
    }
}
