/*
 * File: Settings.qml
 *
 * Description:
 * Configuration interface for the plugin: language, modules, bar, ping,
 * alerts, location and devices.
 *
 * Responsibilities:
 * - Expose every user option.
 * - Persist settings via PluginSettings.
 *
 * Dependencies:
 * - utils/Helpers.js (default values)
 * - utils/Tr.qml
 */

import QtQuick
import qs.Common
import qs.Widgets
import qs.Modules.Plugins

import "../../utils/Helpers.js" as Helpers
import "../../utils"

PluginSettings {
    id: root
    pluginId: "dsrnetworkAnalyzer"
    onPluginServiceChanged: if (pluginService) Tr.language = loadValue("language", Helpers.DEFAULTS.language)

    SelectionSetting {
        settingKey: "language"
        label: Tr.tr("Language")
        options: [
            { label: Tr.tr("Same as the shell"), value: "auto" },
            { label: "Español", value: "es" },
            { label: "English", value: "en" }
        ]
        defaultValue: Helpers.DEFAULTS.language
        onValueChanged: Tr.language = value
    }

    StyledText {
        text: Tr.tr("Modules")
        font.pixelSize: Theme.fontSizeLarge
        font.weight: Font.Bold
        color: Theme.primary
    }

    ToggleSetting {
        settingKey: "showSpeed"
        label: Tr.tr("Network Speed")
        defaultValue: Helpers.DEFAULTS.showSpeed
    }

    ToggleSetting {
        settingKey: "showHistory"
        label: Tr.tr("History")
        defaultValue: Helpers.DEFAULTS.showHistory
    }

    ToggleSetting {
        settingKey: "showPing"
        label: Tr.tr("Ping")
        defaultValue: Helpers.DEFAULTS.showPing
    }

    ToggleSetting {
        settingKey: "showConnection"
        label: Tr.tr("Connection")
        defaultValue: Helpers.DEFAULTS.showConnection
    }

    ToggleSetting {
        settingKey: "showLocation"
        label: Tr.tr("Location")
        defaultValue: Helpers.DEFAULTS.showLocation
    }

    ToggleSetting {
        settingKey: "showDevices"
        label: Tr.tr("Connected Devices")
        defaultValue: Helpers.DEFAULTS.showDevices
    }

    ToggleSetting {
        settingKey: "showInternet"
        label: Tr.tr("Internet status")
        defaultValue: Helpers.DEFAULTS.showInternet
    }

    ToggleSetting {
        settingKey: "showUsage"
        label: Tr.tr("Data usage")
        defaultValue: Helpers.DEFAULTS.showUsage
    }

    ToggleSetting {
        settingKey: "showSpeedTest"
        label: Tr.tr("Speed test")
        defaultValue: Helpers.DEFAULTS.showSpeedTest
    }

    ToggleSetting {
        settingKey: "showWifi"
        label: Tr.tr("Wi-Fi")
        defaultValue: Helpers.DEFAULTS.showWifi
    }

    ToggleSetting {
        settingKey: "showConsumption"
        label: Tr.tr("Consumption history")
        defaultValue: Helpers.DEFAULTS.showConsumption
    }

    ToggleSetting {
        settingKey: "showOutages"
        label: Tr.tr("Outage log")
        defaultValue: Helpers.DEFAULTS.showOutages
    }

    ToggleSetting {
        settingKey: "showProcesses"
        label: Tr.tr("Top processes")
        defaultValue: Helpers.DEFAULTS.showProcesses
    }

    ToggleSetting {
        settingKey: "showHotspot"
        label: Tr.tr("Hotspot")
        defaultValue: Helpers.DEFAULTS.showHotspot
    }

    OrderSetting {
        page: root
        settingKey: "summaryOrder"
        label: Tr.tr("Order in Summary tab")
    }

    OrderSetting {
        page: root
        settingKey: "networkOrder"
        label: Tr.tr("Order in Network tab")
    }

    OrderSetting {
        page: root
        settingKey: "activityOrder"
        label: Tr.tr("Order in Activity tab")
    }

    SliderSetting {
        settingKey: "monthlyLimit"
        label: Tr.tr("Monthly data limit (0 = none)")
        defaultValue: Helpers.DEFAULTS.monthlyLimit
        minimum: 0
        maximum: 200
        unit: "GB"
    }

    SliderSetting {
        settingKey: "resetDay"
        label: Tr.tr("Day your plan renews")
        defaultValue: Helpers.DEFAULTS.resetDay
        minimum: 1
        maximum: 28
    }

    SelectionSetting {
        settingKey: "testSize"
        label: Tr.tr("Speed test size")
        options: [
            { label: "5 MB", value: "5" },
            { label: "10 MB", value: "10" },
            { label: "25 MB", value: "25" }
        ]
        defaultValue: Helpers.DEFAULTS.testSize
    }

    StyledText {
        text: Tr.tr("Bar")
        font.pixelSize: Theme.fontSizeLarge
        font.weight: Font.Bold
        color: Theme.primary
    }

    SelectionSetting {
        settingKey: "barStyle"
        label: Tr.tr("Bar style")
        options: [
            { label: Tr.tr("Two lines"), value: "stacked" },
            { label: Tr.tr("One line"), value: "line" },
            { label: Tr.tr("Icon only"), value: "icon" }
        ]
        defaultValue: Helpers.DEFAULTS.barStyle
    }

    ToggleSetting {
        settingKey: "barIcon"
        label: Tr.tr("Show icon in bar")
        defaultValue: Helpers.DEFAULTS.barIcon
    }

    ToggleSetting {
        settingKey: "barPing"
        label: Tr.tr("Show ping in bar")
        description: Tr.tr("Latency to the first server of the list.")
        defaultValue: Helpers.DEFAULTS.barPing
    }

    SliderSetting {
        settingKey: "refreshInterval"
        label: Tr.tr("Refresh interval (seconds)")
        defaultValue: Helpers.DEFAULTS.refreshInterval
        minimum: 1
        maximum: 10
        unit: "s"
    }

    StyledText {
        text: Tr.tr("Ping")
        font.pixelSize: Theme.fontSizeLarge
        font.weight: Font.Bold
        color: Theme.primary
    }

    SliderSetting {
        settingKey: "pingInterval"
        label: Tr.tr("Ping every (seconds)")
        defaultValue: Helpers.DEFAULTS.pingInterval
        minimum: 5
        maximum: 60
        unit: "s"
    }

    ListSettingWithInput {
        settingKey: "pingServers"
        label: Tr.tr("Ping servers")
        description: Tr.tr("Add or remove servers. Host can be an IP or a domain.")
        defaultValue: Helpers.DEFAULTS.pingServers
        fields: [
            { id: "name", label: Tr.tr("Name"), placeholder: "Google", width: 140 },
            { id: "host", label: Tr.tr("Host"), placeholder: "8.8.8.8", width: 180, required: true }
        ]
    }

    StyledText {
        text: Tr.tr("Alerts")
        font.pixelSize: Theme.fontSizeLarge
        font.weight: Font.Bold
        color: Theme.primary
    }

    SelectionSetting {
        settingKey: "notifyStyle"
        label: Tr.tr("How to warn")
        options: [
            { label: Tr.tr("Desktop notification"), value: "desktop" },
            { label: Tr.tr("Toast"), value: "toast" }
        ]
        defaultValue: Helpers.DEFAULTS.notifyStyle
    }

    ToggleSetting {
        settingKey: "alertConnection"
        label: Tr.tr("Internet down and back")
        defaultValue: Helpers.DEFAULTS.alertConnection
    }

    ToggleSetting {
        settingKey: "alertVpn"
        label: Tr.tr("VPN disconnected")
        defaultValue: Helpers.DEFAULTS.alertVpn
    }

    ToggleSetting {
        settingKey: "alertInterface"
        label: Tr.tr("Network interface disconnected")
        defaultValue: Helpers.DEFAULTS.alertInterface
    }

    SliderSetting {
        settingKey: "alertLatency"
        label: Tr.tr("Latency alert above (0 = off)")
        defaultValue: Helpers.DEFAULTS.alertLatency
        minimum: 0
        maximum: 1000
        unit: "ms"
    }

    SliderSetting {
        settingKey: "latencySamples"
        label: Tr.tr("Samples in a row to alert")
        defaultValue: Helpers.DEFAULTS.latencySamples
        minimum: 2
        maximum: 10
    }

    SliderSetting {
        settingKey: "checkInterval"
        label: Tr.tr("Check Internet every")
        defaultValue: Helpers.DEFAULTS.checkInterval
        minimum: 10
        maximum: 120
        unit: "s"
    }

    StyledText {
        text: Tr.tr("Activity and report")
        font.pixelSize: Theme.fontSizeLarge
        font.weight: Font.Bold
        color: Theme.primary
    }

    SliderSetting {
        settingKey: "processCount"
        label: Tr.tr("Processes shown")
        defaultValue: Helpers.DEFAULTS.processCount
        minimum: 3
        maximum: 10
    }

    ToggleSetting {
        settingKey: "reportPublicInfo"
        label: Tr.tr("Include public IP and location in the report")
        defaultValue: Helpers.DEFAULTS.reportPublicInfo
    }

    StyledText {
        text: Tr.tr("Location")
        font.pixelSize: Theme.fontSizeLarge
        font.weight: Font.Bold
        color: Theme.primary
    }

    StringSetting {
        settingKey: "realLocation"
        label: Tr.tr("My real location (optional)")
        description: Tr.tr("Shown as real location, even with a VPN on.")
        placeholder: Tr.tr("City, country")
    }

    ToggleSetting {
        settingKey: "publicLookup"
        label: Tr.tr("Look up public IP and location")
        description: Tr.tr("Sends requests to ipwho.is, which sees your public IP.")
        defaultValue: Helpers.DEFAULTS.publicLookup
    }

    StyledText {
        text: Tr.tr("Connected Devices")
        font.pixelSize: Theme.fontSizeLarge
        font.weight: Font.Bold
        color: Theme.primary
    }

    ToggleSetting {
        settingKey: "alertNewDevices"
        label: Tr.tr("Alert on new devices")
        defaultValue: Helpers.DEFAULTS.alertNewDevices
    }

    SliderSetting {
        settingKey: "scanInterval"
        label: Tr.tr("Scan the network every")
        defaultValue: Helpers.DEFAULTS.scanInterval
        minimum: 15
        maximum: 300
        unit: "s"
    }

    StringSetting {
        settingKey: "sshUser"
        label: Tr.tr("SSH user")
        description: Tr.tr("Empty = your current user.")
        placeholder: "root"
    }

    ListSettingWithInput {
        settingKey: "deviceNames"
        label: Tr.tr("Device names")
        description: Tr.tr("Copy the MAC from the device list.")
        defaultValue: Helpers.DEFAULTS.deviceNames
        fields: [
            { id: "mac", label: "MAC", placeholder: "AA:BB:CC:DD:EE:FF", width: 180, required: true },
            { id: "name", label: Tr.tr("Name"), placeholder: "TV", width: 140, required: true }
        ]
    }
}
