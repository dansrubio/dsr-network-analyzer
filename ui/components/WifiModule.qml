/*
 * File: WifiModule.qml
 *
 * Description:
 * Wi-Fi network name, signal, details and a QR code to share it.
 *
 * Responsibilities:
 * - Ask the shell for the details and the QR image (no passwords handled here).
 * - Delete the QR image when it is hidden.
 *
 * Dependencies:
 * - ModuleCard.qml, InfoRow.qml
 * - DMSNetworkService and DMSService (shell)
 * - utils/Tr.qml
 */

import QtQuick
import qs.Common
import qs.Widgets
import qs.DCommon.Widgets
import qs.Services

import "../../utils"

ModuleCard {
    id: root

    property var handler: null

    readonly property bool connected: DMSNetworkService.wifiConnected
    readonly property int strength: DMSNetworkService.wifiSignalStrength
    readonly property string ssid: connected ? DMSNetworkService.currentWifiSSID : ""
    property bool showDetails: false
    property var band: null
    property var qrPaths: []
    property bool qrFailed: false

    function loadDetails() {
        DMSService.sendRequest("network.info", { ssid: ssid }, response => {
            const bands = response.result && response.result.bands || [];
            root.band = bands.find(b => b.connected) || bands[0] || null;
        });
    }

    function showQr() {
        qrFailed = false;
        DMSService.sendRequest("network.qrcode", { ssid: ssid }, response => {
            if (response.error || !response.result)
                root.qrFailed = true;
            else
                root.qrPaths = response.result;
        });
    }

    function hideQr() {
        for (const path of qrPaths)
            DMSService.sendRequest("network.delete-qrcode", { path: path }, () => {});
        qrPaths = [];
    }

    onSsidChanged: {
        hideQr();
        showDetails = false;
        band = null;
    }
    Component.onDestruction: hideQr()

    iconName: connected ? "wifi" : "wifi_off"
    title: "Wi-Fi"
    trailingText: connected ? strength + "%" : ""

    StyledText {
        width: parent.width
        text: root.connected ? root.ssid : Tr.tr("Not connected over Wi-Fi")
        font.pixelSize: Theme.fontSizeMedium
        color: Theme.surfaceText
    }
    Rectangle {
        visible: root.connected
        width: parent.width
        height: 8
        radius: 4
        color: Theme.surfaceContainerHighest

        Rectangle {
            width: parent.width * root.strength / 100
            height: parent.height
            radius: parent.radius
            color: root.strength >= 60 ? Theme.primary : root.strength >= 35 ? Theme.tertiary : Theme.error
        }
    }

    Flow {
        width: parent.width
        spacing: Theme.spacingXS
        visible: root.connected

        DButton {
            variant: "tonal"
            iconName: "info"
            text: Tr.tr("Details")
            onClicked: {
                root.showDetails = !root.showDetails;
                if (root.showDetails)
                    root.loadDetails();
            }
        }
        DButton {
            variant: "tonal"
            iconName: "qr_code_2"
            text: root.qrPaths.length ? Tr.tr("Hide QR") : Tr.tr("Share with QR")
            onClicked: root.qrPaths.length ? root.hideQr() : root.showQr()
        }
    }

    Repeater {
        model: root.showDetails && root.band ? [
            { label: Tr.tr("Band and channel"), value: (root.band.frequency / 1000).toFixed(1) + " GHz · " + Tr.tr("channel") + " " + root.band.channel },
            { label: Tr.tr("Link rate"), value: root.band.rate + " Mbit/s" },
            { label: "BSSID", value: root.band.bssid },
            { label: Tr.tr("Security"), value: root.band.secured ? Tr.tr("Protected") : Tr.tr("Open") }
        ] : []

        InfoRow {
            required property var modelData

            width: parent.width
            label: modelData.label
            value: modelData.value
            copyable: true
            onCopyRequested: text => root.handler.copy(text)
        }
    }

    Rectangle {
        visible: root.qrPaths.length > 0
        anchors.horizontalCenter: parent.horizontalCenter
        width: 200
        height: 200
        color: "white"
        radius: Theme.cornerRadius

        Image {
            anchors.fill: parent
            anchors.margins: Theme.spacingS
            fillMode: Image.PreserveAspectFit
            cache: false
            // [0] sigue los colores del tema, [1] es blanco y negro
            source: root.qrPaths.length ? "file://" + root.qrPaths[root.qrPaths.length - 1] : ""
        }
    }
    StyledText {
        width: parent.width
        visible: root.qrFailed
        text: Tr.tr("Could not create the QR code")
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.error
    }
}
