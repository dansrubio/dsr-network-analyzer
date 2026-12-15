// Historial y programación del speed test, y las exportaciones CSV/JSON.
import QtQuick
import QtTest
import "../../modules/services"
import "../../utils/DataExport.js" as DataExport
import "../../utils/Helpers.js" as Helpers

TestCase {
    id: test
    name: "SpeedAndExport"
    when: windowShown

    property var state: ({})
    property var clock: 1000000000000
    property int runs: 0
    property bool fail: false

    Component {
        id: factory
        SpeedTestService {
            runner: (command, callback) => {
                const upload = command.join(" ").indexOf("__up") >= 0;
                test.runs += upload ? 0 : 1;
                Qt.callLater(callback, test.fail ? "" : (upload ? "250000" : "1250000"), test.fail ? 1 : 0);
            }
            now: () => test.clock
            pluginId: "x"
        }
    }

    function make(hours) {
        const store = state;
        return createTemporaryObject(factory, test, { scheduleHours: hours, pluginService: {
            loadPluginState: (id, key, def) => store[key] !== undefined ? store[key] : def,
            savePluginState: (id, key, value) => store[key] = JSON.parse(JSON.stringify(value)) } });
    }

    function init() { state = {}; clock = 1000000000000; runs = 0; fail = false; }

    function test_manualTestIsRecorded() {
        const s = make(0);
        s.start();
        tryVerify(() => s.history.length === 1);
        compare(s.history[0].down, 1250000);
        compare(s.history[0].source, "manual");
        compare(state.speedHistory.length, 1);
    }

    function test_failedTestIsNotRecorded() {
        fail = true;
        const s = make(0);
        s.start();
        tryVerify(() => !s.running);
        compare(s.history.length, 0);
        verify(s.failed);
    }

    function test_scheduledRunsWhenDueOnlyOnce() {
        const s = make(1);   // sin historial: toca ya
        tryVerify(() => s.history.length === 1);
        compare(s.history[0].source, "scheduled");
        clock += 30 * 60000;
        s.checkSchedule();
        wait(50);
        compare(runs, 1);
        clock += 31 * 60000;
        s.checkSchedule();
        tryVerify(() => s.history.length === 2);
    }

    function test_scheduleOffAndSurvivesRestart() {
        state.speedHistory = [{ time: clock, down: 1, up: 1, source: "manual" }];
        const s = make(24);
        wait(50);
        compare(runs, 0);   // la última prueba es reciente aunque se reinició
        compare(s.history.length, 1);
        const off = make(0);
        wait(50);
        compare(runs, 0);
    }

    function test_trend() {
        compare(DataExport.trend([{ down: 1, up: 1 }]), null);
        const t = DataExport.trend([{ down: 150, up: 50 }, { down: 100, up: 100 }, { down: 100, up: 100 }]);
        compare(t.down, 50);
        compare(t.up, -50);
        compare(t.samples, 2);
    }

    function test_speedCsvAndJson() {
        const list = [{ time: 0, down: 12500000, up: 2500000, source: "scheduled" }];
        compare(DataExport.speedCsv(list), "time,download_mbps,upload_mbps,source\n1970-01-01T00:00:00.000Z,100,20,scheduled");
        compare(JSON.parse(DataExport.speedJson(list))[0].download_bytes_per_second, 12500000);
    }

    function test_latencyCsv() {
        const targets = [{ name: "Goo, gle", host: "google.com", valid: true }, { name: "x", host: "bad host", valid: false }];
        const csv = DataExport.latencyCsv(targets, { "google.com": { status: "online", last: 10, history: [10, null, 20] } });
        const rows = csv.split("\n");
        compare(rows.length, 2);
        compare(rows[1], '"Goo, gle",google.com,online,10,10,15,20,10,33,3');
    }

    function test_usageCsv() {
        compare(DataExport.usageCsv({ months: [{ key: "2026-12", rx: 5, tx: 1 }], days: [{ key: "2026-12-15", rx: 2, tx: 0 }] }),
            "period,date,downloaded_bytes,uploaded_bytes\nmonth,2026-12,5,1\nday,2026-12-15,2,0");
    }
}
