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

  /// Returns the complete payload ready to send via send_packet(0x6a).
  ///
  /// The payload includes the [0x02, 0x00, 0x00, 0x00] prefix required
  /// by the Broadlink protocol before the IR data.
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

    // Final payload: prefix + IR header + IR data
    final payload = Uint8List(4 + 4 + irDataLen);
    // Broadlink send_data required prefix
    payload[0] = 0x02;
    payload[1] = 0x00;
    payload[2] = 0x00;
    payload[3] = 0x00;
    // IR header
    payload[4] = 0x26; // IR type
    payload[5] = 0x00; // repeat = 0
    payload[6] = irDataLen & 0xFF;
    payload[7] = (irDataLen >> 8) & 0xFF;
    // IR data
    for (var i = 0; i < irDataLen; i++) {
      payload[8 + i] = blBytes[i];
    }

    return payload;
  }
}
