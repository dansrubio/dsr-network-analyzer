// Puertos en escucha, UDP/QUIC y resumen por protocolo.
import QtQuick
import QtTest
import "../../modules/services"
import "../../utils/Helpers.js" as Helpers

TestCase {
    id: test
    name: "Sockets"
    when: windowShown

    readonly property string ssOut:
        'tcp LISTEN 0 128 127.0.0.1:631 0.0.0.0:* users:(("cupsd",pid=1,fd=7))\n' +
        'tcp LISTEN 0 128 0.0.0.0:22 0.0.0.0:* users:(("sshd",pid=2,fd=3))\n' +
        'udp UNCONN 0 0 0.0.0.0:5353 0.0.0.0:* users:(("avahi",pid=3,fd=12))\n' +
        'tcp ESTAB 0 0 192.168.1.4:50000 140.82.1.1:443 users:(("firefox",pid=4,fd=9))\n' +
        'tcp ESTAB 0 0 192.168.1.4:50001 140.82.1.2:443 users:(("firefox",pid=4,fd=10))\n' +
        'udp ESTAB 0 0 192.168.1.4:40000 142.250.1.1:443 users:(("firefox",pid=4,fd=11))\n' +
        'udp ESTAB 0 0 192.168.1.4:40001 192.168.1.1:53 users:(("systemd-resolve",pid=5,fd=2))\n' +
        'tcp ESTAB 0 0 127.0.0.1:50002 127.0.0.1:631\n' +
        'garbage line\n'

    function test_parse() {
        const r = Helpers.parseSockets(ssOut);
        compare(r.listening.length, 3);
        compare(r.listening[0].local, true);
        compare(r.listening[1].local, false);
        compare(r.listening[1].name, "sshd");
        compare(r.listening[2].proto, "udp");
        compare(r.connections.length, 4);   // loopback excluded
    }

    function test_summary() {
        const s = Helpers.protocolSummary(Helpers.parseSockets(ssOut).connections);
        compare(s[0].label, "HTTPS");
        compare(s[0].count, 2);
        verify(s.some(x => x.label === "QUIC" && x.count === 1));
        verify(s.some(x => x.label === "DNS"));
    }

    function test_serviceSamplesWhileWatched() {
        const s = createTemporaryObject(factory, test);
        s.sample();
        verify(s.ready);
        compare(s.listening.length, 3);
        s.watchers = 1;
        s.watchers = 0;
        verify(!s.ready);
        compare(s.listening.length, 0);
    }

    Component {
        id: factory
        SocketsService { runner: (id, command, callback) => callback(test.ssOut, 0) }
    }
}
