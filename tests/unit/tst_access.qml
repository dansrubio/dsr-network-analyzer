// Accesibilidad: nombres y teclado en lo que no es un widget de Dux.
import QtQuick
import QtTest
import "../../ui/components"

TestCase {
    id: test
    name: "Accessibility"
    when: windowShown
    width: 400
    height: 400
    visible: true

    property var picked: []

    Component {
        id: chart
        BarChart { width: 300; values: [{ label: "Mon", rx: 2048, tx: 1024 }, { label: "Tue", rx: 10, tx: 10 }] }
    }
    Component {
        id: row
        DeviceRow {
            width: 380
            device: ({ ip: "192.168.1.5", ip6: ["2001:db8::5"], mac: "aa:bb:cc:00:00:01", vendor: "Acme", host: "nas", privateMac: false })
            onCopyRequested: text => test.picked.push(text)
        }
    }

    function init() { picked = []; }

    // Recorre el árbol buscando los elementos con ese rol accesible
    function buttons(item, found) {
        found = found || [];
        if (item.Accessible && item.Accessible.role === Accessible.Button && item.Accessible.name)
            found.push(item);
        for (let i = 0; i < item.children.length; i++)
            buttons(item.children[i], found);
        return found;
    }

    function test_barsHaveNamesAndKeyboard() {
        const c = createTemporaryObject(chart, test);
        const bars = buttons(c);
        compare(bars.length, 2);
        verify(bars[0].Accessible.name.indexOf("Mon") === 0, bars[0].Accessible.name);
        bars[1].forceActiveFocus();
        keyClick(Qt.Key_Return);
        compare(c.selected, 1);
        bars[0].forceActiveFocus();
        keyClick(Qt.Key_Space);
        compare(c.selected, 0);
    }

    function test_ipLinksCopyWithKeyboard() {
        const r = createTemporaryObject(row, test);
        const links = buttons(r).filter(b => b.Accessible.name.indexOf("Copy IP") === 0);
        compare(links.length, 2);
        verify(links[0].Accessible.name.indexOf("192.168.1.5") > 0);
        links[0].forceActiveFocus();
        keyClick(Qt.Key_Return);
        links[1].forceActiveFocus();
        keyClick(Qt.Key_Space);
        compare(picked, ["192.168.1.5", "2001:db8::5"]);
    }
}
