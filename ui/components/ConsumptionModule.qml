/*
 * File: ConsumptionModule.qml
 *
 * Description:
 * Data used on each day of this month, or in each of the last months.
 *
 * Dependencies:
 * - ModuleCard.qml, BarChart.qml
 * - utils/Helpers.js, utils/Tr.qml
 */

import QtQuick
import qs.Common
import qs.Widgets
import qs.DCommon.Widgets

import "../../utils"
import "../../utils/Helpers.js" as Helpers
import "../../utils/DataExport.js" as DataExport

ModuleCard {
    id: root

    property var usage: ({})
    property var handler: null
    property bool byMonth: false

    readonly property var values: byMonth
        ? (usage.months || []).map(m => ({ label: m.key.substring(5) + "/" + m.key.substring(2, 4), rx: m.rx, tx: m.tx }))
        : Helpers.monthDays(usage.days, new Date())
    readonly property real total: values.reduce((sum, v) => sum + v.rx + v.tx, 0)

    iconName: "bar_chart"
    title: Tr.tr("Consumption history")
    trailingText: Helpers.formatBytes(total)

    Row {
        spacing: Theme.spacingXS

        DButton {
            variant: root.byMonth ? "tonal" : "filled"
            text: Tr.tr("Days")
            onClicked: { root.byMonth = false; chart.selected = -1; }
        }
        DButton {
            variant: root.byMonth ? "filled" : "tonal"
            text: Tr.tr("Months")
            onClicked: { root.byMonth = true; chart.selected = -1; }
        }
    }

    DButton {
        variant: "tonal"
        iconName: "content_copy"
        text: Tr.tr("Copy CSV")
        onClicked: root.handler.copy(DataExport.usageCsv(root.usage), Tr.tr("Consumption copied"))
    }

    BarChart {
        id: chart
        width: parent.width
        values: root.values
    }
}
