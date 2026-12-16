/*
 * File: PingModule.qml
 *
 * Description:
 * Latency to each target, with the editor to add, change and remove them.
 *
 * Responsibilities:
 * - Present PingService results and forward the edits to it.
 *
 * Dependencies:
 * - ui/components/ModuleCard.qml, PingTargetRow.qml, PingTargetForm.qml
 * - utils/DataExport.js, utils/Tr.qml
 */

import QtQuick
import qs.Common
import qs.Widgets
import qs.DCommon.Widgets

import "../../utils"
import "../../utils/DataExport.js" as DataExport

ModuleCard {
    id: root

    property var ping: null
    property var handler: null
    property int editing: -1           // índice en edición; -1 = ninguno
    property bool adding: false

    iconName: "network_ping"
    title: "Ping"
    trailingText: {
        if (!ping) return "";
        const online = ping.targets.filter(t => ping.results[t.host] && ping.results[t.host].status === "online").length;
        return online + "/" + ping.targets.length;
    }

    onConfigureRequested: {
        editing = -1;
        adding = true;
    }

    Repeater {
        model: root.ping ? root.ping.targets : []

        PingTargetRow {
            required property var modelData
            required property int index

            width: parent.width
            target: modelData
            result: root.ping.results[modelData.host] || null
            historySize: root.ping.historySize
            onEditRequested: {
                root.adding = false;
                root.editing = index;
            }
            onRemoveRequested: {
                root.editing = -1;
                root.ping.removeTarget(index);
            }
        }
    }

    StyledText {
        width: parent.width
        visible: root.ping !== null && root.ping.targets.length === 0
        text: Tr.tr("No targets yet")
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.surfaceVariantText
    }

    DButton {
        visible: !root.adding && root.editing < 0
        variant: "tonal"
        iconName: "add"
        text: Tr.tr("Add target")
        onClicked: root.adding = true
    }

    DButton {
        visible: root.ping !== null && root.ping.targets.length > 0 && !root.adding && root.editing < 0
        variant: "tonal"
        iconName: "content_copy"
        text: Tr.tr("Copy CSV")
        onClicked: root.handler.copy(DataExport.latencyCsv(root.ping.targets, root.ping.results), Tr.tr("Latency copied"))
    }

    // El formulario se crea al abrirlo, así cada vez parte de los datos actuales
    Loader {
        width: parent.width
        active: root.adding || root.editing >= 0
        visible: active
        sourceComponent: PingTargetForm {
            target: root.editing >= 0 ? root.ping.targets[root.editing] : null
            submit: (input, name, interval, timeout, alertMs) => root.editing >= 0
                ? root.ping.updateTarget(root.editing, input, name, interval, timeout, alertMs)
                : root.ping.addTarget(input, name, interval, timeout, alertMs)
            onClosed: {
                root.adding = false;
                root.editing = -1;
            }
        }
    }
}
