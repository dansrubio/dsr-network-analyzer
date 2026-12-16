// Gestos reales de ratón sobre ModuleGrid y ModuleCard.
import QtQuick
import QtTest
import "../../ui/grid"
import "../../ui/components"

TestCase {
    id: test
    name: "ModuleGrid"
    when: windowShown
    width: 410
    height: 700
    visible: true

    property var edits: []

    Component {
        id: card
        ModuleCard {
            property int created: 0
            title: "Card"
            Rectangle { width: parent.width; height: 60 }
        }
    }
    Component {
        id: factory
        ModuleGrid {
            width: 410
            gap: 10
            editMode: true
            componentFor: id => card
            items: [{ id: "internet", w: 1, h: 0, col: -1 }, { id: "speed", w: 1, h: 0, col: -1 }, { id: "history", w: 2, h: 0, col: -1 }]
            onEdited: next => { test.edits.push(next); items = next; }
        }
    }

    function cardAt(grid, id) {
        for (let i = 0; i < grid.children.length; i++) {
            if (grid.children[i].moduleId === id)
                return grid.children[i].item;
        }
        return null;
    }

    function create() {
        edits = [];
        const grid = createTemporaryObject(factory, test);
        tryVerify(() => cardAt(grid, "history") !== null && grid.placement.slots.history.y > 0);
        wait(200);
        return grid;
    }

    function test_dragToTop() {
        const grid = create();
        const source = cardAt(grid, "history");
        const y = source.parent.y;
        mousePress(source, 100, 20);
        mouseMove(source, 100, -y / 2);
        mouseMove(source, 100, 20 - (source.parent.y));
        verify(grid.interacting);
        mouseRelease(source, 100, 20 - (source.parent.y));
        compare(edits.length, 1);
        compare(edits[0][0].id, "history");
        verify(!grid.interacting);
    }

    function test_resizeWithCorner() {
        const grid = create();
        const source = cardAt(grid, "internet");
        const x = source.width - 6, y = source.height - 6;
        mousePress(source, x, y);
        mouseMove(source, x + 100, y);
        mouseMove(source, x + 200, y);
        mouseRelease(source, x + 200, y);
        compare(edits.length, 1);
        compare(edits[0][0].w, 2);
        compare(edits[0][0].h, 0);
    }

    function test_noGesturesOutsideEditMode() {
        const grid = create();
        grid.editMode = false;
        const source = cardAt(grid, "history");
        mouseDrag(source, 100, 20, 0, -100);
        compare(edits.length, 0);
    }

    function test_menuActionsKeepTheOtherCards() {
        const grid = create();
        const kept = cardAt(grid, "speed");
        kept.created = 7;
        cardAt(grid, "internet").hideRequested();
        compare(edits[0].map(i => i.id).join(), "speed,history");
        compare(cardAt(grid, "speed").created, 7);
        cardAt(grid, "history").moveRequested(-1);
        compare(edits[1].map(i => i.id).join(), "history,speed");
        cardAt(grid, "speed").sizeRequested({ h: 2 });
        tryCompare(cardAt(grid, "speed"), "height", 2 * 180 + 10);
        compare(cardAt(grid, "speed").created, 7);
    }
}
