// Vecinos IPv6 y caché de DNS inverso con TTL del escaneo de dispositivos.
import QtQuick
import QtTest
import "../../modules/services"
import "../../utils/Helpers.js" as Helpers

TestCase {
    id: test
    name: "Devices"
    when: windowShown

    property var sent: []
    property real clock: 0
    readonly property string v6: '[{"dst":"2001:db8::5","lladdr":"AA:BB:CC:00:00:01","state":["REACHABLE"]},' +
        '{"dst":"fe80::1","lladdr":"aa:bb:cc:00:00:01","state":["STALE"]},' +
        '{"dst":"fe80::9","lladdr":"aa:bb:cc:00:00:09","state":["FAILED"]},{"dst":"fe80::7","state":["FAILED"]}]'

    Component {
        id: factory
        DeviceScannerService {
            runner: (id, command, callback) => {
                test.sent.push(command);
                callback(command.indexOf("-6") >= 0 ? test.v6 : "192.168.1.5\tnas.lan\n", 0);
            }
            now: () => test.clock
        }
    }

    function init() { sent = []; clock = 0; }

    function test_parseNeighbors6() {
        const list = Helpers.parseNeighbors6(v6);
        compare(list.length, 2);
        compare(list[0].ip, "2001:db8::5");
    }

    function test_attachIPv6_globalFirst() {
        const out = Helpers.attachIPv6([{ ip: "192.168.1.5", mac: "aa:bb:cc:00:00:01" }, { ip: "192.168.1.6", mac: "aa:bb:cc:00:00:02" }],
                                       Helpers.parseNeighbors6(v6));
        compare(out[0].ip6, ["2001:db8::5", "fe80::1"]);
        compare(out[1].ip6.length, 0);
    }

    function test_resolveAddsNameAndIpv6() {
        const s = createTemporaryObject(factory, test);
        s._resolveNames([{ ip: "192.168.1.5", mac: "AA:BB:CC:00:00:01" }]);
        compare(s.devices[0].host, "nas.lan");
        compare(s.devices[0].ip6[0], "2001:db8::5");
    }

    function test_dnsCacheHonorsTtl() {
        const s = createTemporaryObject(factory, test);
        const dev = [{ ip: "192.168.1.5", mac: "AA:BB:CC:00:00:01" }];
        const lookups = () => sent.filter(c => c[0] === "getent").length;
        s._resolveNames(dev);
        s._resolveNames(dev);
        compare(lookups(), 1);
        clock = s.dnsTtlMs + 1;
        s._resolveNames(dev);
        compare(lookups(), 2);
    }

    function test_adaptiveBackoff() {
        const s = createTemporaryObject(factory, test);
        const dev = [{ ip: "192.168.1.5", mac: "AA:BB:CC:00:00:01" }];
        s._publish(dev);
        compare(s.backoff, 1);
        for (let i = 0; i < 3; i++) s._publish(dev);
        compare(s.backoff, 2);
        for (let i = 0; i < 20; i++) s._publish(dev);
        compare(s.backoff, 4);
        s._publish([]);   // un cambio vuelve al ritmo normal
        compare(s.backoff, 1);
        s.adaptive = false;
        for (let i = 0; i < 9; i++) s._publish([]);
        compare(s.backoff, 1);
    }
}
