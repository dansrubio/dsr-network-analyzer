// Migración, edición y colocación del layout.
import QtQuick
import QtTest
import "../../utils/Helpers.js" as Helpers
import "../../utils/LayoutModel.js" as LayoutModel
import "../../utils/ModuleRegistry.js" as Registry

TestCase {
    name: "Layout"

    function ids(layout, tab) { return LayoutModel.ids(layout, tab).join(","); }

    function test_freshInstall() {
        const layout = LayoutModel.resolve(Helpers.readConfig({}));
        compare(layout.version, 2);
        compare(ids(layout, "summary"), "internet,speed,history,usage");
        compare(ids(layout, "diagnostics"), "ping,traceroute,dnslookup,portcheck,speedtest");
        compare(ids(layout, "alerts"), "alerthistory,outages,sockets");
        for (const module of Registry.MODULES)
            verify(LayoutModel.has(layout, module.id), module.id + " is nowhere");
    }

    function test_migratesV1SwitchesAndOrder() {
        const layout = LayoutModel.resolve(Helpers.readConfig({
            showPing: false, showWifi: false, summaryOrder: ["usage", "speed"]
        }));
        compare(ids(layout, "summary"), "usage,speed,internet,history");
        compare(ids(layout, "network"), "connection,location,hotspot");
        compare(ids(layout, "diagnostics"), "traceroute,dnslookup,portcheck,speedtest");
    }

    function test_sanitizesHandEditedLayout() {
        const layout = LayoutModel.resolve(Helpers.readConfig({ layout: { version: 2, tabs: {
            devices: [{ id: "devices", w: 7, h: -1 }, { id: "devices" }, { id: "ping" }, { id: "gone" }]
        } } }));
        compare(layout.tabs.devices, [{ id: "devices", w: 2, h: 0, col: -1 }]);
        compare(layout.tabs.summary, []);
    }

    function test_addRemoveDoNotMutate() {
        const before = LayoutModel.resolve(Helpers.readConfig({}));
        const text = JSON.stringify(before);
        const added = LayoutModel.addModule(before, "summary", "ping");
        compare(ids(added, "summary"), "internet,speed,history,usage,ping");
        compare(LayoutModel.addModule(added, "summary", "ping"), added);
        compare(LayoutModel.addModule(before, "devices", "ping"), before);
        compare(ids(LayoutModel.removeModule(added, "summary", "speed"), "summary"), "internet,history,usage,ping");
        compare(JSON.stringify(before), text);
    }

    function test_packNeverOverlaps() {
        const items = [{ id: "a", w: 1, col: -1 }, { id: "b", w: 1, col: -1 }, { id: "c", w: 2, col: -1 }, { id: "d", w: 1, col: 1 }];
        const result = LayoutModel.pack(items, { a: 100, b: 50, c: 40, d: 30 }, 210, 10);
        compare(result.slots.a, { x: 0, y: 0, w: 100, h: 100 });
        compare(result.slots.b, { x: 110, y: 0, w: 100, h: 50 });
        compare(result.slots.c, { x: 0, y: 110, w: 210, h: 40 });
        compare(result.slots.d, { x: 110, y: 160, w: 100, h: 30 });
        compare(result.height, 190);
    }

    function test_drop() {
        const items = [{ id: "a", w: 1, col: -1 }, { id: "b", w: 1, col: -1 }, { id: "c", w: 2, col: -1 }];
        const heights = { a: 100, b: 100, c: 100 };
        const top = LayoutModel.dropItems(items, heights, 210, 10, "c", 105, 0);
        compare(top.map(i => i.id).join(), "c,a,b");
        const right = LayoutModel.dropItems(items, heights, 210, 10, "a", 160, 0);
        compare(right.find(i => i.id === "a").col, 1);
    }

    function test_catalog() {
        compare(Registry.catalog("diagnostics", ["ping"], "").map(m => m.id).join(), "traceroute,dnslookup,portcheck,speedtest");
        compare(Registry.catalog("summary", [], "vpn").map(m => m.id).join(), "connection");
        const spanish = term => term === "Data usage" ? "Uso de datos" : term;
        compare(Registry.catalog("usage", [], "uso de", spanish).map(m => m.id).join(), "usage");
    }
}
