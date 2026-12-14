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
import "../../utils"

ModuleCard {
    id: root

    property var internet: null
    readonly property string state: internet ? internet.state : ""

    iconName: state === "" || state === "ok" ? "public" : "public_off"
    accentColor: state === "" || state === "ok" ? Theme.primary : Theme.error
    title: Tr.tr("Internet status")

    StyledText {
        width: parent.width
        text: {
            const texts = {
                ok: Tr.tr("Connected"),
                dns: Tr.tr("DNS is failing: names do not resolve"),
                router: Tr.tr("The router does not answer"),
                internet: Tr.tr("The router answers, but there is no Internet")
            };
            return texts[root.state] || Tr.tr("Checking…");
        }
        color: root.state === "" || root.state === "ok" ? Theme.surfaceText : Theme.error
        font.pixelSize: Theme.fontSizeMedium
    }
}
