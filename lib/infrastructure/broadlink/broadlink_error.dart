import '../../core/result.dart';
import '../../generated/l10n.dart';

/// Semantic error codes returned by [BroadlinkClient].
///
/// The infrastructure layer must not know about localization, so it returns
/// these codes instead of human-readable strings. The presentation layer
/// resolves them to localized text via [localize].
enum BroadlinkError {
  authNoResponse,
  authDeviceLocked,
  authNoPayload,
  authPayloadTooShort,
  authNetwork,
  authUnexpected,
  sendNoResponse,
  sendDeviceError,
  sendNetwork,
  sendUnexpected,
}

extension BroadlinkErrorL10n on BroadlinkError {
  /// Resolves this error to a localized message. When [detail] is provided
  /// (e.g. a socket error message or a hex error code), it is appended.
  String localize(S s, {String? detail}) {
    final base = switch (this) {
      BroadlinkError.authNoResponse => s.broadlinkAuthNoResponse,
      BroadlinkError.authDeviceLocked => s.broadlinkAuthDeviceLocked,
      BroadlinkError.authNoPayload => s.broadlinkAuthNoPayload,
      BroadlinkError.authPayloadTooShort => s.broadlinkAuthPayloadTooShort,
      BroadlinkError.authNetwork => s.broadlinkAuthNetwork,
      BroadlinkError.authUnexpected => s.broadlinkAuthUnexpected,
      BroadlinkError.sendNoResponse => s.broadlinkSendNoResponse,
      BroadlinkError.sendDeviceError => s.broadlinkSendDeviceError,
      BroadlinkError.sendNetwork => s.broadlinkSendNetwork,
      BroadlinkError.sendUnexpected => s.broadlinkSendUnexpected,
    };
    return detail == null || detail.isEmpty ? base : '$base — $detail';
  }
}

/// Resolves a [Failure]'s code (if any) to a localized string.
/// Falls back to [Failure.message] when the failure has no code, so this is
/// safe to call from tests where [S.current] may not be initialized.
String localizeFailure(Failure<dynamic> f) {
  final code = f.code;
  if (code is BroadlinkError) return code.localize(S.current, detail: f.detail);
  return f.message;
}
