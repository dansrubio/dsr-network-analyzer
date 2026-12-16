/*
 * File: ModuleRegistry.js
 *
 * Description:
 * Central list of the dashboard tabs and modules.
 *
 * Responsibilities:
 * - Declare each module: title, category, component, default size.
 * - Declare which categories each tab accepts.
 * - Filter the catalog.
 *
 * To add a module: an entry here and its Component in ui/grid/ModuleFactory.qml.
 *
 * Dependencies:
 * - None. Titles are English texts, translated by the views.
 */

var CATEGORIES = {
    network: "Network",
    diagnostics: "Diagnostics",
    devices: "Devices",
    usage: "Consumption",
    security: "Security and privacy",
    system: "System"
};

var TABS = [
    { key: "summary", title: "Summary", icon: "dashboard",
      categories: ["network", "diagnostics", "devices", "usage", "security", "system"] },
    { key: "network", title: "Network", icon: "lan", categories: ["network", "security"] },
    { key: "diagnostics", title: "Diagnostics", icon: "troubleshoot", categories: ["diagnostics"] },
    { key: "devices", title: "Devices", icon: "devices", categories: ["devices"] },
    { key: "usage", title: "Usage", icon: "monitoring", categories: ["usage"] },
    { key: "alerts", title: "Alerts", icon: "notifications", categories: ["system", "security"] }
];

// defaultSize: w = columnas (1-2), h = filas fijas (1-2) o 0 = alto del contenido
// legacySetting: interruptor de la configuración v1 (los módulos nuevos no lo tienen)
var MODULES = [
    { id: "internet", title: "Internet status", category: "network", icon: "public", component: "InternetModule",
      description: "Where the connection fails: router, Internet or DNS.", defaultSize: { w: 1, h: 0 }, configurable: false, legacySetting: "showInternet" },
    { id: "speed", title: "Network Speed", category: "network", icon: "speed", component: "SpeedModule",
      description: "Current download and upload speed.", defaultSize: { w: 1, h: 0 }, configurable: false, legacySetting: "showSpeed" },
    { id: "history", title: "History", category: "network", icon: "show_chart", component: "HistoryModule",
      description: "Chart of recent speeds and the peak.", defaultSize: { w: 2, h: 0 }, configurable: false, legacySetting: "showHistory" },
    { id: "wifi", title: "Wi-Fi", category: "network", icon: "wifi", component: "WifiModule",
      description: "Signal, details and QR code to share the network.", defaultSize: { w: 1, h: 0 }, configurable: false, legacySetting: "showWifi" },
    { id: "hotspot", title: "Hotspot", category: "network", icon: "wifi_tethering", component: "HotspotModule",
      description: "Create and stop a Wi-Fi hotspot.", defaultSize: { w: 1, h: 0 }, configurable: false, legacySetting: "showHotspot" },
    { id: "connection", title: "Connection", category: "security", icon: "vpn_lock", component: "ConnectionModule",
      description: "VPN, local IP, public IP and provider.", defaultSize: { w: 1, h: 0 }, configurable: false, legacySetting: "showConnection" },
    { id: "location", title: "Location", category: "security", icon: "location_on", component: "LocationModule",
      description: "Real location and the one seen from your IP.", defaultSize: { w: 1, h: 0 }, configurable: false, legacySetting: "showLocation" },
    { id: "ping", title: "Ping", category: "diagnostics", icon: "network_ping", component: "PingModule",
      description: "Latency, jitter and loss to your targets.", defaultSize: { w: 2, h: 0 }, configurable: true, legacySetting: "showPing" },
    { id: "traceroute", title: "Traceroute", category: "diagnostics", icon: "route", component: "TraceModule",
      description: "Hops from here to a host and the delay at each one.", defaultSize: { w: 1, h: 0 }, configurable: false },
    { id: "dnslookup", title: "DNS lookup", category: "diagnostics", icon: "dns", component: "DnsModule",
      description: "IPv4 and IPv6 addresses of a name.", defaultSize: { w: 1, h: 0 }, configurable: false },
    { id: "portcheck", title: "Port check", category: "diagnostics", icon: "lan", component: "PortModule",
      description: "Whether a TCP port answers.", defaultSize: { w: 1, h: 0 }, configurable: false },
    { id: "speedtest", title: "Speed test", category: "diagnostics", icon: "rocket_launch", component: "SpeedTestModule",
      description: "Download and upload test on demand.", defaultSize: { w: 2, h: 0 }, configurable: false, legacySetting: "showSpeedTest" },
    { id: "devices", title: "Connected Devices", category: "devices", icon: "devices", component: "DevicesModule",
      description: "Devices on your local network.", defaultSize: { w: 2, h: 0 }, configurable: false, legacySetting: "showDevices" },
    { id: "usage", title: "Data usage", category: "usage", icon: "data_usage", component: "UsageModule",
      description: "Data used today and in the billing period.", defaultSize: { w: 1, h: 0 }, configurable: false, legacySetting: "showUsage" },
    { id: "consumption", title: "Consumption history", category: "usage", icon: "bar_chart", component: "ConsumptionModule",
      description: "Data per day or per month.", defaultSize: { w: 2, h: 0 }, configurable: false, legacySetting: "showConsumption" },
    { id: "processes", title: "Top processes", category: "usage", icon: "apps", component: "ProcessesModule",
      description: "Programs using the most bandwidth.", defaultSize: { w: 2, h: 0 }, configurable: false, legacySetting: "showProcesses" },
    { id: "sockets", title: "Ports and protocols", category: "security", icon: "security", component: "SocketsModule",
      description: "Listening ports, UDP/QUIC and connections by protocol.", defaultSize: { w: 2, h: 0 }, configurable: false },
    { id: "alerthistory", title: "Alert history", category: "system", icon: "notifications", component: "AlertHistoryModule",
      description: "Every alert that was sent, newest first.", defaultSize: { w: 2, h: 0 }, configurable: false },
    { id: "outages", title: "Outage log", category: "system", icon: "history", component: "OutagesModule",
      description: "When the Internet was down and for how long.", defaultSize: { w: 2, h: 0 }, configurable: false, legacySetting: "showOutages" }
];

function find(id) {
    return MODULES.find(m => m.id === id) || null;
}

function tab(key) {
    return TABS.find(t => t.key === key) || null;
}

function accepts(tabKey, id) {
    const target = tab(tabKey);
    const module = find(id);
    return target !== null && module !== null && target.categories.indexOf(module.category) >= 0;
}

// Módulos que se pueden añadir a la pestaña, filtrados por texto.
// `translate` permite buscar en el idioma que ve el usuario.
function catalog(tabKey, present, query, translate) {
    const text = translate || (t => t);
    const wanted = (query || "").trim().toLowerCase();
    return MODULES.filter(m => accepts(tabKey, m.id) && present.indexOf(m.id) < 0
        && (!wanted || (text(m.title) + " " + text(m.description) + " " + text(CATEGORIES[m.category])).toLowerCase().indexOf(wanted) >= 0));
}
