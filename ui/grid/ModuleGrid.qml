/*
 * File: ModuleGrid.qml
 *
 * Description:
 * Two column dashboard of ModuleCard items with drag and drop, resizing
 * and a placeholder that shows where the card will land.
 *
 * API:
 * - items: [{ id, w, h, col }] of the current tab (see CONFIG_SCHEMA.md)
 * - componentFor: function(id) → Component whose root is a ModuleCard
 * - edited(items): the user changed order, size or visibility
 *
 * The shell has its own DEditableGrid, but it needs internal layout code
 * that plugins cannot import, so placement lives in LayoutModel.js.
 *
 * Dependencies:
 * - utils/LayoutModel.js, utils/ModuleRegistry.js
 */

import QtQuick
import qs.Common

import "../../utils/LayoutModel.js" as LayoutModel
import "../../utils/ModuleRegistry.js" as Registry

Item {
    id: root

    property var items: []
    property var componentFor: id => null
    property bool editMode: false
    property real gap: Theme.spacingM
    readonly property bool interacting: _activeId !== ""

    signal edited(var items)

    property var _heights: ({})
    property bool _dragging: false     // arrastre (true) o redimensionado
    property string _activeId: ""      // tarjeta que se arrastra o redimensiona
    property var _preview: null        // orden y tamaños mientras dura el gesto
    property point _press
    property rect _origin
    property point _drag

    readonly property var shownItems: _preview || items
    readonly property var placement: LayoutModel.pack(shownItems, _heights, width, gap)

    implicitHeight: placement.height

    function _find(id) {
        return shownItems.find(item => item.id === id) || null;
    }

    // Se aplican en la vuelta siguiente del bucle de eventos: un texto que
    // ajusta líneas cambia de alto mientras aún se calcula la colocación
    property var _measured: ({})

    function _setHeight(id, value) {
        _measured[id] = value;
        Qt.callLater(_applyHeights);
    }

    function _applyHeights() {
        if (Object.keys(_measured).some(id => _heights[id] !== _measured[id]))
            _heights = Object.assign({}, _heights, _measured);
    }

    // Se ajusta el modelo en vez de sustituirlo: así las tarjetas conservan su
    // estado (formulario abierto, dispositivo desplegado) al guardar el layout
    function _sync() {
        _cancel();
        const ids = items.map(item => item.id);
        for (let i = cards.count - 1; i >= 0; i--) {
            if (ids.indexOf(cards.get(i).moduleId) < 0)
                cards.remove(i);
        }
        ids.forEach((id, position) => {
            for (let i = position; i < cards.count; i++) {
                if (cards.get(i).moduleId === id) {
                    if (i !== position)
                        cards.move(i, position, 1);
                    return;
                }
            }
            cards.insert(position, { moduleId: id });
        });
    }

    function _begin(id, scenePoint) {
        const slot = placement.slots[id];
        if (!editMode || !slot) return;
        _press = mapFromItem(null, scenePoint.x, scenePoint.y);
        _origin = Qt.rect(slot.x, slot.y, slot.w, slot.h);
        _drag = Qt.point(slot.x, slot.y);
        _preview = items;
        _activeId = id;
    }

    function _dragTo(scenePoint) {
        if (!interacting) return;
        const point = mapFromItem(null, scenePoint.x, scenePoint.y);
        _drag = Qt.point(_origin.x + point.x - _press.x, _origin.y + point.y - _press.y);
        _preview = LayoutModel.dropItems(items, _heights, width, gap, _activeId, _drag.x + _origin.width / 2, _drag.y);
    }

    function _resizeTo(scenePoint) {
        if (!interacting) return;
        const point = mapFromItem(null, scenePoint.x, scenePoint.y);
        const dx = point.x - _press.x;
        const dy = point.y - _press.y;
        const changes = { w: _origin.width + dx > width * 0.75 ? 2 : 1 };
        // Un arrastre pequeño en vertical no debe fijar la altura
        if (Math.abs(dy) > 40)
            changes.h = Math.max(1, Math.min(2, Math.round((_origin.height + dy) / LayoutModel.ROW_HEIGHT)));
        _preview = LayoutModel.updateItem(items, _activeId, changes);
    }

    function _finish(commit) {
        const next = _preview;
        const changed = commit && next !== null && JSON.stringify(next) !== JSON.stringify(items);
        _cancel();
        if (changed)
            edited(next);
    }

    function _cancel() {
        _activeId = "";
        _preview = null;
    }

    onItemsChanged: _sync()
    onEditModeChanged: _cancel()
    Component.onCompleted: _sync()

    ListModel {
        id: cards
    }

    // Hueco donde caerá la tarjeta
    Rectangle {
        readonly property var slot: root.placement.slots[root._activeId] || null

        visible: slot !== null
        x: slot ? slot.x : 0
        y: slot ? slot.y : 0
        width: slot ? slot.w : 0
        height: slot ? slot.h : 0
        radius: Theme.cornerRadius
        color: "transparent"
        border.width: 2
        border.color: Theme.primary
        opacity: 0.6
    }

    Repeater {
        model: cards

        Loader {
            id: cell

            required property string moduleId
            readonly property var entry: root._find(moduleId)
            readonly property var slot: root.placement.slots[moduleId] || null
            readonly property var info: Registry.find(moduleId)
            readonly property bool gesturing: root._activeId === moduleId
            // Al redimensionar la tarjeta sigue al hueco; al arrastrar, al puntero
            readonly property bool floating: gesturing && root._preview !== null && entry !== null && root._dragging

            x: floating ? root._drag.x : (slot ? slot.x : 0)
            y: floating ? root._drag.y : (slot ? slot.y : 0)
            z: gesturing ? 2 : 0
            // El ancho solo depende del número de columnas, no de la colocación
            width: entry && entry.w === 1 ? (root.width - root.gap) / 2 : root.width
            opacity: floating ? 0.85 : 1
            sourceComponent: root.componentFor(moduleId)

            onHeightChanged: root._setHeight(moduleId, height)

            Behavior on x {
                enabled: !cell.gesturing
                NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
            }
            Behavior on y {
                enabled: !cell.gesturing
                NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
            }

            Binding { target: cell.item; property: "managed"; value: true; when: cell.item !== null }
            Binding { target: cell.item; property: "editMode"; value: root.editMode; when: cell.item !== null }
            Binding { target: cell.item; property: "lifted"; value: cell.gesturing; when: cell.item !== null }
            Binding { target: cell.item; property: "configurable"; value: cell.info.configurable; when: cell.item !== null }
            Binding { target: cell.item; property: "span"; value: cell.entry ? cell.entry.w : 2; when: cell.item !== null }
            Binding { target: cell.item; property: "rows"; value: cell.entry ? cell.entry.h : 0; when: cell.item !== null }
            Binding {
                target: cell.item
                property: "fixedHeight"
                value: cell.entry && cell.entry.h > 0 ? cell.entry.h * LayoutModel.ROW_HEIGHT + (cell.entry.h - 1) * root.gap : 0
                when: cell.item !== null
            }

            Connections {
                target: cell.item
                function onMoveRequested(step) { root.edited(LayoutModel.moveItem(root.items, cell.moduleId, step)); }
                function onSizeRequested(changes) { root.edited(LayoutModel.updateItem(root.items, cell.moduleId, changes)); }
                function onHideRequested() { root.edited(root.items.filter(item => item.id !== cell.moduleId)); }
                function onDragStarted(scenePoint) { root._dragging = true; root._begin(cell.moduleId, scenePoint); }
                function onDragMoved(scenePoint) { root._dragTo(scenePoint); }
                function onDragFinished(commit) { root._finish(commit); }
                function onResizeStarted(scenePoint) { root._dragging = false; root._begin(cell.moduleId, scenePoint); }
                function onResizeMoved(scenePoint) { root._resizeTo(scenePoint); }
                function onResizeFinished(commit) { root._finish(commit); }
            }
        }
    }
}
