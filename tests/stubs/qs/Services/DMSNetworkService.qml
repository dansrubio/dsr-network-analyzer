// Doble de prueba de la shell: solo lo que usa el plugin. No es el original.
pragma Singleton
import QtQuick
QtObject {
    property bool vpnConnected: false
    property bool vpnAvailable: false
    property bool vpnIsBusy: false
    property bool wifiConnected: false
    property bool hotspotAvailable: false
    property bool hotspotEnabled: false
    property bool hotspotConfigured: false
    property bool hotspotBusy: false
    property bool hotspotWouldDisconnectWifi: false
    property var activeUuids: []
    property var vpnProfiles: []
    property string activeName: ""
    property string currentWifiSSID: ""
    property string hotspotSSID: ""
    property int wifiSignalStrength: 0
}
