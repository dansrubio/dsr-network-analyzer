/*
 * File: NetworkWidget.qml
 *
 * Description:
 * Compact bar pill for network speeds. Icon and values only.
 * The graph lives in the popup.
 *
 * Responsibilities:
 * - Render download/upload speeds with themed icon and text.
 * - Support horizontal and vertical bar orientations.
 *
 * Dependencies:
 * - utils/Helpers.js
 */

import QtQuick
import qs.Common
import qs.Widgets
import qs.DCommon.Widgets

import "../../utils/Helpers.js" as Helpers

Item {
    id: root

    property var speed: ({ rx: 0, tx: 0 })
    property bool vertical: false
    property int iconSize: Theme.iconSize
    property int textSize: Theme.fontSizeSmall

    implicitWidth: vertical ? _v.implicitWidth : _h.implicitWidth
    implicitHeight: vertical ? _v.implicitHeight : _h.implicitHeight

    Row {
        id: _h
        visible: !root.vertical
        spacing: Theme.spacingXS

        DIcon {
            name: "network_check"
            size: root.iconSize
            color: Theme.widgetIconColor
            anchors.verticalCenter: parent.verticalCenter
        }
        StyledText {
            text: `↓${Helpers.formatSpeed(root.speed.rx)}`
            font.pixelSize: root.textSize
            color: Theme.widgetTextColor
            anchors.verticalCenter: parent.verticalCenter
        }
        StyledText {
            text: `↑${Helpers.formatSpeed(root.speed.tx)}`
            font.pixelSize: root.textSize
            color: Theme.widgetTextColor
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    Column {
        id: _v
        visible: root.vertical
        spacing: Theme.spacingXS

        DIcon {
            name: "network_check"
            size: root.iconSize
            color: Theme.widgetIconColor
            anchors.horizontalCenter: parent.horizontalCenter
        }
        StyledText {
            text: `↓${Helpers.formatSpeed(root.speed.rx)}`
            font.pixelSize: root.textSize
            color: Theme.widgetTextColor
            anchors.horizontalCenter: parent.horizontalCenter
        }
        StyledText {
            text: `↑${Helpers.formatSpeed(root.speed.tx)}`
            font.pixelSize: root.textSize
            color: Theme.widgetTextColor
            anchors.horizontalCenter: parent.horizontalCenter
        }
    }
}