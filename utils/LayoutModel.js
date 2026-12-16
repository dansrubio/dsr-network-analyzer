/*
 * File: LayoutModel.js
 *
 * Description:
 * Pure logic of the dashboard layout: schema, migration, edits and
 * placement of the cards in two columns. See CONFIG_SCHEMA.md.
 *
 * Responsibilities:
 * - Build a valid layout from saved data or from the v1 settings.
 * - Return a new layout for every edit (never mutates the input).
 * - Compute the position of each card and where a dragged card lands.
 *
 * Dependencies:
 * - utils/ModuleRegistry.js, utils/Helpers.js
 */

.import "ModuleRegistry.js" as Registry
.import "Helpers.js" as Helpers

var VERSION = 2;
var ROW_HEIGHT = 180;   // alto de una fila fija, en píxeles

function _item(id, changes) {
    const size = Registry.find(id).defaultSize;
    return Object.assign({ id: id, w: size.w, h: size.h, col: -1 }, changes);
}

// Configuración v1 (interruptores y órdenes) → layout v2.
// Con los valores por defecto produce también el layout de una instalación nueva.
function migrate(config) {
    const d = Helpers.DEFAULTS;
    const enabled = id => !Registry.find(id).legacySetting || config[Registry.find(id).legacySetting] !== false;
    const ordered = key => Helpers.orderedKeys(config[key], d[key]);
    const tabs = {
        summary: ordered("summaryOrder").filter(id => id !== "speedtest"),
        network: ordered("networkOrder"),
        diagnostics: ["ping", "traceroute", "dnslookup", "portcheck", "speedtest"],
        devices: ["devices"],
        usage: ordered("activityOrder").filter(id => id !== "outages"),
        alerts: ["alerthistory", "outages", "sockets"]
    };
    const layout = { version: VERSION, tabs: {} };
    for (const tab of Registry.TABS)
        layout.tabs[tab.key] = tabs[tab.key].filter(enabled).map(id => _item(id));
    return layout;
}

// Descarta lo que no se entienda: la configuración puede estar editada a mano
function sanitize(layout) {
    const clean = { version: VERSION, tabs: {} };
    for (const tab of Registry.TABS) {
        const seen = [];
        clean.tabs[tab.key] = [];
        for (const item of (layout.tabs[tab.key] || [])) {
            if (!item || !Registry.accepts(tab.key, item.id) || seen.indexOf(item.id) >= 0) continue;
            seen.push(item.id);
            clean.tabs[tab.key].push({
                id: item.id,
                w: item.w === 1 ? 1 : 2,
                h: item.h === 1 || item.h === 2 ? item.h : 0,
                col: item.col === 0 || item.col === 1 ? item.col : -1
            });
        }
    }
    return clean;
}

function resolve(config) {
    const saved = config.layout;
    return saved && saved.version === VERSION && saved.tabs ? sanitize(saved) : migrate(config);
}

function ids(layout, tabKey) {
    return (layout.tabs[tabKey] || []).map(item => item.id);
}

function has(layout, id) {
    return Object.keys(layout.tabs).some(key => ids(layout, key).indexOf(id) >= 0);
}

function setItems(layout, tabKey, items) {
    return { version: VERSION, tabs: Object.assign({}, layout.tabs, { [tabKey]: items }) };
}

function addModule(layout, tabKey, id) {
    if (!Registry.accepts(tabKey, id) || ids(layout, tabKey).indexOf(id) >= 0) return layout;
    return setItems(layout, tabKey, layout.tabs[tabKey].concat([_item(id)]));
}

function removeModule(layout, tabKey, id) {
    return setItems(layout, tabKey, layout.tabs[tabKey].filter(item => item.id !== id));
}

function updateItem(items, id, changes) {
    return items.map(item => item.id === id ? Object.assign({}, item, changes) : item);
}

// Subir o bajar desde el menú (alternativa al arrastre, usable con teclado)
function moveItem(items, id, step) {
    const from = items.findIndex(item => item.id === id);
    const to = from + step;
    if (from < 0 || to < 0 || to >= items.length) return items;
    const next = items.slice();
    next.splice(to, 0, next.splice(from, 1)[0]);
    return updateItem(next, id, { col: -1 });
}

// Cada tarjeta va donde quede más arriba, salvo que tenga columna fija.
// heights: { id: píxeles } → { slots: { id: {x, y, w, h} }, height }
function pack(items, heights, width, gap) {
    const column = (width - gap) / 2;
    const bottom = [0, 0];
    const slots = {};
    for (const item of items) {
        const h = heights[item.id] || 0;
        if (item.w === 2) {
            const y = Math.max(bottom[0], bottom[1]);
            slots[item.id] = { x: 0, y: y, w: width, h: h };
            bottom[0] = bottom[1] = y + h + gap;
        } else {
            const col = item.col >= 0 ? item.col : (bottom[0] <= bottom[1] ? 0 : 1);
            slots[item.id] = { x: col * (column + gap), y: bottom[col], w: column, h: h };
            bottom[col] += h + gap;
        }
    }
    return { slots: slots, height: Math.max(0, Math.max(bottom[0], bottom[1]) - gap) };
}

// Orden resultante de soltar la tarjeta `id` con su centro en `centerX` y su borde en `top`:
// se prueba cada posición y gana la que la deja más cerca.
function dropItems(items, heights, width, gap, id, centerX, top) {
    const moved = items.find(item => item.id === id);
    if (!moved) return items;
    const others = items.filter(item => item.id !== id);
    const placed = Object.assign({}, moved, { col: moved.w === 2 ? -1 : (centerX < width / 2 ? 0 : 1) });
    let best = items;
    let distance = Infinity;
    for (let i = 0; i <= others.length; i++) {
        const trial = others.slice(0, i).concat([placed], others.slice(i));
        const gapToPointer = Math.abs(pack(trial, heights, width, gap).slots[id].y - top);
        if (gapToPointer < distance) {
            distance = gapToPointer;
            best = trial;
        }
    }
    return best;
}
