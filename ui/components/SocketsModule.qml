/*
 * File: SocketsModule.qml
 *
 * Description:
 * Connections by protocol (HTTPS, QUIC, DNS…) and the ports your programs
 * are listening on. Ports open to the whole network are highlighted.
 *
 * Dependencies:
 * - ModuleCard.qml
 * - SocketsService.qml
 * - utils/Tr.qml
 */

import QtQuick
import qs.Common
import qs.Widgets

import "../../utils"

ModuleCard {
    id: root

    property var service: null

    iconName: "security"
    title: Tr.tr("Ports and protocols")

    Component.onCompleted: if (service) service.watchers++
    Component.onDestruction: if (service) service.watchers--

    StyledText {
        width: parent.width
        visible: !root.service || !root.service.ready
        text: root.service && root.service.failed ? Tr.tr("Could not run ss") : Tr.tr("Measuring…")
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.surfaceVariantText
    }

    StyledText {
        width: parent.width
        visible: root.service && root.service.summary.length > 0
        text: root.service ? root.service.summary.slice(0, 6).map(s => s.label + " " + s.count).join(" · ") : ""
        wrapMode: Text.WordWrap
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.surfaceText
    }

    Repeater {
        model: root.service ? root.service.listening.slice(0, 12) : []

        Item {
            required property var modelData

            width: parent.width
            height: row.implicitHeight

            StyledText {
                id: row
                width: parent.width - 90
                maximumLineCount: 1
                text: parent.modelData.proto.toUpperCase() + " " + parent.modelData.port + (parent.modelData.name ? "  " + parent.modelData.name : "")
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.surfaceText
            }
            StyledText {
                anchors.right: parent.right
                text: parent.modelData.local ? Tr.tr("This computer only") : Tr.tr("Whole network")
                font.pixelSize: Theme.fontSizeSmall
                color: parent.modelData.local ? Theme.surfaceVariantText : Theme.warning
            }
        }
    }

    StyledText {
        width: parent.width
        text: Tr.tr("Your own programs. Counts sockets, not bytes: UDP and QUIC traffic cannot be measured without root.")
        wrapMode: Text.WordWrap
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.surfaceVariantText
    }
}
