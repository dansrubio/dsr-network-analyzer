/*
 * File: Settings.qml
 *
 * Description:
 * Configuration interface for the plugin: modules, bar, ping, location
 * and devices.
 *
 * Responsibilities:
 * - Expose every user option.
 * - Persist settings via PluginSettings.
 *
 * Dependencies:
 * - utils/Helpers.js (default values)
 */

import QtQuick
import qs.Common
import qs.Widgets
import qs.Modules.Plugins

import "../../utils/Helpers.js" as Helpers

PluginSettings {
    id: root
    pluginId: "dsrnetworkAnalyzer"

    StyledText {
        text: I18n.trFor("dsrnetworkAnalyzer", "Modules")
        font.pixelSize: Theme.fontSizeLarge
        font.weight: Font.Bold
        color: Theme.primary
    }

    ToggleSetting {
        settingKey: "showSpeed"
        label: I18n.trFor("dsrnetworkAnalyzer", "Network Speed")
        defaultValue: Helpers.DEFAULTS.showSpeed
    }

    ToggleSetting {
        settingKey: "showHistory"
        label: I18n.trFor("dsrnetworkAnalyzer", "History")
        defaultValue: Helpers.DEFAULTS.showHistory
    }

    ToggleSetting {
        settingKey: "showPing"
        label: I18n.trFor("dsrnetworkAnalyzer", "Ping")
        defaultValue: Helpers.DEFAULTS.showPing
    }

    ToggleSetting {
        settingKey: "showConnection"
        label: I18n.trFor("dsrnetworkAnalyzer", "Connection")
        defaultValue: Helpers.DEFAULTS.showConnection
    }

    ToggleSetting {
        settingKey: "showLocation"
        label: I18n.trFor("dsrnetworkAnalyzer", "Location")
        defaultValue: Helpers.DEFAULTS.showLocation
    }

    ToggleSetting {
        settingKey: "showDevices"
        label: I18n.trFor("dsrnetworkAnalyzer", "Connected Devices")
        defaultValue: Helpers.DEFAULTS.showDevices
    }

    ToggleSetting {
        settingKey: "showInternet"
        label: I18n.trFor("dsrnetworkAnalyzer", "Internet status")
        defaultValue: Helpers.DEFAULTS.showInternet
    }

    ToggleSetting {
        settingKey: "showUsage"
        label: I18n.trFor("dsrnetworkAnalyzer", "Data usage")
        defaultValue: Helpers.DEFAULTS.showUsage
    }

    ToggleSetting {
        settingKey: "showSpeedTest"
        label: I18n.trFor("dsrnetworkAnalyzer", "Speed test")
        defaultValue: Helpers.DEFAULTS.showSpeedTest
    }

    ToggleSetting {
        settingKey: "showWifi"
        label: I18n.trFor("dsrnetworkAnalyzer", "Wi-Fi")
        defaultValue: Helpers.DEFAULTS.showWifi
    }

    OrderSetting {
        page: root
        settingKey: "summaryOrder"
        label: I18n.trFor("dsrnetworkAnalyzer", "Order in Summary tab")
    }

    OrderSetting {
        page: root
        settingKey: "networkOrder"
        label: I18n.trFor("dsrnetworkAnalyzer", "Order in Network tab")
    }

    SliderSetting {
        settingKey: "monthlyLimit"
        label: I18n.trFor("dsrnetworkAnalyzer", "Monthly data limit (0 = none)")
        defaultValue: Helpers.DEFAULTS.monthlyLimit
        minimum: 0
        maximum: 200
        unit: "GB"
    }

    SliderSetting {
        settingKey: "resetDay"
        label: I18n.trFor("dsrnetworkAnalyzer", "Day your plan renews")
        defaultValue: Helpers.DEFAULTS.resetDay
        minimum: 1
        maximum: 28
    }

    SelectionSetting {
        settingKey: "testSize"
        label: I18n.trFor("dsrnetworkAnalyzer", "Speed test size")
        options: [
            { label: "5 MB", value: "5" },
            { label: "10 MB", value: "10" },
            { label: "25 MB", value: "25" }
        ]
        defaultValue: Helpers.DEFAULTS.testSize
    }

    StyledText {
        text: I18n.trFor("dsrnetworkAnalyzer", "Bar")
        font.pixelSize: Theme.fontSizeLarge
        font.weight: Font.Bold
        color: Theme.primary
    }

    SelectionSetting {
        settingKey: "barStyle"
        label: I18n.trFor("dsrnetworkAnalyzer", "Bar style")
        options: [
            { label: I18n.trFor("dsrnetworkAnalyzer", "Two lines"), value: "stacked" },
            { label: I18n.trFor("dsrnetworkAnalyzer", "One line"), value: "line" },
            { label: I18n.trFor("dsrnetworkAnalyzer", "Icon only"), value: "icon" }
        ]
        defaultValue: Helpers.DEFAULTS.barStyle
    }

    ToggleSetting {
        settingKey: "barIcon"
        label: I18n.trFor("dsrnetworkAnalyzer", "Show icon in bar")
        defaultValue: Helpers.DEFAULTS.barIcon
    }

    ToggleSetting {
        settingKey: "barPing"
        label: I18n.trFor("dsrnetworkAnalyzer", "Show ping in bar")
        description: I18n.trFor("dsrnetworkAnalyzer", "Latency to the first server of the list.")
        defaultValue: Helpers.DEFAULTS.barPing
    }

    SliderSetting {
        settingKey: "refreshInterval"
        label: I18n.trFor("dsrnetworkAnalyzer", "Refresh interval (seconds)")
        defaultValue: Helpers.DEFAULTS.refreshInterval
        minimum: 1
        maximum: 10
        unit: "s"
    }

    StyledText {
        text: I18n.trFor("dsrnetworkAnalyzer", "Ping")
        font.pixelSize: Theme.fontSizeLarge
        font.weight: Font.Bold
        color: Theme.primary
    }

    SliderSetting {
        settingKey: "pingInterval"
        label: I18n.trFor("dsrnetworkAnalyzer", "Ping every (seconds)")
        defaultValue: Helpers.DEFAULTS.pingInterval
        minimum: 5
        maximum: 60
        unit: "s"
    }

    ListSettingWithInput {
        settingKey: "pingServers"
        label: I18n.trFor("dsrnetworkAnalyzer", "Ping servers")
        description: I18n.trFor("dsrnetworkAnalyzer", "Add or remove servers. Host can be an IP or a domain.")
        defaultValue: Helpers.DEFAULTS.pingServers
        fields: [
            { id: "name", label: I18n.trFor("dsrnetworkAnalyzer", "Name"), placeholder: "Google", width: 140 },
            { id: "host", label: I18n.trFor("dsrnetworkAnalyzer", "Host"), placeholder: "8.8.8.8", width: 180, required: true }
        ]
    }

    StyledText {
        text: I18n.trFor("dsrnetworkAnalyzer", "Location")
        font.pixelSize: Theme.fontSizeLarge
        font.weight: Font.Bold
        color: Theme.primary
    }

    StringSetting {
        settingKey: "realLocation"
        label: I18n.trFor("dsrnetworkAnalyzer", "My real location (optional)")
        description: I18n.trFor("dsrnetworkAnalyzer", "Shown as real location, even with a VPN on.")
        placeholder: I18n.trFor("dsrnetworkAnalyzer", "City, country")
    }

    ToggleSetting {
        settingKey: "publicLookup"
        label: I18n.trFor("dsrnetworkAnalyzer", "Look up public IP and location")
        description: I18n.trFor("dsrnetworkAnalyzer", "Sends requests to ipwho.is, which sees your public IP.")
        defaultValue: Helpers.DEFAULTS.publicLookup
    }

    StyledText {
        text: I18n.trFor("dsrnetworkAnalyzer", "Connected Devices")
        font.pixelSize: Theme.fontSizeLarge
        font.weight: Font.Bold
        color: Theme.primary
    }

    ToggleSetting {
        settingKey: "alertNewDevices"
        label: I18n.trFor("dsrnetworkAnalyzer", "Alert on new devices")
        defaultValue: Helpers.DEFAULTS.alertNewDevices
    }

    ListSettingWithInput {
        settingKey: "deviceNames"
        label: I18n.trFor("dsrnetworkAnalyzer", "Device names")
        description: I18n.trFor("dsrnetworkAnalyzer", "Copy the MAC from the device list.")
        defaultValue: Helpers.DEFAULTS.deviceNames
        fields: [
            { id: "mac", label: "MAC", placeholder: "AA:BB:CC:DD:EE:FF", width: 180, required: true },
            { id: "name", label: I18n.trFor("dsrnetworkAnalyzer", "Name"), placeholder: "TV", width: 140, required: true }
        ]
    }
}
