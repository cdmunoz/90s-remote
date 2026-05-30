#!/usr/bin/env python3
"""Aprende un código IR y verifica TRES rutas en el mismo proceso:

  1. send_data(captured)           – bytes directos de check_data()
  2. send_data(bytes.fromhex(hex)) – round-trip por hex string (igual que Dart)
  3. Nueva sesión auth + send      – simula exactamente lo que hace la app Flutter

Si (1) funciona y (2) o (3) no → hay un bug en el formato enviado por Dart.
Si ninguna funciona → problema físico o de posición del RM4.

Usage:
    python3 tool/verify_sony_codes.py 192.168.1.13 play
    python3 tool/verify_sony_codes.py 192.168.1.13 pause
"""

import sys
import time
import broadlink


def connect(ip):
    print(f'Conectando a {ip} …')
    dev = broadlink.hello(ip)
    print(f'  Dispositivo: type=0x{dev.devtype:04x}  mac={dev.mac.hex()}')
    dev.auth()
    print('  Auth OK\n')
    return dev


def learn(dev, button):
    input(f'Pon el control GE apuntando al RM4, presiona Enter y luego [{button.upper()}]… ')
    dev.enter_learning()
    print(f'  RM4 en modo learn — esperando 20s…')
    for _ in range(20):
        time.sleep(1)
        try:
            data = dev.check_data()
            print(f'  ✓ Capturado: {len(data)} bytes')
            return data
        except Exception:
            pass
    print('  ✗ No se capturó nada')
    return None


def send_traced(dev, data, label):
    orig = dev.send_packet

    def traced(command, payload):
        print(f'    → send_packet cmd=0x{command:02x} '
              f'payload[0:8]={payload[:8].hex()}  total={len(payload)}B')
        return orig(command, payload)

    dev.send_packet = traced
    dev.send_data(data)
    dev.send_packet = orig
    result = input(f'  ¿El Sony respondió al [{label}]? [s/n] ')
    return result.strip().lower() == 's'


def main():
    if len(sys.argv) < 3:
        print(__doc__)
        sys.exit(1)

    ip, button = sys.argv[1], sys.argv[2]
    dev = connect(ip)

    # ── PASO 1: Aprender ──────────────────────────────────────────────────────
    captured = learn(dev, button)
    if captured is None:
        sys.exit(1)

    hex_str = captured.hex()
    print(f'\n  Hex ({len(hex_str)} chars): {hex_str[:64]}…\n')

    # ── PASO 2: Playback directo (mismo objeto, mismo auth) ──────────────────
    print('─── Test A: send_data(captured) — bytes directos, misma sesión ───')
    input('  Aleja el GE remote, presiona Enter para enviar…')
    ok_a = send_traced(dev, captured, 'A-directo')

    time.sleep(2)

    # ── PASO 3: Playback vía hex round-trip, misma sesión ───────────────────
    print('\n─── Test B: send_data(bytes.fromhex(hex)) — round-trip, misma sesión ───')
    reconstructed = bytes.fromhex(hex_str)
    assert reconstructed == captured, 'ERROR: hex round-trip no es idéntico!'
    print('  ✓ Round-trip hex → bytes es idéntico al original')
    input('  Presiona Enter para enviar…')
    ok_b = send_traced(dev, reconstructed, 'B-hex-roundtrip')

    time.sleep(2)

    # ── PASO 4: Nueva sesión, nueva auth, hex round-trip ─────────────────────
    print('\n─── Test C: nueva sesión + nueva auth + send_data(hex) — simula Flutter ───')
    dev2 = connect(ip)  # conexión fresca, igual que la app
    input('  Presiona Enter para enviar…')
    ok_c = send_traced(dev2, reconstructed, 'C-nueva-sesion')

    # ── Resumen ───────────────────────────────────────────────────────────────
    print('\n' + '=' * 60)
    print('RESULTADO:')
    print(f'  A – bytes directos, misma sesión :  {"✓ SÍ" if ok_a else "✗ NO"}')
    print(f'  B – hex round-trip, misma sesión :  {"✓ SÍ" if ok_b else "✗ NO"}')
    print(f'  C – hex + nueva sesión (= Flutter):  {"✓ SÍ" if ok_c else "✗ NO"}')
    print('=' * 60)

    if ok_a and not ok_c:
        print('\n→ El bug está en la sesión/auth de Flutter, no en los códigos.')
    elif ok_a and ok_b and not ok_c:
        print('\n→ La nueva auth en Flutter hace algo diferente.')
    elif not ok_a:
        print('\n→ Los bytes capturados no llegan al Sony desde el RM4.')
        print('   Verifica que el RM4 apunte al receptor IR del Sony.')
    elif ok_a and ok_b and ok_c:
        print('\n→ ¡Todo funciona! El problema era otro. Prueba la app ahora.')

    if ok_c:
        print(f'\n  Código verified para Dart:')
        print(f"  static const {button}Raw = '{hex_str}';")

        # Save to file so it can be pasted into Dart without copy errors
        out = f'tool/verified_{button}.txt'
        with open(out, 'w') as f:
            f.write(hex_str)
        print(f'\n  ✓ Guardado en {out} (sin espacios, listo para Dart)')


if __name__ == '__main__':
    main()
