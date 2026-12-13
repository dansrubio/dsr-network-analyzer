/*
 * File: LocationModule.qml
 *
 * Description:
 * Popout module with the real location and the one derived from the
 * public IP (virtual when a VPN is active).
 *
 * Responsibilities:
 * - Present GeoLocationService data and say where each value comes from.
 *
 * Dependencies:
 * - ui/components/ModuleCard.qml
 * - ui/components/InfoRow.qml
 */

import QtQuick
import qs.Common
import qs.Widgets

ModuleCard {
    id: root

    property var geo: null

    iconName: "location_on"
    title: I18n.trFor("dsrnetworkAnalyzer", "Location")

    InfoRow {
        width: parent.width
        label: {
            const sources = {
                manual: I18n.trFor("dsrnetworkAnalyzer", "set in settings"),
                now: I18n.trFor("dsrnetworkAnalyzer", "detected now"),
                saved: I18n.trFor("dsrnetworkAnalyzer", "last seen without VPN"),
                unknown: I18n.trFor("dsrnetworkAnalyzer", "not detected yet")
            };
            return I18n.trFor("dsrnetworkAnalyzer", "Real") + (root.geo ? " · " + sources[root.geo.realSource] : "");
        }
        value: root.geo ? root.geo.realPlace : ""
    }
    InfoRow {
        width: parent.width
        label: root.geo && root.geo.throughVpn ? I18n.trFor("dsrnetworkAnalyzer", "Virtual (through VPN)") : I18n.trFor("dsrnetworkAnalyzer", "According to your IP")
        value: {
            if (!root.geo) return "";
            if (!root.geo.lookupEnabled) return I18n.trFor("dsrnetworkAnalyzer", "Lookup disabled in settings");
            if (root.geo.publicInfo) return root.geo.publicInfo.place;
            return root.geo.failed ? I18n.trFor("dsrnetworkAnalyzer", "Could not be checked") : "…";
        }
    }
    StyledText {
        width: parent.width
        text: I18n.trFor("dsrnetworkAnalyzer", "IP location is approximate (city level).")
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.surfaceVariantText
    }
}
