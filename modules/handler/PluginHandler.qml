/*
 * File: PluginHandler.qml
 *
 * Description:
 * User actions triggered from the popout, and notices.
 *
 * Responsibilities:
 * - Copy text to the clipboard through the shell CLI.
 * - Show notices as desktop notifications or toasts.
 * - Open a device's web page or an SSH session.
 *
 * Dependencies:
 * - `dms cl copy`, `dms notify`, ToastService and SessionData (shell)
 * - utils/Helpers.js, utils/Tr.qml
 */

import QtQuick
import Quickshell
import qs.Common
import qs.Services

import "../../utils"
import "../../utils/Helpers.js" as Helpers

QtObject {
    id: root

    property var pluginService: null
    property string pluginId: ""
    property bool desktop: true

    // Cada aviso enviado; AlertService lo guarda en el historial
    signal notified(string title, string body)

    function copy(text, message) {
        Quickshell.execDetached([Proc.dmsBin, "cl", "copy", text]);
        ToastService.showInfo(message || Tr.tr("Copied: %1").arg(text));
    }

    function notify(title, body) {
        notified(title, body);
        if (desktop)
            Quickshell.execDetached([Proc.dmsBin, "notify", "-a", "DSR Network Analyzer", "-i", "network-wired", title, body]);
        else
            ToastService.showInfo(body ? title + ": " + body : title);
    }

    // Con varias barras, solo una debe avisar de cada suceso
    function claim(key) {
        if (!pluginService) return true;
        const claims = pluginService.loadPluginState(pluginId, "claims", {});
        const now = Date.now();
        if (now - (claims[key] || 0) < 30000) return false;
        pluginService.savePluginState(pluginId, "claims", Object.assign({}, claims, { [key]: now }));
        return true;
    }

    function notifyNewDevices(devices) {
        for (const device of devices)
            notify(Tr.tr("New device on your network"), device.ip + " " + (device.host || device.vendor || device.mac));
    }

    function notifyLimit(level) {
        notify(Tr.tr("You have used %1% of your monthly data").arg(level), "");
    }

    function openWeb(ip) {
        Qt.openUrlExternally("http://" + ip);
    }

    function openSsh(ip, user) {
        if (!Helpers.isValidHost(ip) || (user && !Helpers.isValidUser(user))) {
            ToastService.showInfo(Tr.tr("Invalid SSH user or address"));
            return;
        }
        // $1 = terminal preferido, $2 = destino, $3 = dms (para avisar si no hay terminal)
        const script = 'for t in "$1" ghostty kitty foot alacritty wezterm konsole gnome-terminal xterm; do '
            + 'command -v "$t" >/dev/null 2>&1 || continue; '
            + 'case "$t" in gnome-terminal) exec "$t" -- ssh "$2";; wezterm) exec "$t" start -- ssh "$2";; '
            + '*) exec "$t" -e ssh "$2";; esac; done; exec "$3" notify "SSH" "No terminal found"';
        Quickshell.execDetached(["sh", "-c", script, "ssh", SessionData.resolveTerminal(), user ? user + "@" + ip : ip, Proc.dmsBin]);
    }
}
