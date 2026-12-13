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

ModuleCard {
    id: root

    property var history: []
    property int historySize: 60

    iconName: "show_chart"
    title: I18n.trFor("dsrnetworkAnalyzer", "History")
    trailingText: I18n.trFor("dsrnetworkAnalyzer", "Peak") + ": " + Helpers.formatSpeed(graph.peak)

    SpeedGraph {
        id: graph
        width: parent.width
        history: root.history
        historySize: root.historySize
    }
}
