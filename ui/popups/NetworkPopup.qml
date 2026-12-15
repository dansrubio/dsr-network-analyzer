/*
 * File: NetworkPopup.qml
 *
 * Description:
 * Popout with a modular dashboard: tabs, a grid of modules per tab, edit
 * mode and the module catalog.
 *
 * Signals:
 * - layoutEdited(layout): the user changed the dashboard; Main.qml saves it.
 *
 * Dependencies:
 * - ui/grid/ModuleGrid.qml, ModuleCatalog.qml, ModuleFactory.qml
 * - ui/components/ReportBar.qml
 * - utils/ModuleRegistry.js, utils/LayoutModel.js, utils/Tr.qml
 * - modules/handler/PluginHandler.qml
 */

import QtQuick
import QtQuick.Window
import qs.Common
import qs.Widgets
import qs.DCommon.Widgets

import "../../utils"
import "../../utils/Helpers.js" as Helpers
import "../../utils/LayoutModel.js" as LayoutModel
import "../../utils/ModuleRegistry.js" as Registry
import "../components"
import "../grid"
import "../../modules/handler"

Item {
    id: root

    property var speed: ({ rx: 0, tx: 0 })
    property var history: []
    property int historySize: 60
    property var usage: ({ rx: 0, tx: 0, monthRx: 0, monthTx: 0 })
    property var connectionService: null
    property var geoService: null
    property var deviceService: null
    property var pingService: null
    property var internetService: null
    property var speedTestService: null
    property var outageLog: null
    property var processService: null
    property var socketsService: null
    property var diagnosticsService: null
    property var alertService: null
    property var config: Helpers.readConfig({})
    signal layoutEdited(var layout)

    property string currentTab: "summary"
    property bool editMode: false
    property bool catalogOpen: false

    readonly property var dashboard: LayoutModel.resolve(config)
    // Al editar se ven todas las pestañas, para poder llenar las vacías
    readonly property string _tabKeys: Registry.TABS
        .filter(tab => editMode || dashboard.tabs[tab.key].length > 0).map(tab => tab.key).join(",")
    // Se compara como texto para no rehacer la barra con cada guardado
    readonly property var tabs: _tabKeys.split(",").filter(key => key !== "").map(key => {
        const tab = Registry.tab(key);
        return { key: key, text: Tr.tr(tab.title), icon: tab.icon };
    })
    readonly property string shownTab: tabs.some(tab => tab.key === currentTab) ? currentTab
        : tabs.length > 0 ? tabs[0].key : "summary"
    readonly property string _itemsKey: JSON.stringify(dashboard.tabs[shownTab])
    readonly property var items: JSON.parse(_itemsKey)
    readonly property real _maxBody: Screen.height > 0 ? Screen.height * 0.7 : 640

    function _save(items) {
        layoutEdited(LayoutModel.setItems(dashboard, shownTab, items));
    }

    implicitWidth: 560
    implicitHeight: bar.height + tools.height + Theme.spacingM * 2
        + Math.min(body.implicitHeight, _maxBody) + report.height + Theme.spacingM

    PluginHandler {
        id: actions
    }

    ModuleFactory {
        id: factory
        popup: root
        handler: actions
    }

    DTabBar {
        id: bar
        width: parent.width
        model: root.tabs
        currentIndex: Math.max(0, root.tabs.findIndex(tab => tab.key === root.shownTab))
        spacing: Theme.spacingXS
        onTabClicked: index => {
            root.currentTab = root.tabs[index].key;
            root.catalogOpen = false;
            scroller.contentY = 0;
        }
    }

    Row {
        id: tools
        anchors.top: bar.bottom
        anchors.topMargin: Theme.spacingM
        anchors.right: parent.right
        spacing: Theme.spacingXS

        DButton {
            variant: "tonal"
            iconName: "add"
            text: Tr.tr("Add module")
            onClicked: root.catalogOpen = true
        }
        DButton {
            variant: root.editMode ? "filled" : "tonal"
            iconName: root.editMode ? "check" : "dashboard_customize"
            text: root.editMode ? Tr.tr("Done") : Tr.tr("Edit layout")
            onClicked: root.editMode = !root.editMode
        }
    }

    DFlickable {
        id: scroller
        anchors.top: tools.bottom
        anchors.topMargin: Theme.spacingM
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: report.top
        anchors.bottomMargin: Theme.spacingM
        contentHeight: body.implicitHeight
        interactive: !grid.interacting
        clip: true

        Column {
            id: body
            width: scroller.width
            spacing: Theme.spacingM

            ModuleCatalog {
                width: parent.width
                visible: root.catalogOpen
                tabKey: root.shownTab
                present: root.items.map(item => item.id)
                onClosed: root.catalogOpen = false
                onPicked: id => {
                    root.catalogOpen = false;
                    root.layoutEdited(LayoutModel.addModule(root.dashboard, root.shownTab, id));
                }
            }

            StyledText {
                width: parent.width
                visible: !root.catalogOpen && root.items.length === 0
                text: Tr.tr("This tab is empty. Use “Add module”.")
                color: Theme.surfaceVariantText
            }

            ModuleGrid {
                id: grid
                width: parent.width
                visible: !root.catalogOpen
                items: root.items
                componentFor: id => factory.componentFor(id)
                editMode: root.editMode
                onEdited: items => root._save(items)
            }
        }
    }

    ReportBar {
        id: report
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        popup: root
        handler: actions
    }
}
