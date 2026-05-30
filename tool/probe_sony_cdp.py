#!/usr/bin/env python3
"""Two-mode Sony CDP-M202 diagnostic tool.

MODE 1 — PROBE: sends the current *Raw codes from sony_cdp_ir_codes.dart
   directly via python-broadlink, bypassing all Dart code. If the CDP-M202
   responds → the codes are good and the bug is in our Dart client.
   If it doesn't respond → the codes are wrong and we need fresh learning.

MODE 2 — LEARN: puts the RM4 in learn mode and captures a fresh code.
   Works one button at a time; prints the captured hex when done.

Usage:
    pip3 install broadlink

    # Test existing 'play' code:
    python3 tool/probe_sony_cdp.py 192.168.1.13 probe play

    # Test ALL existing codes in sequence:
    python3 tool/probe_sony_cdp.py 192.168.1.13 probe all

    # Learn a fresh code for one button (point GE remote at RM4 when prompted):
    python3 tool/probe_sony_cdp.py 192.168.1.13 learn play
    python3 tool/probe_sony_cdp.py 192.168.1.13 learn pause
    python3 tool/probe_sony_cdp.py 192.168.1.13 learn stop
    python3 tool/probe_sony_cdp.py 192.168.1.13 learn prev
    python3 tool/probe_sony_cdp.py 192.168.1.13 learn next
    python3 tool/probe_sony_cdp.py 192.168.1.13 learn power
"""

import sys
import time
import broadlink

# ── Current codes from sony_cdp_ir_codes.dart ────────────────────────────────
# Copy these from the Dart file whenever they change.
CURRENT_CODES = {
    'play': (
        '260080034d1214132614131413132713261413142613141313131413260003234d1412'
        '142713131314132614271313132713131413141214270003234d13131327131313141326'
        '14271214132714121413141214270003234d1313132714121413142613271313142712'
        '141314131313270003234d1313142712141314132614261314132614131413131314270'
        '003224d1314132614131413132713261413142613141313131413260003234d14131426'
        '13141313132713261413142613141313131413260003234d1413142613141313132714'
        '261314132614131313141314260003234d1313132714121413142613271412142713131'
        '314131313270003234d1412142713131314132614271214132614131413141214270003'
        '224d1314132614131412142713261413142613131412141314260003234d1314132614'
        '131412142713261413142613141214131413260003234d14121427131313141326142713'
        '13132714121413141214270003234d1214132614131413142613261413142613141313'
        '131413260003234d1413132713131314132614271313132714121413141214270003224d'
        '1314132614131314122714261314132614131412141314260003234d12141326141314'
        '13142613261413142613141313131413260003234d1413142613141313132713271313'
        '132714121413141313270003234c1314132614131413132713261413142613141313131'
        '413260003234d1413132713131314132614271313132714121413131313270003234d13'
        '13142613141314122714261314132614131412141314260003234d13141227141214131'
        '42613271412142712141314131313270003224d1413142613141313132713271314122714'
        '131313141314260003234d1313132714121413142613271313142712141314131313270'
        '003224d1413142613141314122713261413142613141313131413260003234d14131426'
        '13141313132713271314122714131313141314260003234d1313132713131413142613'
        '271313142712141314131313270003224d1413142613141313132714261314132614131'
        '313141314260003234d1314122714131313142613271412142713131314131313270003'
        '234d1314122714131313142712271412142713131314131412270003234d13131426131'
        '41314122714261314132614131412141314260003234d131412271413131314261327141'
        '214271313131413141227000d05'
    ),
    'pause': (
        '2600a8004c1427121413141326142712271413132713131314131412270003104d13271'
        '31314131426132713271313132714121413141313270003104d13271313141314261327'
        '132713131327141214131413132700030f4d1426131413141227142613271313142712'
        '141314131313270003104d1426131413131327142613261413142613141314121413260'
        '003104d132714121413142613271327131412271413131314131327000d05'
    ),
    'stop': (
        '2600fc004c1413141214131426132714261314132614131313141314260003234d14131'
        '41313131426132713271313142613141313131413260003244d1314131412141326142713'
        '261413142613141214131413260003234d1413131314131426132713271313132714121'
        '413141313270003234d1313131413141227142613271412142712141314131313270003'
        '234d1313141314121427132614271214132614131413131314270003234c14131314131'
        '41227142613271313142712141314131313270003234d14121413141313271326142712'
        '14132713131413141214270003234d131314131314132614261327141214271313131413'
        '141227000d05'
    ),
    'next': (
        '2600c4004d1327131313141314122714261314132614131412141314260003234d13261'
        '41314131313142712271413132713131314131412270003244d1326141313131413142613'
        '271313142613131413131314270003224d1426131413141214132713271313132714121'
        '413141214270003224d1327131314131412142713261413132713141214131413260003'
        '234d1426131412141314132614271214132614131413131314270003224d13261413141'
        '3131314261327141214271214131413131327000d05'
    ),
    'prev': (
        '2600fc004c1314131313141314122714261314132614131313141314260003354d14131'
        '41214131413132713261413132713141214131413260003364d1314131313141314122714'
        '261314132614131412141314260003364d1313141314121413142613261413142613141'
        '314121413260003374d1313131413131314132614271214132713131413141214270003'
        '364d1314121413141313132713271313132713141313131413260003374d13131413141'
        '21413142613271313142613141314121413270003364d1313131413131314132614271214'
        '132713131413141214270003354d141313131413141214271326141314261314131313'
        '141326000d05'
    ),
}

