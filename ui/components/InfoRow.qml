/*
 * File: InfoRow.qml
 *
 * Description:
 * Label and value pair. If copyable, tapping it asks to copy the value.
 *
 * Responsibilities:
 * - Render one piece of connection or location information.
 *
 * Dependencies:
 * - None (only shell theme and widgets).
 */

import QtQuick
import qs.Common
import qs.Widgets
import qs.DCommon.Widgets

Rectangle {
    id: root

    property string label: ""
    property string value: ""
    property bool copyable: false
    signal copyRequested(string text)

    height: texts.implicitHeight + Theme.spacingS * 2
    radius: Theme.cornerRadius
    color: Theme.surfaceContainerHighest

    Column {
        id: texts
        x: Theme.spacingS
        y: Theme.spacingS
        width: root.width - Theme.spacingS * 3 - Theme.iconSizeSmall

        StyledText {
            width: parent.width
            text: root.label
            font.pixelSize: Theme.fontSizeSmall
            color: Theme.surfaceVariantText
        }
        StyledText {
            width: parent.width
            text: root.value || "—"
            font.pixelSize: Theme.fontSizeMedium
            color: Theme.surfaceText
        }
    }

    DIcon {
        visible: root.copyable && root.value !== ""
        name: "content_copy"
        size: Theme.iconSizeSmall
        color: Theme.surfaceVariantText
        anchors.right: parent.right
        anchors.rightMargin: Theme.spacingS
        anchors.verticalCenter: parent.verticalCenter
    }

    StateLayer {
        disabled: !root.copyable || root.value === ""
        onClicked: root.copyRequested(root.value)
    }
}
