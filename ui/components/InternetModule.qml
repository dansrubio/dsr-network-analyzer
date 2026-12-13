/*
 * File: InternetModule.qml
 *
 * Description:
 * Shows where the connection fails.
 *
 * Dependencies:
 * - ModuleCard.qml
 * - InternetStatusService.qml
 */

import QtQuick
import qs.Common
import qs.Widgets
import qs.DCommon.Widgets

ModuleCard {
    id: root

    property var internet: null
    readonly property string state: internet ? internet.state : ""

    iconName: state === "" || state === "ok" ? "public" : "public_off"
    accentColor: state === "" || state === "ok" ? Theme.primary : Theme.error
    title: I18n.trFor("dsrnetworkAnalyzer", "Internet status")

    StyledText {
        width: parent.width
        text: {
            const texts = {
                ok: I18n.trFor("dsrnetworkAnalyzer", "Connected"),
                dns: I18n.trFor("dsrnetworkAnalyzer", "DNS is failing: names do not resolve"),
                router: I18n.trFor("dsrnetworkAnalyzer", "The router does not answer"),
                internet: I18n.trFor("dsrnetworkAnalyzer", "The router answers, but there is no Internet")
            };
            return texts[root.state] || I18n.trFor("dsrnetworkAnalyzer", "Checking…");
        }
        color: root.state === "" || root.state === "ok" ? Theme.surfaceText : Theme.error
        font.pixelSize: Theme.fontSizeMedium
    }
}
