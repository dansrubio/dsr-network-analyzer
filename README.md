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

- Popout tabs: Summary, Ping, Network and Devices, with sortable modules.
- Internet status (router, connection or DNS), Wi-Fi signal, VPN connect/disconnect.
- Monthly data limit with alerts, and on-demand speed test (speed.cloudflare.com).
- Compact bar pill: stacked, single line or icon only, with optional ping.
- Popout modules that can be turned on and off in the settings:
  speed and data used today, history, ping, connection/VPN, location and devices.
- Ping to configurable servers (1.1.1.1 by default).
- VPN state, local and public IP, provider, real and IP-based location.
- Devices with vendor, host name and your own names; copy, ping or open them.
- Alert when a new device joins the network.
- English and Spanish.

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

## Installation

### Install `arp-scan`

**Arch Linux / CachyOS / Manjaro**

```bash
sudo pacman -S arp-scan
