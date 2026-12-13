/*
 * File: SpeedModule.qml
 *
 * Description:
 * Current download and upload speed.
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

    property var speed: ({ rx: 0, tx: 0 })

    iconName: "speed"
    title: I18n.trFor("dsrnetworkAnalyzer", "Network Speed")

    Row {
        id: tiles
        width: parent.width
        spacing: Theme.spacingS

        Repeater {
            model: [
                { label: I18n.trFor("dsrnetworkAnalyzer", "Download"), icon: "arrow_downward", value: root.speed.rx, color: Theme.primary },
                { label: I18n.trFor("dsrnetworkAnalyzer", "Upload"), icon: "arrow_upward", value: root.speed.tx, color: Theme.tertiary }
            ]

            Rectangle {
                required property var modelData

                width: (tiles.width - tiles.spacing) / 2
                height: content.implicitHeight + Theme.spacingS * 2
                radius: Theme.cornerRadius
                color: Theme.surfaceContainerHighest

                Column {
                    id: content
                    anchors.centerIn: parent

                    Row {
                        spacing: Theme.spacingXS
                        anchors.horizontalCenter: parent.horizontalCenter

                        DIcon {
                            name: modelData.icon
                            size: Theme.iconSizeSmall
                            color: modelData.color
                        }
                        StyledText {
                            text: modelData.label
                            font.pixelSize: Theme.fontSizeSmall
                            color: Theme.surfaceVariantText
                        }
                    }
                    StyledText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Helpers.formatSpeed(modelData.value)
                        font.pixelSize: Theme.fontSizeXLarge
                        font.weight: Font.DemiBold
                        color: modelData.color
                    }
                }
            }
        }
    }
}
