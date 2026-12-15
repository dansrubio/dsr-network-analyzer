/*
 * File: AlertHistoryModule.qml
 *
 * Description:
 * The alerts sent so far, newest first, with a button to clear them.
 *
 * API:
 * - alerts: AlertService (history, clearHistory)
 *
 * Dependencies:
 * - ui/components/ModuleCard.qml
 * - utils/Tr.qml
 */

import QtQuick
import qs.Common
import qs.Widgets
import qs.DCommon.Widgets

import "../../utils"

ModuleCard {
    id: root

    property var alerts: null
    readonly property var entries: alerts ? alerts.history : []

    iconName: "notifications"
    title: Tr.tr("Alert history")
    trailingText: entries.length > 0 ? String(entries.length) : ""

    StyledText {
        width: parent.width
        visible: root.entries.length === 0
        text: Tr.tr("No alerts yet")
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.surfaceVariantText
    }

    Repeater {
        model: root.entries.slice(0, 20)

        Column {
            required property var modelData

            width: parent.width

            StyledText {
                width: parent.width
                text: modelData.title + (modelData.body ? ": " + modelData.body : "")
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.surfaceText
            }
            StyledText {
                width: parent.width
                text: Qt.formatDateTime(new Date(modelData.time), "dd/MM hh:mm")
                font.pixelSize: Theme.fontSizeSmall - 1
                color: Theme.surfaceVariantText
            }
        }
    }

    DButton {
        visible: root.entries.length > 0
        variant: "tonal"
        iconName: "delete_sweep"
        text: Tr.tr("Clear history")
        onClicked: root.alerts.clearHistory()
    }
}
