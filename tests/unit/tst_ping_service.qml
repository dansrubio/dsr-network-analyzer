// Smoke test del PingService real, con `ping` y los ajustes simulados.
import QtQuick
import QtTest
import "../../modules/services"

TestCase {
    id: test
    name: "PingService"
    when: windowShown

    property var sent: []
    property var saved: null
    property string reply: "64 bytes from 142.250.0.1: icmp_seq=1 ttl=57 time=14.2 ms"
    property int exitCode: 0

    Component {
        id: factory
        PingService {
            pluginId: "dsrnetworkAnalyzer"
            runner: (command, callback) => {
                test.sent.push(command);
                const output = test.reply, code = test.exitCode;
                Qt.callLater(callback, output, code);
            }
        }
    }

    // Como en la shell: guardar cambia los ajustes y el servicio los relee
    function create(servers) {
        const service = createTemporaryObject(factory, test, { servers: servers, active: true });
        service.pluginService = {
            savePluginData: (id, key, value) => {
                test.saved = JSON.parse(JSON.stringify(value));
                service.servers = value;
            }
        };
        return service;
    }

    function init() {
        sent = [];
        saved = null;
        exitCode = 0;
        reply = "64 bytes from 142.250.0.1: icmp_seq=1 ttl=57 time=14.2 ms";
    }

    function test_addUrlGoesFromPendingToOnline() {
        const service = create([]);
        compare(service.addTarget("https://www.google.com", "", 0, 0), "");
        compare(service.results["www.google.com"].status, "pending");
        tryVerify(() => service.results["www.google.com"].status === "online");
        verify(service.results["www.google.com"].last > 0);
        compare(sent[0][sent[0].length - 1], "www.google.com");
        compare(saved, [{ name: "", host: "www.google.com" }]);
    }

    function test_survivesRestart() {
        create([]).addTarget("Google - https://www.google.com", "", 5, 3);
        const again = create(saved);
        compare(again.targets[0].name, "Google");
        compare(again.targets[0].interval, 5);
        compare(again.targets[0].timeout, 3);
        tryVerify(() => again.results["www.google.com"].status === "online");
    }

    function test_errorsAreReported() {
        const service = create([{ name: "G", host: "google.com" }]);
        compare(service.addTarget("not a host", "", 0, 0), "invalid");
        compare(service.addTarget("http://GOOGLE.com/", "", 0, 0), "duplicate");
        compare(service.addTarget("", "", 0, 0), "empty");
        compare(saved, null);
    }

    function test_editAndRemove() {
        const service = create([{ name: "A", host: "1.1.1.1" }, { name: "B", host: "8.8.8.8" }]);
        compare(service.updateTarget(1, "example.com", "C", 2, 1), "");
        compare(service.targets[1].host, "example.com");
        verify(!service.results["8.8.8.8"]);
        compare(service.removeTarget(0), "");
        compare(service.targets.length, 1);
        compare(service.results["1.1.1.1"], undefined);
    }

    function test_timeoutGoesOfflineAndCountsAsLoss() {
        reply = "1 packets transmitted, 0 received, 100% packet loss";
        exitCode = 1;
        const service = create([{ name: "A", host: "10.255.255.1" }]);
        tryVerify(() => service.results["10.255.255.1"].status === "offline");
        compare(service.results["10.255.255.1"].error, "timeout");
        compare(service.results["10.255.255.1"].history, [null]);
    }

    function test_unrelatedSettingsDoNotRestartTimers() {
        const list = [{ name: "A", host: "1.1.1.1" }];
        const service = create(list);
        tryVerify(() => sent.length === 1);
        service.servers = JSON.parse(JSON.stringify(list));
        wait(100);
        compare(sent.length, 1);
    }
}
