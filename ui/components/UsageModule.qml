/*
 * File: UsageModule.qml
 *
 * Description:
 * Data used today and in the billing period.
 *
 * Dependencies:
 * - ModuleCard.qml
 * - utils/Helpers.js
 */

import QtQuick
import qs.Common
import qs.Widgets
import qs.DCommon.Widgets

import "../../utils/Helpers.js" as Helpers

ModuleCard {
    id: root

    property var usage: ({ rx: 0, tx: 0, monthRx: 0, monthTx: 0 })
    property real limitGB: 0

    readonly property real used: (usage.monthRx || 0) + (usage.monthTx || 0)
    readonly property real ratio: limitGB > 0 ? used / (limitGB * 1024 * 1024 * 1024) : 0

    iconName: "data_usage"
    title: I18n.trFor("dsrnetworkAnalyzer", "Data usage")
    trailingText: limitGB > 0 ? Math.round(ratio * 100) + "%" : ""

    StyledText {
        width: parent.width
        text: I18n.trFor("dsrnetworkAnalyzer", "Today") + ":  ↓ " + Helpers.formatBytes(root.usage.rx) + "   ↑ " + Helpers.formatBytes(root.usage.tx)
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.surfaceVariantText
    }
    StyledText {
        width: parent.width
        text: I18n.trFor("dsrnetworkAnalyzer", "This month") + ":  " + Helpers.formatBytes(root.used) + (root.limitGB > 0 ? " / " + root.limitGB + " GB" : "")
        font.pixelSize: Theme.fontSizeMedium
        color: Theme.surfaceText
    }
    Rectangle {
        visible: root.limitGB > 0
        width: parent.width
        height: 8
        radius: 4
        color: Theme.surfaceContainerHighest

        Rectangle {
            width: parent.width * Math.min(1, root.ratio)
            height: parent.height
            radius: parent.radius
            color: root.ratio >= 1 ? Theme.error : root.ratio >= 0.8 ? Theme.tertiary : Theme.primary
        }
    }
    StyledText {
        width: parent.width
        text: I18n.trFor("dsrnetworkAnalyzer", "Only this computer, while the shell runs. Includes local network traffic.")
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.surfaceVariantText
    }
}
