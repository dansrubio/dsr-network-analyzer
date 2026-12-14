/*
 * File: ProcessesModule.qml
 *
 * Description:
 * Programs using the most bandwidth right now.
 *
 * Dependencies:
 * - ModuleCard.qml
 * - ProcessService.qml
 * - utils/Helpers.js, utils/Tr.qml
 */

import QtQuick
import qs.Common
import qs.Widgets

import "../../utils"
import "../../utils/Helpers.js" as Helpers

ModuleCard {
    id: root

    property var service: null

    iconName: "apps"
    title: Tr.tr("Top processes")

    Component.onCompleted: if (service) service.watchers++
    Component.onDestruction: if (service) service.watchers--

    StyledText {
        width: parent.width
        visible: !root.service || root.service.processes.length === 0
        text: root.service && root.service.failed ? Tr.tr("Could not run ss")
            : root.service && root.service.ready ? Tr.tr("No program is using the network") : Tr.tr("Measuring…")
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.surfaceVariantText
    }

    Repeater {
        model: root.service ? root.service.processes : []

        Item {
            required property var modelData

            width: parent.width
            height: name.implicitHeight

            StyledText {
                id: name
                width: parent.width - 170
                maximumLineCount: 1
                text: parent.modelData.name
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.surfaceText
            }
            StyledText {
                anchors.right: parent.right
                text: "↓ " + Helpers.formatSpeed(parent.modelData.down) + "  ↑ " + Helpers.formatSpeed(parent.modelData.up)
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.surfaceVariantText
            }
        }
    }

    StyledText {
        width: parent.width
        text: Tr.tr("Your own programs, TCP only (QUIC and UDP are not counted).")
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.surfaceVariantText
    }
}
