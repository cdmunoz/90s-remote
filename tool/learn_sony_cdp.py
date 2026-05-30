#!/usr/bin/env python3
"""Learn IR codes for the Sony CDP-M202 using the Broadlink RM4 Mini.

Point your working remote (e.g. GE universal) at the RM4 Mini and press each
button when prompted. The script prints the raw Broadlink hex for each code,
ready to paste into sony_cdp_ir_codes.dart.

Usage:
    pip3 install broadlink
    python3 tool/learn_sony_cdp.py [device_ip]

If device_ip is omitted the script auto-discovers on the local network.
"""

import sys
import time
import broadlink
from broadlink.exceptions import ReadError, StorageError

# Buttons to learn, in order.
BUTTONS = [
    ("play",      "PLAY"),
    ("pause",     "PAUSE"),
    ("stop",      "STOP"),
    ("prev",      "ANTERIOR (prev track)"),
    ("next",      "SIGUIENTE (next track)"),
    ("open_close","EJECT / OPEN-CLOSE"),
    ("power",     "POWER"),
]

LEARN_TIMEOUT_S = 15   # seconds to wait per button


def connect(ip):
    if ip:
        print(f"Connecting directly to {ip} …")
        dev = broadlink.hello(ip)
    else:
        print("Discovering devices on LAN (5 s) …")
        devices = broadlink.discover(timeout=5)
        if not devices:
            print("No device found. Pass the IP explicitly:")
            print("  python3 tool/learn_sony_cdp.py 192.168.1.xx")
            sys.exit(1)
        dev = devices[0]

    print(f"Device found: type=0x{dev.devtype:04x}  host={dev.host[0]}  mac={dev.mac.hex()}")
    dev.auth()
    print("Authenticated OK\n")
    return dev


def learn_button(dev, key, label):
    input(f"  [{label}]  Prepara el control → pulsa ENTER y luego presiona el botón en el control GE …")
    dev.enter_learning()

    for remaining in range(LEARN_TIMEOUT_S, 0, -1):
        time.sleep(1)
        try:
            data = dev.check_data()
            hex_str = data.hex()
            print(f"  ✓ Capturado ({len(data)} bytes): {hex_str[:48]}{'…' if len(hex_str) > 48 else ''}")
            return hex_str
        except ReadError:
            # No data captured yet — the button hasn't been pressed. Keep waiting.
            print(f"  Esperando… {remaining - 1}s ", end="\r")
        except StorageError:
            # The device's learn buffer still holds a stale code. Re-entering
            # learning mode clears it; then keep waiting for the real press.
            print("  Buffer ocupado, limpiando y reintentando…", end="\r")
            dev.enter_learning()

    print(f"  ✗ Tiempo agotado — no se capturó nada para [{label}]")
    return None


def main():
    ip = sys.argv[1] if len(sys.argv) > 1 else None
    dev = connect(ip)

    results = {}

    print("=" * 60)
    print("LEARN MODE — Sony CDP-M202")
    print("Apunta el control GE al RM4 Mini para cada botón.")
    print("=" * 60 + "\n")

    for key, label in BUTTONS:
        print(f"\n── Botón: {label} ──")
        code = learn_button(dev, key, label)
        if code:
            results[key] = code
        else:
            results[key] = "# ERROR: no capturado"
        print()

    # ── Print Dart constant block ──────────────────────────────────────────────
    print("\n" + "=" * 60)
    print("RESULTADO — pega esto en sony_cdp_ir_codes.dart:")
    print("=" * 60 + "\n")

    print("// ignore_for_file: lines_longer_than_80_chars")
    print()
    print("/// Raw Broadlink IR codes learned from the GE universal remote.")
    print("/// These are native Broadlink format (no Pronto conversion needed).")
    print("class SonyCdpIrCodes {")
    print("  SonyCdpIrCodes._();")
    print()
    for key, code in results.items():
        if code.startswith("#"):
            print(f"  // {key}: {code}")
        else:
            print(f"  static const {key} = '{code}';")
    print("}")

    # ── Also save to a text file next to the script ────────────────────────────
    out_path = "tool/learned_sony_codes.txt"
    with open(out_path, "w") as f:
        f.write("Sony CDP-M202 — learned IR codes (Broadlink raw hex)\n")
        f.write("=" * 60 + "\n\n")
        for key, code in results.items():
            f.write(f"{key}: {code}\n")
    print(f"\nCódigos también guardados en: {out_path}")


if __name__ == "__main__":
    main()
