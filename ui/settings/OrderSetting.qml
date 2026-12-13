/*
 * File: OrderSetting.qml
 *
 * Description:
 * Lets the user sort modules with up and down buttons.
 *
 * Dependencies:
 * - utils/Helpers.js
 * - PluginSettings (parent)
 */

import QtQuick
import qs.Common
import qs.Widgets
import qs.DCommon.Widgets

import "../../utils/Helpers.js" as Helpers

Column {
    id: root

    property var page: null          // PluginSettings que guarda el valor
    property string settingKey: ""
    property string label: ""
    property var items: Helpers.DEFAULTS[settingKey] || []

    width: parent.width
    spacing: Theme.spacingXS

    // PluginSettings la llama cuando ya puede leer los ajustes
    function loadValue() {
        if (page && page.pluginService)
            items = Helpers.orderedKeys(page.loadValue(settingKey, Helpers.DEFAULTS[settingKey]), Helpers.DEFAULTS[settingKey]);
    }

    function move(index, step) {
        const next = items.slice();
        const target = index + step;
        if (target < 0 || target >= next.length) return;
        next.splice(target, 0, next.splice(index, 1)[0]);
        items = next;
        page.saveValue(settingKey, next);
    }

    Component.onCompleted: loadValue()

    StyledText {
        text: root.label
        font.pixelSize: Theme.fontSizeMedium
        color: Theme.surfaceText
    }

    Repeater {
        model: root.items

        Item {
            required property string modelData
            required property int index

            width: root.width
            height: 36

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: (index + 1) + ". " + I18n.trFor("dsrnetworkAnalyzer", Helpers.MODULES[modelData].label)
                color: Theme.surfaceText
            }
            Row {
                anchors.right: parent.right
                spacing: Theme.spacingXS

                DButton {
                    variant: "tonal"
                    text: "↑"
                    enabled: index > 0
                    onClicked: root.move(index, -1)
                }
                DButton {
                    variant: "tonal"
                    text: "↓"
                    enabled: index < root.items.length - 1
                    onClicked: root.move(index, 1)
                }
            }
        }
    }
}
