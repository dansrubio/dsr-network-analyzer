/*
 * File: NetworkWidget.qml
 *
 * Description:
 * Compact bar pill for network speeds. Shows icon and download/upload
 * values only. The graph is reserved for the popup.
 *
 * Responsibilities:
 * - Render download/upload speed with themed icon and text.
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

    // ── API pública ─────────────────────────────────────────────────
    property var speed: ({ rx: 0, tx: 0 })
    property bool vertical: false
    property int iconSize: Theme.iconSize
    property int textSize: Theme.fontSizeSmall

    // ── Dimensiones ─────────────────────────────────────────────────
    implicitWidth: vertical ? _verticalLayout.implicitWidth : _horizontalLayout.implicitWidth
    implicitHeight: vertical ? _verticalLayout.implicitHeight : _horizontalLayout.implicitHeight

    // ── Layout horizontal ───────────────────────────────────────────
    Row {
        id: _horizontalLayout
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

    // ── Layout vertical ─────────────────────────────────────────────
    Column {
        id: _verticalLayout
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