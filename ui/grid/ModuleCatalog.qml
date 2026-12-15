/*
 * File: ModuleCatalog.qml
 *
 * Description:
 * Modules that can be added to the current tab, with search.
 * Shown in place of the grid, inside the popout.
 *
 * API:
 * - tabKey, present (ids already in the tab)
 * - picked(id), closed
 *
 * Dependencies:
 * - utils/ModuleRegistry.js, utils/Tr.qml
 */

import QtQuick
import qs.Common
import qs.Widgets
import qs.DCommon.Widgets

import "../../utils"
import "../../utils/ModuleRegistry.js" as Registry

Column {
    id: root

    property string tabKey: "summary"
    property var present: []
    readonly property var results: Registry.catalog(tabKey, present, search.text, term => Tr.tr(term))

    signal picked(string id)
    signal closed

    spacing: Theme.spacingS

    Item {
        width: parent.width
        height: close.height

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            text: Tr.tr("Add module")
            font.pixelSize: Theme.fontSizeLarge
            font.weight: Font.DemiBold
            color: Theme.surfaceText
        }
        DActionButton {
            id: close
            anchors.right: parent.right
            iconName: "close"
            tooltipText: Tr.tr("Close")
            onClicked: root.closed()
        }
    }

    DTextField {
        id: search
        width: parent.width
        placeholderText: Tr.tr("Search modules")
    }

    Repeater {
        model: root.results

        Rectangle {
            required property var modelData

            width: root.width
            height: texts.implicitHeight + Theme.spacingS * 2
            radius: Theme.cornerRadius
            color: Theme.surfaceContainerHighest

            Accessible.role: Accessible.Button
            Accessible.name: Tr.tr(modelData.title)
            Accessible.onPressAction: root.picked(modelData.id)

            DIcon {
                id: icon
                x: Theme.spacingS
                anchors.verticalCenter: parent.verticalCenter
                name: parent.modelData.icon
                size: Theme.iconSizeSmall
                color: Theme.primary
            }
            Column {
                id: texts
                anchors.left: icon.right
                anchors.right: parent.right
                anchors.margins: Theme.spacingS
                anchors.verticalCenter: parent.verticalCenter

                StyledText {
                    width: parent.width
                    text: Tr.tr(modelData.title) + " · " + Tr.tr(Registry.CATEGORIES[modelData.category])
                    font.pixelSize: Theme.fontSizeSmall
                    font.weight: Font.Medium
                    color: Theme.surfaceText
                }
                StyledText {
                    width: parent.width
                    text: Tr.tr(modelData.description)
                    font.pixelSize: Theme.fontSizeSmall
                    color: Theme.surfaceVariantText
                    wrapMode: Text.WordWrap
                }
            }
            StateLayer {
                onClicked: root.picked(parent.modelData.id)
            }
        }
    }

    StyledText {
        width: parent.width
        visible: root.results.length === 0
        text: search.text ? Tr.tr("Nothing matches the search") : Tr.tr("This tab already has all its modules")
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.surfaceVariantText
    }
}
