// Carga el popout completo con servicios simulados y recorre sus pestañas.
import QtQuick
import QtTest
import "../../ui/popups"
import "../../modules/services"
import "../../utils/Helpers.js" as Helpers
import "../../utils/ModuleRegistry.js" as Registry

TestCase {
    id: test
    name: "Popup"
    when: windowShown
    width: 560
    height: 900
    visible: true

    Rectangle { anchors.fill: parent; color: "#17181c" }

    QtObject { id: connection; property string vpnState: "off"; property string vpnName: ""; property string vpnInterface: ""; property string lanInterface: "wlan0"; property string localIP: "192.168.1.20"; property string gateway: "192.168.1.1" }
    QtObject { id: geo; property bool lookupEnabled: false; property var publicInfo: null; property bool failed: false; property bool throughVpn: false; property string realSource: "unknown"; property string realPlace: "" }
    QtObject { id: scanner; property var devices: []; property var lastIPs: ({}); property var labels: ({}); property var newMacs: []; property var pingResults: ({}); property var traceResults: ({}); property var wakeResults: ({}); property string error: ""; property bool scanning: false; property string gateway: "" }
    QtObject { id: internet; property string state: "ok" }
    QtObject { id: tester; property bool running: false; property bool failed: false; property real download: -1; property real upload: -1; property int totalMB: 15; property var history: [{ time: 2, down: 2e6, up: 1e6, source: "manual" }, { time: 1, down: 1e6, up: 1e6, source: "manual" }]; function clearHistory() {} }
    QtObject { id: outages; property var outages: [] }
    QtObject { id: processes; property int watchers: 0; property var processes: []; property bool ready: false; property bool failed: false }

    QtObject { id: alertStub; property var history: [{ time: 1, title: "High latency", body: "A > 50 ms" }]; function clearHistory() {} }

    DiagnosticsService {
        id: diag
        runner: (command, callback) => Qt.callLater(callback, "", 0)
    }

    PingService {
        id: pings
        active: true
        pluginId: "test"
        servers: [{ name: "Cloudflare DNS", host: "1.1.1.1" }, { name: "Google", host: "https://www.google.com" }]
        runner: (command, callback) => Qt.callLater(callback, "time=" + (10 + Math.random() * 8).toFixed(1) + " ms", 0)
        pluginService: ({ savePluginData: (id, key, value) => pings.servers = value })
    }

    property var layout: null

    Component {
        id: factory
        NetworkPopup {
            width: 560
            height: implicitHeight
            connectionService: connection
            geoService: geo
            deviceService: scanner
            pingService: pings
            internetService: internet
            speedTestService: tester
            outageLog: outages
            processService: processes
            diagnosticsService: diag
            alertService: alertStub
            speed: ({ rx: 2400000, tx: 180000 })
            history: [{ rx: 10, tx: 5 }, { rx: 90000, tx: 2000 }, { rx: 20000, tx: 800 }]
            config: Helpers.readConfig(test.layout ? { layout: test.layout } : {})
            onLayoutEdited: next => test.layout = next
        }
    }

    // Capturas opcionales: solo se guardan si existe tests/shots (DSR_SHOTS=1)
    function snapshot(popup, name) {
        wait(300);
        try {
            grabImage(popup).save("tests/shots/" + name + ".png");
        } catch (e) {
        }
    }

    function find(item, predicate) {
        if (predicate(item)) return item;
        for (let i = 0; i < item.children.length; i++) {
            const found = find(item.children[i], predicate);
            if (found) return found;
        }
        return null;
    }

    function init() { layout = null; }

    function test_everyTabLoads() {
        const popup = createTemporaryObject(factory, test);
        compare(popup.tabs.map(t => t.key).join(), "summary,network,diagnostics,devices,usage,alerts");
        for (const tab of popup.tabs) {
            popup.currentTab = tab.key;
            wait(100);
            for (const item of popup.items)
                verify(find(popup, i => i.moduleId === item.id && i.item !== null), item.id + " did not load");
            snapshot(popup, tab.key);
        }
    }

    function test_addAndHideModule() {
        const popup = createTemporaryObject(factory, test);
        popup.catalogOpen = true;
        wait(50);
        snapshot(popup, "catalog");
        popup.catalogOpen = false;
        popup.editMode = true;
        wait(200);
        snapshot(popup, "edit");
        const card = find(popup, i => i.moduleId === "speed").item;
        card.hideRequested();
        compare(popup.items.map(i => i.id).join(), "internet,history,usage");
        compare(layout.version, 2);
    }

    function test_addTargetFromTheForm() {
        const popup = createTemporaryObject(factory, test);
        popup.currentTab = "diagnostics";
        wait(100);
        const module = find(popup, i => i.moduleId === "ping").item;
        module.adding = true;
        wait(50);
        const field = find(module, i => i.placeholderText !== undefined && i.placeholderText.indexOf("Host") === 0);
        verify(field);
        field.text = "bad host";
        field.accepted();
        verify(find(module, i => i.text === "That is not a valid host, IP or URL"));
        field.text = "GitHub - https://github.com/";
        field.accepted();
        compare(module.adding, false);
        tryVerify(() => pings.results["github.com"] && pings.results["github.com"].status === "online");
        compare(module.trailingText, "3/3");
        wait(100);
        snapshot(popup, "ping-added");
    }
}
