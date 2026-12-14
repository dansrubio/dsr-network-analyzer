/*
 * File: Tr.qml
 *
 * Description:
 * Translations with a language the user can pick in the settings.
 *
 * Responsibilities:
 * - "auto" follows the shell language (I18n.trFor).
 * - "es" / "en" force a language. Keys are the English texts.
 *
 * Dependencies:
 * - translations/es.json
 * - I18n (shell), FileView (Quickshell)
 */

pragma Singleton
import QtQuick
import Quickshell.Io
import qs.Common

QtObject {
    id: root

    property string language: "auto"
    readonly property var _spanish: language === "es" ? _parse(file.text()) : ({})

    property var file: FileView {
        path: decodeURIComponent(Qt.resolvedUrl("../translations/es.json").toString().replace(/^file:\/\//, ""))
        blockLoading: true
    }

    function _parse(text) {
        try {
            return JSON.parse(text);
        } catch (e) {
            return {};
        }
    }

    function tr(term) {
        if (language === "en") return term;
        if (language === "es") return _spanish[term] || term;
        return I18n.trFor("dsrnetworkAnalyzer", term);
    }
}
