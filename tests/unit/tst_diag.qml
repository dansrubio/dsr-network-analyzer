// Traceroute, DNS lookup y port check: parseo de entradas y salidas, y el servicio.
import QtQuick
import QtTest
import "../../modules/services"
import "../../utils/DiagTools.js" as Diag

TestCase {
    id: test
    name: "Diagnostics"
    when: windowShown

    property string reply: ""
    property int exitCode: 0
    property var sent: []

    Component {
        id: factory
        DiagnosticsService {
            runner: (command, callback) => { test.sent.push(command); Qt.callLater(callback, test.reply, test.exitCode); }
        }
    }

    function init() { sent = []; reply = ""; exitCode = 0; }

    function test_portInput_data() {
        return [
            { tag: "colon", input: "example.com:443", host: "example.com", port: 443 },
            { tag: "space", input: "example.com 22", host: "example.com", port: 22 },
            { tag: "https", input: "https://www.google.com/", host: "www.google.com", port: 443 },
            { tag: "http", input: "http://example.org", host: "example.org", port: 80 },
            { tag: "url port", input: "http://example.org:8080/x", host: "example.org", port: 8080 },
            { tag: "ipv6", input: "[::1]:80", host: "::1", port: 80 }
        ];
    }
    function test_portInput(data) {
        const r = Diag.parseInput("port", data.input);
        verify(r.ok, r.error);
        compare(r.host, data.host);
        compare(r.port, data.port);
    }

    function test_badInput() {
        compare(Diag.parseInput("port", "example.com").error, "port");
        compare(Diag.parseInput("port", "example.com:99999").error, "port");
        compare(Diag.parseInput("port", "").error, "empty");
        compare(Diag.parseInput("dns", "a b;c").error, "invalid");
        compare(Diag.parseInput("trace", "ftp://x.com").error, "scheme");
    }

    function test_parseDns() {
        const rows = Diag.parseDns("93.184.216.34  STREAM example.com\n93.184.216.34  DGRAM\n2606:2800:220:1::1 STREAM\n");
        compare(rows.length, 2);
        compare(rows[1].family, 6);
    }

    function test_parseTrace() {
        const rows = Diag.parseTrace("traceroute to 1.1.1.1\n 1  192.168.1.1  1.2 ms\n 2  *\n 3  1.1.1.1  9.8 ms\n");
        compare(rows.length, 3);
        compare(rows[1].address, "");
        compare(rows[2].ms, 9.8);
    }

    function test_parsePort() {
        compare(Diag.parsePort("", 0).state, "open");
        compare(Diag.parsePort("nc: connect to x port 1 (tcp) failed: Connection refused", 1).detail, "refused");
        compare(Diag.parsePort("", 1).detail, "timeout");
        compare(Diag.parsePort("nc: bad address 'x'", 1).detail, "dns");
    }

    function test_commandKeepsHostAsArgument() {
        const c = Diag.command("port", "example.com", 443, 3);
        compare(c.slice(-3), ["example.com", "443", "3"]);
        verify(c[c.indexOf("-c") + 1].indexOf("example.com") < 0);
    }

    function test_serviceRunsAndKeepsResult() {
        reply = "93.184.216.34  STREAM example.com";
        const service = createTemporaryObject(factory, test);
        compare(service.run("dns", "https://example.com"), "");
        compare(service.results.dns.state, "running");
        tryVerify(() => service.results.dns.state === "done");
        compare(service.results.dns.rows[0].address, "93.184.216.34");
        compare(sent[0][sent[0].length - 1], "example.com");
        compare(service.run("dns", "bad host"), "invalid");
    }

    function test_serviceReportsClosedPort() {
        exitCode = 1;
        const service = createTemporaryObject(factory, test);
        service.run("port", "example.com:81");
        tryVerify(() => service.results.port.state === "done");
        compare(service.results.port.rows[0].state, "closed");
    }
}