LEARN_TIMEOUT_S = 20


def connect(ip):
    print(f'Connecting to {ip} …')
    dev = broadlink.hello(ip)
    print(f'  Found: type=0x{dev.devtype:04x}  mac={dev.mac.hex()}')
    dev.auth()
    print('  Authenticated OK')
    return dev


# ── MODE 1: PROBE ─────────────────────────────────────────────────────────────

def probe(dev, name):
    if name not in CURRENT_CODES:
        print(f'ERROR: no stored code for "{name}". Available: {list(CURRENT_CODES)}')
        return

    raw_hex = CURRENT_CODES[name].replace(' ', '')
    data = bytes.fromhex(raw_hex)

    print(f'\n── Probe: {name} ──')
    print(f'  IR block {len(data)} bytes: {raw_hex[:48]}…')

    # Intercept send_packet to dump the UNENCRYPTED payload python-broadlink
    # builds before encryption. This is the exact format we must replicate in Dart.
    orig_send = dev.send_packet

    def traced_send(command, payload):
        print(f'  [TRACE] send_packet cmd=0x{command:02x}  '
              f'unencrypted_payload ({len(payload)} bytes):')
        print(f'  [TRACE]   {payload.hex()}')
        print(f'  [TRACE]   prefix bytes[0:8] = {payload[:8].hex()}')
        return orig_send(command, payload)

    dev.send_packet = traced_send

    print('  Watch the CDP-M202 for a response…')
    dev.send_data(data)

    dev.send_packet = orig_send  # restore
    print('  send_data() returned (no error from RM4)')
    time.sleep(1)


def probe_all(dev):
    print('\n=== Probing all stored codes ===')
    for name in CURRENT_CODES:
        probe(dev, name)
        input(f'  Did the CDP-M202 respond to [{name}]? (press Enter to continue) ')
    print('\nDone.')


# ── MODE 2: LEARN ─────────────────────────────────────────────────────────────

def learn(dev, name):
    print(f'\n── Learn: {name} ──')
    input(f'  Point the GE remote at the RM4, press Enter here, then press [{name.upper()}] on the remote… ')

    dev.enter_learning()
    print(f'  RM4 is in learn mode — waiting up to {LEARN_TIMEOUT_S}s…')

    captured = None
    for remaining in range(LEARN_TIMEOUT_S, 0, -1):
        time.sleep(1)
        try:
            captured = dev.check_data()
            break
        except Exception:
            print(f'  Waiting… {remaining - 1}s', end='\r')

    if captured is None:
        print(f'\n  ✗ Nothing captured for [{name}]')
        return

    hex_str = captured.hex()
    print(f'\n  ✓ Captured {len(captured)} bytes')
    print(f'\n  Dart constant:')
    print(f"  static const {name}Raw = '{hex_str}';")
    print(f'\n  Python verify — paste this to re-send:')
    print(f"  bytes.fromhex('{hex_str}')")

    # Immediately play back to verify
    answer = input('\n  Play it back now to verify? [y/N] ')
    if answer.strip().lower() == 'y':
        print('  Sending back to device…')
        dev.send_data(captured)
        print('  Sent. Did the CDP-M202 respond?')


# ── Entry point ───────────────────────────────────────────────────────────────

def main():
    if len(sys.argv) < 3:
        print(__doc__)
        sys.exit(1)

    ip   = sys.argv[1]
    mode = sys.argv[2].lower()
    name = sys.argv[3].lower() if len(sys.argv) > 3 else 'all'

    dev = connect(ip)

    if mode == 'probe':
        if name == 'all':
            probe_all(dev)
        else:
            probe(dev, name)
            input('  Did the CDP-M202 respond? (press Enter) ')

    elif mode == 'learn':
        learn(dev, name)

    else:
        print(f'Unknown mode "{mode}". Use: probe | learn')
        sys.exit(1)


if __name__ == '__main__':
    main()
