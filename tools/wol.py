"""Envía un paquete Wake-on-LAN (magic packet) para encender un equipo.

Comandos: python3 wol.py <MAC> [dirección de broadcast ...]
Quién puede usarlo: cualquier usuario; no necesita privilegios. Lo llama
modules/services/DeviceScannerService.qml.
Depende de: solo la biblioteca estándar (re, socket, sys).
"""

import re
import socket
import sys

PORT = 9


def magic_packet(mac: str) -> bytes:
    digits = re.sub(r"[:\-]", "", mac)
    if not re.fullmatch(r"[0-9a-fA-F]{12}", digits):
        raise ValueError(f"MAC no válida: {mac}")
    return b"\xff" * 6 + bytes.fromhex(digits) * 16


def send(mac: str, addresses: list[str]) -> None:
    packet = magic_packet(mac)
    with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as sock:
        sock.setsockopt(socket.SOL_SOCKET, socket.SO_BROADCAST, 1)
        for address in addresses:
            sock.sendto(packet, (address, PORT))


def main(argv: list[str]) -> int:
    if not argv:
        print("uso: wol.py <MAC> [broadcast ...]", file=sys.stderr)
        return 2
    try:
        send(argv[0], [a for a in argv[1:] if a] or ["255.255.255.255"])
    except (ValueError, OSError) as error:
        print(error, file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
