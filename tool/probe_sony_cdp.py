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
        '260074004f141414271414141414271427141414271414141414141414140003234f14'
        '1414271414141414271427141414271414141414141414140003234f14141427141414'
        '1414271427141414271414141414141414140003234f14141427141414141427142714'
        '141427141414141414141414000ccd'
    ),
    'pause': (
        '260094004c1425141215121426142613271412152614111511161115250003114c15241'
        '61017101626132418231611152416101711151017240003114b1624151116111623172'
        '4152516101624161115121511152100031648172516101710162317231822161216221'
        '810170e170f18220003134b17080615160f1f061914070819083222180e1909071016'
        '09200f160407061616000d05'
    ),
    'prev': (
        '26004a004b1511151218101311162516241512142714101611170f16240003384b1610'
        '170f170e1f08182416150806160e1d201610170b1f0c172100033c10060d4904420c8'
        'f0924043604000d05'
    ),
    'next': (
        '260070004b1527131314131411152614281113142515131414131214260003234d1425'
        '141314131412142615251412152515121511151214260003234d1326151215121411162'
        '514241711152515121411171115240003254c152317111610161116251425151216241'
        '412151215111426000d05'
    ),
    # stop and openClose are still Pronto — not tested here (no raw code yet)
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
    print(f'  Sending {len(data)} bytes: {raw_hex[:32]}…')
    print('  Watch the CDP-M202 for a response…')

    dev.send_data(data)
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
