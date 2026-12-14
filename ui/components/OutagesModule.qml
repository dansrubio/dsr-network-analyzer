/*
 * File: OutagesModule.qml
 *
 * Description:
 * When the Internet was down and for how long.
 *
 * Dependencies:
 * - ModuleCard.qml
 * - OutageLogService.qml, PluginHandler.qml
 * - utils/Helpers.js, utils/Tr.qml
 */

import QtQuick
import qs.Common
import qs.Widgets
import qs.DCommon.Widgets

import "../../utils"
import "../../utils/Helpers.js" as Helpers

ModuleCard {
    id: root

    property var log: null
    property var handler: null

    readonly property var outages: log ? log.outages : []
    readonly property real monthDown: {
        const now = new Date();
        return Helpers.downtime(outages, new Date(now.getFullYear(), now.getMonth(), 1).getTime(), now.getTime());
    }

    function causeText(cause) {
        return cause === "dns" ? Tr.tr("DNS failure")
            : cause === "router" ? Tr.tr("Router unreachable")
            : Tr.tr("Provider");
    }

    iconName: "history"
    title: Tr.tr("Outage log")
    trailingText: monthDown > 0 ? Tr.tr("This month") + ": " + Helpers.formatDuration(monthDown) : ""

    StyledText {
        width: parent.width
        visible: root.outages.length === 0
        text: Tr.tr("No outages recorded")
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.surfaceVariantText
    }

    Repeater {
        model: root.outages.slice(0, 8)

        Item {
            required property var modelData

            width: parent.width
            height: when.implicitHeight

            StyledText {
                id: when
                text: Qt.formatDateTime(new Date(parent.modelData.start), "dd/MM hh:mm") + " · " + root.causeText(parent.modelData.cause)
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.surfaceText
            }
            StyledText {
                anchors.right: parent.right
                text: parent.modelData.end ? Helpers.formatDuration(parent.modelData.end - parent.modelData.start) : Tr.tr("ongoing")
                font.pixelSize: Theme.fontSizeSmall
                color: parent.modelData.end ? Theme.surfaceVariantText : Theme.error
            }
        }
    }

    Flow {
        width: parent.width
        spacing: Theme.spacingXS
        visible: root.outages.length > 0

        DButton {
            variant: "tonal"
            iconName: "content_copy"
            text: Tr.tr("Copy log (CSV)")
            onClicked: root.handler.copy(Helpers.outagesCsv(root.outages), Tr.tr("Outage log copied"))
        }
        DButton {
            variant: "tonal"
            iconName: "delete"
            text: Tr.tr("Clear")
            onClicked: root.log.clear()
        }
    }
}
