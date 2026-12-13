/*
 * File: NetworkWidget.qml
 *
 * Description:
 * Reusable bar pill representation for network speeds with a
 * two-block graph. Adapts to horizontal and vertical bars.
 *
 * Responsibilities:
 * - Render download/upload speed with themed icon, text, and graph.
 * - Respect DMS widget sizing and theme properties.
 *
 * Dependencies:
 * - utils/Helpers.js
 * - ui/components/SpeedGraph.qml
 */

import QtQuick
import qs.Common
import qs.Widgets
import qs.DCommon.Widgets

import "../../utils/Helpers.js" as Helpers
import "../components"

Item {
    id: root

    // ── API pública ─────────────────────────────────────────────────
    property var speed: ({ rx: 0, tx: 0 })
    property bool vertical: false

    // ── Dimensiones ─────────────────────────────────────────────────
    implicitWidth: vertical ? _verticalContent.implicitWidth : _horizontalContent.implicitWidth
    implicitHeight: vertical ? _verticalContent.implicitHeight : _horizontalContent.implicitHeight

    // ── Layout horizontal ───────────────────────────────────────────
    Row {
        id: _horizontalContent
        visible: !root.vertical
        spacing: Theme.spacingS

        DIcon {
            name: "network_check"
            size: Theme.iconSize
            color: Theme.widgetIconColor
            anchors.verticalCenter: parent.verticalCenter
        }

        SpeedGraph {
            speed: root.speed
            barWidth: 3
            barSpacing: 1
            implicitHeight: Theme.fontSizeSmall
            anchors.verticalCenter: parent.verticalCenter
        }

        StyledText {
            text: `↓ ${Helpers.formatSpeed(root.speed.rx)}`
            font.pixelSize: Theme.fontSizeSmall
            color: Theme.widgetTextColor
            anchors.verticalCenter: parent.verticalCenter
        }

        StyledText {
            text: `↑ ${Helpers.formatSpeed(root.speed.tx)}`
            font.pixelSize: Theme.fontSizeSmall
            color: Theme.widgetTextColor
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    // ── Layout vertical ─────────────────────────────────────────────
    Column {
        id: _verticalContent
        visible: root.vertical
        spacing: Theme.spacingXS

        DIcon {
            name: "network_check"
            size: Theme.iconSize
            color: Theme.widgetIconColor
            anchors.horizontalCenter: parent.horizontalCenter
        }

        SpeedGraph {
            speed: root.speed
            barWidth: 3
            barSpacing: 1
            implicitHeight: Theme.fontSizeSmall
            anchors.horizontalCenter: parent.horizontalCenter
        }

        StyledText {
            text: `↓ ${Helpers.formatSpeed(root.speed.rx)}`
            font.pixelSize: Theme.fontSizeSmall
            color: Theme.widgetTextColor
            anchors.horizontalCenter: parent.horizontalCenter
        }

        StyledText {
            text: `↑ ${Helpers.formatSpeed(root.speed.tx)}`
            font.pixelSize: Theme.fontSizeSmall
            color: Theme.widgetTextColor
            anchors.horizontalCenter: parent.horizontalCenter
        }
    }
}