/*
 * File: PingTargetForm.qml
 *
 * Description:
 * Form to add or edit a ping target.
 *
 * API:
 * - target: the one being edited, or null for a new one
 * - submit: function(input, name, interval, timeout, alertMs) → "" or error code
 * - closed
 *
 * Dependencies:
 * - utils/Helpers.js, utils/Tr.qml
 */

import QtQuick
import qs.Common
import qs.Widgets
import qs.DCommon.Widgets

import "../../utils"
import "../../utils/Helpers.js" as Helpers
import "../../utils/AlertLog.js" as AlertLog

Column {
    id: root

    property var target: null
    property var submit: null
    property int interval: target ? target.interval : 10
    property int timeout: target ? target.timeout : 2
    property int alertMs: target ? target.alertMs : 0
    property string error: ""
    signal closed

    spacing: Theme.spacingXS

    function errorText(code) {
        const texts = {
            empty: Tr.tr("Write a host or a URL"),
            scheme: Tr.tr("Only http and https URLs"),
            invalid: Tr.tr("That is not a valid host, IP or URL"),
            duplicate: Tr.tr("That host is already in the list"),
            save: Tr.tr("Could not save the settings")
        };
        return texts[code] || "";
    }

    function next(values, current) {
        return values[(values.indexOf(current) + 1) % values.length];
    }

    function accept() {
        error = submit(address.text, label.text, interval, timeout, alertMs);
        if (error === "")
            closed();
    }

    DTextField {
        id: address
        width: parent.width
        placeholderText: Tr.tr("Host, IP or URL (e.g. Google - https://www.google.com)")
        text: root.target ? root.target.host : ""
        onTextChanged: root.error = ""
        onAccepted: root.accept()
        Component.onCompleted: forceActiveFocus()
    }
    DTextField {
        id: label
        width: parent.width
        placeholderText: Tr.tr("Name (optional)")
        text: root.target ? root.target.name : ""
        onAccepted: root.accept()
    }

    StyledText {
        width: parent.width
        visible: root.error !== ""
        text: root.errorText(root.error)
        Accessible.role: Accessible.AlertMessage
        Accessible.name: text
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.error
        wrapMode: Text.WordWrap
    }

    Flow {
        width: parent.width
        spacing: Theme.spacingXS

        DButton {
            variant: "tonal"
            iconName: "timer"
            text: Tr.tr("Every %1 s").arg(root.interval)
            onClicked: root.interval = root.next(Helpers.PING_INTERVALS, root.interval)
        }
        DButton {
            variant: "tonal"
            iconName: "hourglass_empty"
            text: Tr.tr("Timeout %1 s").arg(root.timeout)
            onClicked: root.timeout = root.next(Helpers.PING_TIMEOUTS, root.timeout)
        }
        DButton {
            variant: "tonal"
            iconName: "notifications"
            text: root.alertMs > 0 ? Tr.tr("Alert above %1 ms").arg(root.alertMs) : Tr.tr("Alert: global threshold")
            onClicked: root.alertMs = root.next(AlertLog.LATENCY_LIMITS, root.alertMs)
        }
        DButton {
            variant: "filled"
            iconName: "check"
            text: root.target ? Tr.tr("Save") : Tr.tr("Add")
            onClicked: root.accept()
        }
        DButton {
            variant: "tonal"
            text: Tr.tr("Cancel")
            onClicked: root.closed()
        }
    }
}
