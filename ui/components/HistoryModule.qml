/*
 * File: HistoryModule.qml
 *
 * Description:
 * Speed history chart.
 *
 * Dependencies:
 * - ModuleCard.qml
 * - SpeedGraph.qml
 * - utils/Helpers.js
 */

import QtQuick
import qs.Common
import qs.Widgets
import qs.DCommon.Widgets

import "../../utils/Helpers.js" as Helpers
import "../../utils"

ModuleCard {
    id: root

    property var history: []
    property int historySize: 60

    iconName: "show_chart"
    title: Tr.tr("History")
    trailingText: Tr.tr("Peak") + ": " + Helpers.formatSpeed(graph.peak)

    SpeedGraph {
        id: graph
        width: parent.width
        history: root.history
        historySize: root.historySize
    }
}
