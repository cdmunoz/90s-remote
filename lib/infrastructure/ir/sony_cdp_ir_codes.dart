/// IR codes for the Sony CDP-M202 in Pronto Hex format.
///
/// Protocol: Sony SIRC 12-bit (40 kHz)
/// Original remote: RM-D910
/// Device address: 0x11 (17)
/// Source: remotecentral.com — Sony CD Player (RM-D910)
///         Open/Close computed from SIRC protocol (cmd 0x16, addr 0x11)
///
/// Note: if a command does not respond, capture the code with the Broadlink
/// app and replace the corresponding constant.
abstract final class SonyCdpIrCodes {
  // ── Basic transport ───────────────────────────────────────────────────────
  static const play =
      '0000 0067 0000 000d 0060 0018 0018 0018 0030 0018 0018 0018 0018 0018 '
      '0030 0018 0030 0018 0018 0018 0030 0018 0018 0018 0018 0018 0018 0018 '
      '0030 03f0';

  static const pause =
      '0000 0067 0000 000d 0060 0018 0030 0018 0018 0018 0018 0018 0030 0018 '
      '0030 0018 0030 0018 0018 0018 0030 0018 0018 0018 0018 0018 0018 0018 '
      '0030 03d8';

  static const stop =
      '0000 0067 0000 000d 0060 0018 0018 0018 0018 0018 0018 0018 0030 0018 '
      '0030 0018 0030 0018 0018 0018 0030 0018 0018 0018 0018 0018 0018 0018 '
      '0030 03f0';

  /// Open/Close — cmd 0x16 (22), addr 0x11 (17), SIRC 12-bit calculado.
  static const openClose =
      '0000 0067 0000 000d 0060 0018 0018 0018 0030 0018 0030 0018 0018 0018 '
      '0030 0018 0018 0018 0018 0018 0030 0018 0018 0018 0018 0018 0018 0018 '
      '0030 03f0';

  // ── Track navigation ─────────────────────────────────────────────────────
  /// Previous track (R Trk — reverse track, cmd 0x30)
  static const prevTrack =
      '0000 0067 0000 000d 0060 0018 0018 0018 0018 0018 0018 0018 0018 0018 '
      '0030 0018 0030 0018 0018 0018 0030 0018 0018 0018 0018 0018 0018 0018 '
      '0030 0408';

  /// Next track (F Trk — forward track, cmd 0x31)
  static const nextTrack =
      '0000 0067 0000 000d 0060 0018 0030 0018 0018 0018 0018 0018 0018 0018 '
      '0030 0018 0030 0018 0018 0018 0030 0018 0018 0018 0018 0018 0018 0018 '
      '0030 03f0';
}
