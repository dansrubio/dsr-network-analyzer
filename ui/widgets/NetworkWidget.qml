/*
 * File: NetworkWidget.qml
 *
 * Description:
 * Reusable bar pill representation for network speeds.
 * Kept separate so the pill can be reused across bars/docks
 * and tested independently from the main plugin component.
 *
 * Responsibilities:
 * - Render download/upload speed with themed icon and text.
 * - Respect DMS widget sizing and theme properties.
 *
 * Dependencies:
 * - utils/Helpers.js
 */

import QtQuick
import qs.Common
import qs.Widgets
import qs.DCommon.Widgets

import "../../utils/Helpers.js" as Helpers

Row {
    id: root

    property var speed: ({ rx: 0, tx: 0 })

    spacing: Theme.spacingS

    DIcon {
        name: "network_check"
        size: Theme.iconSize
        color: Theme.primary
        anchors.verticalCenter: parent.verticalCenter
    }

    StyledText {
        text: `↓ ${Helpers.formatSpeed(speed.rx)}`
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.surfaceText
        anchors.verticalCenter: parent.verticalCenter
    }

    StyledText {
        text: `↑ ${Helpers.formatSpeed(speed.tx)}`
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.tertiary
        anchors.verticalCenter: parent.verticalCenter
    }
}