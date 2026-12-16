<!--
File: README.md

Description:
Project documentation, installation instructions,
configuration details, and usage examples.
-->

# DSR Network Analyzer — Dux Shell Plugin

A bar widget for Dux Modular Shell (DMS) that displays **real-time download and upload speeds** in the bar and, on click, opens a popout with your **local IP address** and a **list of all devices connected to your local network**.

**Repository:** <https://github.com/dansrubio/dsr-network-analyzer>
**Author:** [dansrubio](https://github.com/dansrubio)

---

## Features

- Modular dashboard: tabs (Summary, Network, Diagnostics, Devices, Usage, Alerts) made of
  cards you can drag, resize, hide and add back from a searchable catalog. The layout is
  saved. See [USAGE.md](USAGE.md) and [CONFIG_SCHEMA.md](CONFIG_SCHEMA.md).
- Ping to your own targets (host, IP, IPv4/IPv6 or a full URL), with jitter, loss and a chart.
- Internet status (router, connection or DNS) and an outage log with CSV export.
- Daily and monthly consumption chart, monthly data limit, on-demand speed test.
- Alerts (each can be turned off): Internet down, VPN or interface disconnected,
  sustained high latency, new device, data limit.
- Wi-Fi details, QR code to share it, and hotspot (when the shell supports it).
- VPN connect/disconnect, local and public IP, provider, real and IP-based location.
- Devices: labels, right-click menu (ping, traceroute, SSH, web, copy), Wake-on-LAN
  for labelled devices that are off. Tap an IP to copy it.
- Top programs by bandwidth.
- "Copy report" as Markdown or JSON (public IP left out unless enabled).
- Language selectable in the settings (shell language, Spanish or English).

## Screenshots

Rendered by the test suite with stand-in widgets (`DSR_SHOTS=1 tests/run.sh`), so colors and
fonts differ from the real shell. Replace them with real captures before release.

| Summary | Diagnostics | Edit layout | Catalog |
|---|---|---|---|
| ![](docs/screenshots/summary.png) | ![](docs/screenshots/diagnostics.png) | ![](docs/screenshots/edit.png) | ![](docs/screenshots/catalog.png) |

## Supported surfaces

- Top and bottom bar (horizontal)
- Left and right dock (vertical)

## Privacy

Public IP and location come from [ipwho.is](https://ipwhois.io/documentation). It can
be turned off in the settings. The real location is never looked up outside a VPN tunnel.

## Requirements

| Dependency | Purpose | Required |
|---|---|---|
| **DMS** `>= 2.0.0` | Host shell | ✅ |
| **arp-scan** | Local network device discovery | ✅ |
| **curl** | Public IP and speed test | ✅ |
| **iproute2** (`ip`, `ss`), **ping** | Connection, processes, latency | ✅ |
| **python3** | Wake-on-LAN | optional |
| **traceroute** or **tracepath** | Traceroute | optional |
| **dgop** | *(not required)* — speeds read from `/proc/net/dev` | ❌ |

> **Note:** This plugin reads `/proc/net/dev` directly to compute network rates. You do **not** need `dgop` installed.

## Device discovery permissions

`arp-scan` needs raw socket access. Without it the popout shows a warning and a
partial list taken from the system neighbor table (no vendor, no alerts). To get
the full list:

```bash
sudo setcap cap_net_raw+ep "$(PATH="$PATH:/usr/sbin" command -v arp-scan)"
```

This lets every local user run `arp-scan`.

## Troubleshooting

- **A ping target shows "Name not found"**: the host does not resolve; check the spelling and DNS.
- **"ping failed"**: `ping` is missing or refused (needs iputils or BusyBox). Run the command
  that the shell log prints under `PingService:`.
- **Device list is partial**: see *Device discovery permissions* above.
- **A tab is missing**: tabs without modules are hidden; use *Edit layout* and *Add module*.

## Tests

```bash
tests/run.sh                 # qmltestrunner with shell stand-ins (tests/stubs)
python3 tests/live_ping.py   # real ping through PingService (needs PySide6 and network)
```

The automated tests do not cover a real DMS shell: follow [docs/MANUAL_CHECKLIST.md](docs/MANUAL_CHECKLIST.md) (Spanish) before a release.

## Limits

- Consumption is this computer only; the outage log only covers times the shell was running.
- Top processes uses `ss`: your own programs and TCP only (QUIC/UDP are not counted).
- Wake-on-LAN must be enabled in the target's BIOS and network card; it usually needs a cable.

## Installation

### Install `arp-scan`

**Arch Linux / CachyOS / Manjaro**

```bash
sudo pacman -S arp-scan
