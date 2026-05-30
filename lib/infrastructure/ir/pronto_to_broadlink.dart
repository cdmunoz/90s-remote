import 'dart:typed_data';

/// Converts a Pronto Hex code string to the binary format accepted by the
/// Broadlink RM4 Mini for the send_data command (0x6a).
///
/// Pronto format:
///   word[0] = 0x0000 (raw learned type)
///   word[1] = carrier frequency (in units of 0.241246 µs)
///   word[2] = pulse pairs in the "once" section
///   word[3] = pulse pairs in the "repeat" section
///   word[4+] = alternating (mark, space) pairs in carrier cycles
///
/// Broadlink IR format:
///   byte[0]   = 0x26 (IR at ~38 kHz)
///   byte[1]   = repeat count (0 = send once)
///   byte[2-3] = data length (little-endian)
///   byte[4+]  = duration sequence in units of 1/32768 s (~30.5 µs);
///               if duration >= 256 → 0x00 followed by uint16 big-endian
abstract final class ProntoToBroadlink {
  /// Broadlink time unit in microseconds: 1/32768 s ≈ 30.5176 µs.
  static const _broadlinkUnitUs = 1e6 / 32768;

  /// Returns the IR data ready to be wrapped by [BroadlinkClient.sendIr].
  ///
  /// Output layout: `[0x26, repeat=0, len_lo, len_hi, ...duration_bytes]`.
  /// The 4-byte device-specific prefix is NOT added here — it depends on the
  /// device family (RM Pro/Mini classic vs RM4 family) and is prepended by
  /// the Broadlink client when sending.
  static Uint8List convert(String prontoHex) {
    final words = prontoHex
        .trim()
        .split(RegExp(r'\s+'))
        .map((s) => int.parse(s, radix: 16))
        .toList();

    assert(words[0] == 0x0000, 'Only raw Pronto codes are supported (0x0000)');

    final freqWord = words[1];
    final oncePairs = words[2];
    final repeatPairs = words[3];
    final data = words.sublist(4);

    // Carrier period in µs: freqWord × 0.241246 µs
    final periodUs = freqWord * 0.241246;

    int toBlUnit(int prontoValue) =>
        (prontoValue * periodUs / _broadlinkUnitUs).round().clamp(1, 65535);

    final blBytes = <int>[];

    void encode(int blUnit) {
      if (blUnit < 256) {
        blBytes.add(blUnit);
      } else {
        blBytes.add(0x00);
        blBytes.add((blUnit >> 8) & 0xFF);
        blBytes.add(blUnit & 0xFF);
      }
    }

    // "Once" section
    for (var i = 0; i < oncePairs * 2; i++) {
      encode(toBlUnit(data[i]));
    }

    // "Repeat" section
    final repeatStart = oncePairs * 2;
    for (var i = 0; i < repeatPairs * 2; i++) {
      encode(toBlUnit(data[repeatStart + i]));
    }

    final irDataLen = blBytes.length;

    // IR block: [0x26, repeat=0, len_lo, len_hi, ...IR bytes]
    final irBlock = Uint8List(4 + irDataLen);
    irBlock[0] = 0x26;
    irBlock[1] = 0x00;
    irBlock[2] = irDataLen & 0xFF;
    irBlock[3] = (irDataLen >> 8) & 0xFF;
    for (var i = 0; i < irDataLen; i++) {
      irBlock[4 + i] = blBytes[i];
    }

    return irBlock;
  }
}

/// Parses an IR code already in raw Broadlink hex (e.g. learned via the
/// Broadlink app or python-broadlink) into the bytes [BroadlinkClient.sendIr]
/// expects. Unlike [ProntoToBroadlink.convert] this does no protocol
/// conversion — the hex must already start with 0x26 (IR) and carry its own
/// length header.
abstract final class BroadlinkRawIr {
  static Uint8List parse(String rawHex) {
    final clean = rawHex.replaceAll(RegExp(r'\s+'), '');
    assert(clean.length.isEven, 'Hex string must have an even length');
    final bytes = Uint8List(clean.length ~/ 2);
    for (var i = 0; i < bytes.length; i++) {
      bytes[i] = int.parse(clean.substring(i * 2, i * 2 + 2), radix: 16);
    }
    assert(bytes[0] == 0x26, 'Expected a 0x26 (IR) Broadlink block');
    return bytes;
  }
}
