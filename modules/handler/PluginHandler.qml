/*
 * File: PluginHandler.qml
 *
 * Description:
 * User actions triggered from the popout.
 *
 * Responsibilities:
 * - Copy text to the clipboard through the shell CLI.
 * - Show notices (new devices).
 * - Open a device's web page in the browser.
 *
 * Dependencies:
 * - `dms cl copy` and ToastService (shell)
 */

import QtQuick
import Quickshell
import qs.Common
import qs.Services

QtObject {
    function copy(text) {
        Quickshell.execDetached([Proc.dmsBin, "cl", "copy", text]);
        ToastService.showInfo(I18n.trFor("dsrnetworkAnalyzer", "Copied: %1").arg(text));
    }

    function notifyNewDevices(devices) {
        for (const device of devices)
            ToastService.showInfo(I18n.trFor("dsrnetworkAnalyzer", "New device on your network: %1").arg(device.ip + " " + (device.host || device.vendor || device.mac)));
    }

    function notifyLimit(level) {
        ToastService.showInfo(I18n.trFor("dsrnetworkAnalyzer", "You have used %1% of your monthly data").arg(level));
    }

    function openWeb(ip) {
        Qt.openUrlExternally("http://" + ip);
    }
}
