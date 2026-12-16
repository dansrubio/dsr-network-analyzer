// Parser de destinos, orden de ping y lectura de su salida.
import QtQuick
import QtTest
import "../../utils/Helpers.js" as Helpers

TestCase {
    name: "PingParsing"

    function test_parseTarget_data() {
        return [
            { tag: "host", input: "google.com", host: "google.com", label: "", family: 0 },
            { tag: "www", input: "www.google.com", host: "www.google.com", label: "", family: 0 },
            { tag: "https", input: "https://www.google.com", host: "www.google.com", label: "", family: 0 },
            { tag: "slash", input: "https://www.google.com/", host: "www.google.com", label: "", family: 0 },
            { tag: "path and port", input: "http://Example.com:8080/a?b=1", host: "example.com", label: "", family: 0 },
            { tag: "label and url", input: "Google - https://www.google.com", host: "www.google.com", label: "Google", family: 0 },
            { tag: "markdown", input: "[www.google.com](https://www.google.com)", host: "www.google.com", label: "", family: 0 },
            { tag: "hyphen host", input: "mi-servidor.lan", host: "mi-servidor.lan", label: "", family: 0 },
            { tag: "host and port", input: "example.com:443", host: "example.com", label: "", family: 0 },
            { tag: "ipv4", input: " 8.8.8.8 ", host: "8.8.8.8", label: "", family: 4 },
            { tag: "ipv6", input: "2606:4700:4700::1111", host: "2606:4700:4700::1111", label: "", family: 6 },
            { tag: "ipv6 bracket", input: "[::1]:80", host: "::1", label: "", family: 6 },
            { tag: "ipv6 url", input: "Casa - https://[2001:db8::2]/x", host: "2001:db8::2", label: "Casa", family: 6 },
            { tag: "link local", input: "fe80::1%wlan0", host: "fe80::1%wlan0", label: "", family: 6 }
        ];
    }
    function test_parseTarget(data) {
        const result = Helpers.parseTarget(data.input);
        verify(result.ok, result.error);
        compare(result.host, data.host);
        compare(result.name, data.label);
        compare(result.family, data.family);
    }

    function test_rejects_data() {
        return ["", "   ", "-c", "a b", "google.com; rm -rf /", "$(id)", "999.1.1.1", "1.2.3",
                "ftp://example.com", "https://", "a..b", "1:2:3", "::::", "Google -"].map(v => ({ tag: "'" + v + "'", input: v }));
    }
    function test_rejects(data) {
        const result = Helpers.parseTarget(data.input);
        verify(!result.ok, "accepted as " + result.host);
        verify(result.error !== "");
    }

    function test_oldSettingsWithUrlAreRepaired() {
        const list = Helpers.normalizeTargets([{ name: "Google", host: "https://www.google.com" },
                                               { name: "", host: "Web - http://example.org/" }], 10);
        compare(list[0].host, "www.google.com");
        compare(list[0].name, "Google");
        compare(list[0].interval, 10);
        compare(list[0].timeout, 2);
        compare(list[1].name, "Web");
        compare(list[1].host, "example.org");
    }

    function test_command() {
        const v4 = Helpers.pingCommand("google.com", 3, 0);
        compare(v4.slice(v4.indexOf("ping") + 1).join(" "), "-n -c 1 -W 3 google.com");
        const v6 = Helpers.pingCommand("::1", undefined, 6);
        compare(v6.slice(v6.indexOf("ping") + 1).join(" "), "-6 -n -c 1 -W 2 ::1");
    }

    function test_outcome_data() {
        return [
            { tag: "iputils", out: "64 bytes from 1.1.1.1: icmp_seq=1 ttl=57 time=12.3 ms", code: 0, ms: 12.3, error: "" },
            { tag: "iputils sub-ms", out: "64 bytes from x: icmp_seq=1 ttl=64 time<1 ms", code: 0, ms: 1, error: "" },
            { tag: "busybox", out: "64 bytes from 1.1.1.1: seq=0 ttl=57 time=9.123 ms", code: 0, ms: 9.123, error: "" },
            { tag: "ping6", out: "64 bytes from ::1: icmp_seq=1 ttl=64 time=0.045 ms", code: 0, ms: 0.045, error: "" },
            { tag: "timeout", out: "1 packets transmitted, 0 received, 100% packet loss", code: 1, ms: -1, error: "timeout" },
            { tag: "unreachable", out: "From 10.0.0.1 icmp_seq=1 Destination Host Unreachable", code: 1, ms: -1, error: "unreachable" },
            { tag: "no network", out: "ping: connect: Network is unreachable", code: 2, ms: -1, error: "unreachable" },
            { tag: "dns iputils", out: "ping: nope.invalid: Name or service not known", code: 2, ms: -1, error: "dns" },
            { tag: "dns busybox", out: "ping: bad address 'nope.invalid'", code: 1, ms: -1, error: "dns" },
            { tag: "missing", out: "sh: exec: ping: not found", code: 127, ms: -1, error: "tool" },
            { tag: "killed", out: "", code: 124, ms: -1, error: "timeout" }
        ];
    }
    function test_outcome(data) {
        const result = Helpers.pingOutcome(data.out, data.code);
        compare(result.ms, data.ms);
        compare(result.error, data.error);
    }

    function test_stats() {
        const stats = Helpers.pingStats([10, null, 30, 20]);
        compare(stats.min, 10);
        compare(stats.max, 30);
        compare(stats.avg, 20);
        compare(stats.jitter, 15);
        compare(stats.loss, 25);
        compare(Helpers.pingStats([null]).loss, 100);
        compare(Helpers.pingStats([]), null);
    }
}
