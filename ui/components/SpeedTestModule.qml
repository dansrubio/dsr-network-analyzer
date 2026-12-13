/*
 * File: SpeedTestModule.qml
 *
 * Description:
 * Button to run a speed test, stating how much data it uses.
 *
 * Dependencies:
 * - ModuleCard.qml
 * - SpeedTestService.qml
 * - utils/Helpers.js
 */

import QtQuick
import qs.Common
import qs.Widgets
import qs.DCommon.Widgets

import "../../utils/Helpers.js" as Helpers

ModuleCard {
    id: root

    property var tester: null

    iconName: "rocket_launch"
    title: I18n.trFor("dsrnetworkAnalyzer", "Speed test")

    StyledText {
        width: parent.width
        visible: root.tester && root.tester.download >= 0
        text: root.tester ? "↓ " + Helpers.formatSpeed(root.tester.download) + "    ↑ " + (root.tester.upload >= 0 ? Helpers.formatSpeed(root.tester.upload) : "…") : ""
        font.pixelSize: Theme.fontSizeLarge
        color: Theme.surfaceText
    }
    StyledText {
        width: parent.width
        visible: root.tester && root.tester.failed
        text: I18n.trFor("dsrnetworkAnalyzer", "The test failed")
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.error
    }
    DButton {
        variant: "tonal"
        iconName: "play_arrow"
        text: root.tester && root.tester.running ? I18n.trFor("dsrnetworkAnalyzer", "Testing…")
            : I18n.trFor("dsrnetworkAnalyzer", "Start (uses about %1 MB)").arg(root.tester ? root.tester.totalMB : 0)
        onClicked: root.tester.start()
    }
}
