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
import qs.DCommon.Widgets
import "../../utils"

ModuleCard {
    id: root

    property var geo: null

    iconName: "location_on"
    title: Tr.tr("Location")

    InfoRow {
        width: parent.width
        label: {
            const sources = {
                manual: Tr.tr("set in settings"),
                now: Tr.tr("detected now"),
                saved: Tr.tr("last seen without VPN"),
                unknown: Tr.tr("not detected yet")
            };
            return Tr.tr("Real") + (root.geo ? " · " + sources[root.geo.realSource] : "");
        }
        value: root.geo ? root.geo.realPlace : ""
    }
    InfoRow {
        width: parent.width
        label: root.geo && root.geo.throughVpn ? Tr.tr("Virtual (through VPN)") : Tr.tr("According to your IP")
        value: {
            if (!root.geo) return "";
            if (!root.geo.lookupEnabled) return Tr.tr("Lookup disabled in settings");
            if (root.geo.publicInfo) return root.geo.publicInfo.place;
            return root.geo.failed ? Tr.tr("Could not be checked") : "…";
        }
    }
    DButton {
        visible: root.geo !== null && root.geo.publicInfo !== null && (root.geo.publicInfo.coordinates || "") !== ""
        variant: "tonal"
        iconName: "map"
        text: Tr.tr("Open map")
        onClicked: Qt.openUrlExternally("https://www.openstreetmap.org/?mlat=" + root.geo.publicInfo.coordinates.replace(",", "&mlon=") + "#map=10/" + root.geo.publicInfo.coordinates.replace(",", "/"))
    }
    StyledText {
        width: parent.width
        text: Tr.tr("IP location is approximate (city level).")
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.surfaceVariantText
    }
}
