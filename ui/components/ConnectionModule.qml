/*
 * File: ConnectionModule.qml
 *
 * Description:
 * Popout module with VPN state, local IP, public IP and provider.
 *
 * Responsibilities:
 * - Present ConnectionService and GeoLocationService data.
 *
 * Dependencies:
 * - ui/components/ModuleCard.qml
 * - ui/components/InfoRow.qml
 */

import QtQuick
import qs.Common
import qs.Widgets
import qs.DCommon.Widgets
import qs.Services

ModuleCard {
    id: root

    property var connection: null
    property var geo: null
    property var handler: null

    readonly property string vpnState: connection ? connection.vpnState : "off"
    readonly property string vpnDetail: connection ? (connection.vpnName || connection.vpnInterface) : ""

    iconName: vpnState === "on" ? "vpn_lock" : "lan"
    title: I18n.trFor("dsrnetworkAnalyzer", "Connection")

    Row {
        spacing: Theme.spacingS

        Rectangle {
            width: 8
            height: 8
            radius: 4
            color: root.vpnState === "on" ? Theme.primary : root.vpnState === "split" ? Theme.tertiary : Theme.outline
            anchors.verticalCenter: parent.verticalCenter
        }
        StyledText {
            text: {
                const states = {
                    on: I18n.trFor("dsrnetworkAnalyzer", "VPN active"),
                    split: I18n.trFor("dsrnetworkAnalyzer", "VPN up, internet goes outside it"),
                    off: I18n.trFor("dsrnetworkAnalyzer", "No VPN detected")
                };
                return states[root.vpnState] + (root.vpnDetail ? " · " + root.vpnDetail : "");
            }
            font.pixelSize: Theme.fontSizeSmall
            color: Theme.surfaceText
        }
    }

    // Perfiles de NetworkManager que gestiona el shell
    Flow {
        width: parent.width
        spacing: Theme.spacingXS
        visible: DMSNetworkService.vpnAvailable

        Repeater {
            model: DMSNetworkService.vpnProfiles

            DButton {
                required property var modelData
                readonly property bool on: DMSNetworkService.activeUuids.indexOf(modelData.uuid) >= 0

                variant: on ? "filled" : "tonal"
                enabled: !DMSNetworkService.vpnIsBusy
                iconName: on ? "link_off" : "vpn_key"
                text: (on ? I18n.trFor("dsrnetworkAnalyzer", "Disconnect %1") : I18n.trFor("dsrnetworkAnalyzer", "Connect %1")).arg(modelData.name)
                onClicked: on ? DMSNetworkService.disconnectVpn(modelData.uuid) : DMSNetworkService.connectVpn(modelData.uuid)
            }
        }
    }
    StyledText {
        width: parent.width
        visible: !DMSNetworkService.vpnAvailable || DMSNetworkService.vpnProfiles.length === 0
        text: I18n.trFor("dsrnetworkAnalyzer", "To connect from here, add the VPN to NetworkManager.")
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.surfaceVariantText
    }

    InfoRow {
        width: parent.width
        label: I18n.trFor("dsrnetworkAnalyzer", "Local IP")
        value: root.connection ? root.connection.localIP : ""
        copyable: true
        onCopyRequested: text => root.handler.copy(text)
    }
    InfoRow {
        width: parent.width
        visible: root.geo !== null && root.geo.lookupEnabled
        label: I18n.trFor("dsrnetworkAnalyzer", "Public IP")
        value: root.geo && root.geo.publicInfo ? root.geo.publicInfo.ip : ""
        copyable: true
        onCopyRequested: text => root.handler.copy(text)
    }
    InfoRow {
        width: parent.width
        visible: value !== ""
        label: I18n.trFor("dsrnetworkAnalyzer", "Provider")
        value: root.geo && root.geo.publicInfo ? root.geo.publicInfo.isp : ""
    }
}
