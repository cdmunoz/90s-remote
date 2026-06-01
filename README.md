# 90s Remote

A WiFi IR remote control for classic 90s audio equipment, built with Flutter. Sends infrared signals through a Broadlink RM4 Mini from any modern Android device.

> Built to control a **Sherwood RD-6105** AV Receiver and a **Sony CDP-M202** CD Player — two vintage units without their physical remotes.

<p align="center">
  <img src="docs/screenshot.jpeg" alt="90s Remote unified screen" width="320" />
</p>

---

## What it does

- Controls the **Sherwood RD-6105**: Power, Vol+/−, Mute, inputs CD / Tuner / TV-Aux
- Controls the **Sony CDP-M202**: Play, Pause, Stop, Next, Previous
- RM4 Mini IP configuration from inside the app — no reinstall needed
- Unified single-screen UI for both devices — Material 3, light theme with amber accent

---

## Architecture

```
lib/
├── core/
│   ├── command_state.dart      # Shared enum used by all ViewModels
│   ├── result.dart             # Result monad (Success / Failure)
│   └── use_case.dart           # Base contract for all use cases
│
├── features/
│   ├── sherwood/
│   │   ├── data/               # SherwoodRepositoryImpl (IR via Broadlink)
│   │   ├── domain/
│   │   │   ├── models/         # SherwoodInput (CD, Tuner, TV-Aux)
│   │   │   ├── repositories/   # Abstract SherwoodRepository interface
│   │   │   └── use_cases/      # PowerUseCase, VolumeUpUseCase, etc.
│   │   └── presentation/       # SherwoodViewModel + SherwoodScreen
│   │
│   ├── sony_cdp/               # Mirror structure for Sony CDP-M202
│   │
│   └── settings/
│       ├── domain/models/      # DeviceConfig (RM4 IP address)
│       └── presentation/       # SettingsViewModel (bottom sheet)
│
├── infrastructure/
│   ├── broadlink/
│   │   ├── broadlink_client.dart   # UDP protocol + AES-128-CBC
│   │   └── broadlink_error.dart    # Semantic error codes
│   └── ir/
│       ├── pronto_to_broadlink.dart    # Converts Pronto hex → IR block
│       ├── sherwood_ir_codes.dart      # Pronto codes for the Sherwood
│       └── sony_cdp_ir_codes.dart      # Raw learned codes for the Sony
│
└── presentation/
    └── unified_remote_screen.dart  # Single screen with both device controls
```

**Pattern:** MVVM + Provider + UseCase + Repository + Result monad  
**DI:** `ChangeNotifierProvider` / `Consumer<T>` — no code generation required  
**Tests:** Mockito + unit tests covering all use cases and ViewModels

---

## IR Infrastructure

### Broadlink RM4 Mini Protocol

The RM4 Mini (device type `0x520c`) uses a proprietary UDP protocol with AES-128-CBC encryption. The command flow:

```
App → WiFi → RM4 Mini → IR signal → Audio equipment
```

Each UDP packet has a 56-byte header (magic bytes, counter, device MAC, session ID) followed by an encrypted payload. For the RM4 family (`devtype >= 0x5000`), the payload wraps the IR block with a 6-byte length-prefixed header:

```dart
// RM4 family prefix — verified against python-broadlink source
final totalLen = irBlock.length + 4;
wrapped[0] = totalLen & 0xff;
wrapped[1] = (totalLen >> 8) & 0xff;
wrapped[2] = 0x02; // send IR subcommand
wrapped[3] = 0x00;
wrapped[4] = 0x00;
wrapped[5] = 0x00;
// followed by the IR block starting with 0x26
```

### IR Code Formats

**Sherwood RD-6105** — NEC protocol, 38 kHz  
Uses Pronto Hex strings converted at runtime by `ProntoToBroadlink.convert()`:

```dart
// Converts carrier-cycle timings → Broadlink time units (1/32768 s ≈ 30.5 µs)
static Uint8List convert(String prontoHex) { ... }
```

