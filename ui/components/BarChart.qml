/*
 * File: BarChart.qml
 *
 * Description:
 * Stacked bars (download + upload). Tapping a bar shows its values.
 *
 * Dependencies:
 * - utils/Helpers.js
 */

import QtQuick
import qs.Common
import qs.Widgets

import "../../utils/Helpers.js" as Helpers

Column {
    id: root

    property var values: []          // [{ label, rx, tx }]
    property int selected: -1
    readonly property real peak: values.reduce((max, v) => Math.max(max, v.rx + v.tx), 1)
    readonly property var current: values[selected] || null

    spacing: Theme.spacingXS

    Row {
        id: bars
        width: parent.width
        height: 90
        spacing: 1

        Repeater {
            model: root.values

            Item {
                required property var modelData
                required property int index

                width: (bars.width - (root.values.length - 1)) / root.values.length
                height: bars.height

                Rectangle {
                    id: down
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: parent.height * parent.modelData.rx / root.peak
                    color: root.selected === parent.index ? Theme.surfaceText : Theme.primary
                }
                Rectangle {
                    anchors.bottom: down.top
                    width: parent.width
                    height: parent.height * parent.modelData.tx / root.peak
                    color: Theme.tertiary
                }
                MouseArea {
                    anchors.fill: parent
                    activeFocusOnTab: true
                    Accessible.role: Accessible.Button
                    Accessible.name: parent.modelData.label + ": ↓ " + Helpers.formatBytes(parent.modelData.rx)
                        + ", ↑ " + Helpers.formatBytes(parent.modelData.tx)
                    Accessible.onPressAction: root.selected = parent.index
                    Keys.onReturnPressed: root.selected = parent.index
                    Keys.onSpacePressed: root.selected = parent.index
                    onClicked: root.selected = parent.index
                }
            }
        }
    }

    Item {
        width: parent.width
        height: first.implicitHeight

        StyledText {
            id: first
            text: root.values.length ? root.values[0].label : ""
            font.pixelSize: Theme.fontSizeSmall
            color: Theme.surfaceVariantText
        }
        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.current ? root.current.label + ":  ↓ " + Helpers.formatBytes(root.current.rx) + "  ↑ " + Helpers.formatBytes(root.current.tx) : ""
            font.pixelSize: Theme.fontSizeSmall
            color: Theme.surfaceText
        }
        StyledText {
            anchors.right: parent.right
            text: root.values.length ? root.values[root.values.length - 1].label : ""
            font.pixelSize: Theme.fontSizeSmall
            color: Theme.surfaceVariantText
        }
    }
}
