/*
 * File: NetworkWidget.qml
 *
 * Description:
 * Compact bar pill. Styles: "stacked" (two small lines), "line" (one line)
 * and "icon" (icon only). Optionally shows the ping.
 *
 * Responsibilities:
 * - Render the plugin SVG icon, speeds and ping.
 * - Support horizontal and vertical bar orientations.
 *
 * Dependencies:
 * - utils/Helpers.js
 * - assets/icons/network.svg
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
    property string barStyle: "stacked"
    property bool showIcon: true
    property string pingText: ""       // vacío = no mostrar
    property real thickness: 30
    property int iconSize: 14

    readonly property bool _values: barStyle !== "icon"
    readonly property bool _stacked: barStyle === "stacked" || vertical
    // Dos líneas deben caber en el grosor de la barra
    readonly property int textSize: _stacked
        ? Math.max(8, Math.min(10, Math.floor(thickness / 2.8)))
        : Theme.fontSizeSmall - 1

    implicitWidth: layout.implicitWidth
    implicitHeight: layout.implicitHeight

    // Ancho reservado para que la barra no "salte" al cambiar las cifras
    TextMetrics {
        id: widest
        font.pixelSize: root.textSize
        text: "↓999K"
    }

    component Value: StyledText {
        width: root.vertical ? implicitWidth : Math.ceil(widest.advanceWidth) + 2
        font.pixelSize: root.textSize
        color: Theme.widgetTextColor
    }

    Grid {
        id: layout
        columns: root.vertical ? 1 : 3
        spacing: Theme.spacingXS
        horizontalItemAlignment: Grid.AlignHCenter
        verticalItemAlignment: Grid.AlignVCenter

        DSVGIcon {
            visible: root.showIcon || !root._values
            source: Qt.resolvedUrl("../../assets/icons/network.svg")
            size: root.iconSize
            colorOverride: Theme.widgetIconColor
        }
        Grid {
            visible: root._values
            columns: root._stacked ? 1 : 2
            columnSpacing: Theme.spacingXS
            rowSpacing: -2

            Value {
                text: "↓" + Helpers.formatSpeedShort(root.speed.rx)
            }
            Value {
                text: "↑" + Helpers.formatSpeedShort(root.speed.tx)
            }
        }
        StyledText {
            visible: root.pingText !== ""
            text: root.pingText
            font.pixelSize: root.textSize
            color: Theme.widgetTextColor
        }
    }
}
