#!/usr/bin/env python3
"""Diagnostic: send the same Sherwood volumeUp IR via python-broadlink.

Goal: get the ground-truth byte stream that the device accepts, so we can
compare it against our Dart BroadlinkClient. python-broadlink is a tested
reference implementation for the 0x520c (RM4 family) device.

Usage:
    pip3 install broadlink
    python3 tool/broadlink_probe.py [device_ip]

If device_ip is omitted, it discovers on the local network.
"""

import sys
import broadlink

# Same volumeUp Pronto code as lib/infrastructure/ir/sherwood_ir_codes.dart.
# Paste the full string here from the Dart constant (kept short for the probe;
# replace with the real one if you want to test the actual command).
VOLUME_UP_PRONTO = (
    "0000 006d 0000 0022 0155 00aa 0016 0040 0015 0040 0016 0015 0015 0015 "
    "0016 0015 0016 0015 0015 0015 0016 0040 0015 0040 0016 0015 0015 0040 "
    "0016 0015 0015 0015 0016 0015 0016 003f 0016 0015 0016 003f 0016 0040 "
    "0015 0040 0016 0015 0015 0015 0016 0015 0016 003f 0016 0015 0016 0015 "
    "0015 0015 0016 0015 0016 003f 0016 0040 0015 0040 0016 0015 0015 0040 "
    "0016 063c"
)


def pronto_to_broadlink(pronto: str) -> bytes:
    """Convert Pronto hex to a Broadlink IR block [0x26, 0, len_lo, len_hi, ...]."""
    words = [int(x, 16) for x in pronto.split()]
    assert words[0] == 0x0000, "only raw pronto supported"
    freq = words[1]
    once = words[2]
    repeat = words[3]
    data = words[4:]
    period_us = freq * 0.241246
    bl_unit_us = 1e6 / 32768

    def to_bl(v):
        return max(1, min(65535, round(v * period_us / bl_unit_us)))

    out = bytearray()

    def encode(u):
        if u < 256:
            out.append(u)
        else:
            out.append(0x00)
            out.append((u >> 8) & 0xFF)
            out.append(u & 0xFF)

    for i in range(once * 2):
        encode(to_bl(data[i]))
    for i in range(repeat * 2):
        encode(to_bl(data[once * 2 + i]))

    ir = bytearray([0x26, 0x00, len(out) & 0xFF, (len(out) >> 8) & 0xFF])
    ir += out
    return bytes(ir)


def main():
    if len(sys.argv) > 1:
        ip = sys.argv[1]
        print(f"Connecting directly to {ip} ...")
        dev = broadlink.hello(ip)
    else:
        print("Discovering devices (5s) ...")
        devices = broadlink.discover(timeout=5)
        if not devices:
            print("No devices found. Pass the IP explicitly: probe.py 192.168.1.13")
            return
        dev = devices[0]

    print(f"Device: type=0x{dev.devtype:04x} host={dev.host} mac={dev.mac.hex()}")
    dev.auth()
    print("Authenticated OK")

    ir = pronto_to_broadlink(VOLUME_UP_PRONTO)
    print(f"IR block ({len(ir)} bytes): {ir.hex(':')}")

    # python-broadlink wraps and sends. We monkeypatch send_packet to dump bytes.
    orig_send = dev.send_packet

    def traced_send(command, payload):
        print(f"send_packet cmd=0x{command:02x} payload({len(payload)})={payload.hex(':')}")
        resp = orig_send(command, payload)
        print(f"  response({len(resp)})={resp.hex(':')}")
        return resp

    dev.send_packet = traced_send

    print("Sending volumeUp ...")
    dev.send_data(ir)
    print("send_data returned without error — IR transmitted.")


if __name__ == "__main__":
    main()
