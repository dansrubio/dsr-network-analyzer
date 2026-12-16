// AlertService: umbral por destino, cambio de IP, alerta por programa e historial.
import QtQuick
import QtTest
import "../../modules/services"
import "../../utils/AlertLog.js" as AlertLog

TestCase {
    id: test
    name: "Alerts"
    when: windowShown

    property var state: ({})

    Component {
        id: handlerFactory
        QtObject {
            signal notified(string title, string body)
            function notify(title, body) { notified(title, body); }
            function claim(key) { return true; }
        }
    }
    Component { id: objectFactory; QtObject { property var results: ({}); property var targets: []; property var publicInfo: null; property var processes: []; property int watchers: 0 } }
    Component { id: serviceFactory; AlertService {} }

    function make(config) {
        const store = state;
        const handler = createTemporaryObject(handlerFactory, test);
        const ping = createTemporaryObject(objectFactory, test);
        const geo = createTemporaryObject(objectFactory, test);
        const procs = createTemporaryObject(objectFactory, test);
        const service = createTemporaryObject(serviceFactory, test, {
            handler: handler, ping: ping, geo: geo, processes: procs, pluginId: "x", config: config,
            pluginService: { loadPluginState: (id, key, def) => store[key] !== undefined ? store[key] : def,
                             savePluginState: (id, key, value) => store[key] = JSON.parse(JSON.stringify(value)) }
        });
        return { handler: handler, ping: ping, geo: geo, procs: procs, service: service };
    }

    function init() { state = {}; }

    function test_pureHelpers() {
        compare(AlertLog.ipChanged("", "1.1.1.1"), false);
        compare(AlertLog.ipChanged("1.1.1.1", "1.1.1.1"), false);
        compare(AlertLog.ipChanged("1.1.1.1", "2.2.2.2"), true);
        compare(AlertLog.heavyProcesses([{ name: "a", down: 3e6, up: 0 }, { name: "b", down: 1e5, up: 0 }], 2).length, 1);
        compare(AlertLog.heavyProcesses([{ name: "a", down: 9e9, up: 0 }], 0).length, 0);
        compare(AlertLog.latencyLimit({ alertMs: 50 }, 300), 50);
        compare(AlertLog.latencyLimit({ alertMs: 0 }, 300), 300);
        compare(AlertLog.record([1, 2, 3], 0, 3), [0, 1, 2]);
    }

    function test_perTargetThresholdAndHistory() {
        const c = make({ alertLatency: 0, latencySamples: 2 });
        c.ping.targets = [{ host: "a.com", name: "A", alertMs: 50 }, { host: "b.com", name: "B", alertMs: 0 }];
        c.ping.results = { "a.com": { history: [80, 90], last: 90 }, "b.com": { history: [80, 90], last: 90 } };
        compare(c.service.history.length, 1);
        compare(c.service.history[0].title, "High latency");
        compare(c.service.history[0].body, "A > 50 ms");
        compare(state.alertHistory.length, 1);
    }

    function test_publicIpChange() {
        const c = make({ alertIpChange: true });
        c.geo.publicInfo = { ip: "1.1.1.1" };
        compare(c.service.history.length, 0);
        c.geo.publicInfo = { ip: "2.2.2.2" };
        compare(c.service.history.length, 1);
        compare(c.service.history[0].body, "1.1.1.1 → 2.2.2.2");
        compare(state.lastIp, "2.2.2.2");
    }

    function test_ipChangeSurvivesRestart() {
        state.lastIp = "9.9.9.9";
        const c = make({ alertIpChange: true });
        c.geo.publicInfo = { ip: "1.1.1.1" };
        compare(c.service.history.length, 1);
    }

    function test_processAlertAndWatch() {
        const c = make({ alertProcessMB: 2 });
        compare(c.procs.watchers, 1);
        c.procs.processes = [{ name: "firefox", down: 5e6, up: 0 }];
        compare(c.service.history.length, 1);
        c.procs.processes = [{ name: "firefox", down: 6e6, up: 0 }];
        compare(c.service.history.length, 1);   // sigue alto: no repite
        c.service.config = { alertProcessMB: 0 };
        compare(c.procs.watchers, 0);
    }

    function test_historyLoadsAndClears() {
        state.alertHistory = [{ time: 1, title: "T", body: "" }];
        const c = make({});
        compare(c.service.history.length, 1);
        c.service.clearHistory();
        compare(state.alertHistory, []);
    }
}