**Sony CDP-M202** — SIRC protocol, 40 kHz  
Uses raw Broadlink hex strings learned directly from the RM4 in Learn mode, decoded by `BroadlinkRawIr.parse()`. Pronto codes from the RM-D910 remote (a Sony disc changer) **do not work** on the M202 — it is a single-disc player with a different IR device address. Codes must be captured from a working universal remote via Learn mode.

---

## Python Tools (`tool/`)

Scripts for capturing and verifying IR codes directly against the RM4 Mini, bypassing the Flutter app entirely. Require `pip install broadlink`.

### `broadlink_probe.py`
Protocol diagnostic. Sends the Sherwood volume-up code and traces the full UDP packet bytes before and after encryption.

```bash
python3 tool/broadlink_probe.py 192.168.1.13
```

### `probe_sony_cdp.py`
Two modes:

- **probe** — sends a stored code and verifies whether the physical device responds
- **learn** — puts the RM4 in Learn mode and captures the code for a single button

```bash
python3 tool/probe_sony_cdp.py 192.168.1.13 probe play
python3 tool/probe_sony_cdp.py 192.168.1.13 learn play
```

### `verify_sony_codes.py`
The most important tool. Verifies a captured code through three independent paths before accepting it as valid for the Dart codebase:

- **Test A** — raw bytes from memory, same session (immediate post-learn playback)
- **Test B** — hex string → bytes round-trip (same conversion Dart performs)
- **Test C** — hex string + fresh authentication (exact simulation of the Flutter app)

If all three tests pass, the code is saved to `tool/verified_<button>.txt` ready to paste into the Dart IR codes file without transcription errors.

```bash
python3 tool/verify_sony_codes.py 192.168.1.13 play
```

---

## Setup and Build

### Requirements

- Flutter ≥ 3.3 / Dart ≥ 3.3
- Android SDK (min SDK 21)
- Python 3 + `pip install broadlink` (for IR tooling only)
- Broadlink RM4 Mini on the same WiFi network

### Available Make Targets

```bash
make analyze          # flutter analyze
make format           # dart format lib/ test/
make generate         # build_runner (Mockito mocks)
make generate_clean   # build_runner --delete-conflicting-outputs
make icons            # generate all Android launcher icon sizes
make apk              # flutter build apk --release
```

### Release Build

Requires a keystore and `android/key.properties` (both gitignored via `android/.gitignore`):

```bash
# 1. Generate the keystore (one time only)
keytool -genkey -v \
  -keystore android/90s-remote-release.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias 90s-remote

# 2. Create android/key.properties
storePassword=<your-password>
keyPassword=<your-password>
keyAlias=90s-remote
storeFile=../android/90s-remote-release.jks

# 3. Build
make apk
# → build/app/outputs/flutter-apk/app-release.apk
```

### First-time Device Setup

Open the app, tap ⚙ Settings, and enter the RM4 Mini's IP address. The change takes effect immediately — no app restart required.

---

## Hardware Notes

- **RM4 Mini positioning:** The device must have a direct line of sight to the Sony's IR receiver (lower-left corner of the CDP-M202 front panel) and to the Sherwood's IR sensor (left side of the front panel). If a device stops responding, check the angle before debugging software.
- **IR Learning:** When capturing codes in Learn mode, cover the target device's IR receiver to prevent the source remote from triggering it directly instead of teaching the RM4.
- **Android permissions:** `INTERNET` and `CHANGE_WIFI_MULTICAST_STATE` are required for UDP socket communication. Flutter adds them automatically in debug builds but they must be declared explicitly in `AndroidManifest.xml` for release.

---

## Tests

```bash
flutter test
```

Unit test coverage: `Result` monad, all Sherwood and Sony use cases, `SherwoodViewModel`, `SonyCdpViewModel`. Repositories are mocked with Mockito and generated via build_runner.
