import '../../../core/result.dart';
import '../../../infrastructure/broadlink/broadlink_client.dart';
import '../../../infrastructure/ir/pronto_to_broadlink.dart';
import '../../../infrastructure/ir/sony_cdp_ir_codes.dart';
import '../domain/repositories/sony_cdp_repository.dart';

/// Concrete implementation — sends IR commands to the Sony CDP-M202
/// through the Broadlink RM4 Mini.
class SonyCdpRepositoryImpl implements SonyCdpRepository {
  const SonyCdpRepositoryImpl(this._client);
  final BroadlinkClient _client;

  Future<VoidResult> _send(String prontoHex) =>
      _client.sendIr(ProntoToBroadlink.convert(prontoHex));

  @override
  Future<VoidResult> play() => _send(SonyCdpIrCodes.play);

  @override
  Future<VoidResult> pause() => _send(SonyCdpIrCodes.pause);

  @override
  Future<VoidResult> stop() => _send(SonyCdpIrCodes.stop);

  @override
  Future<VoidResult> openClose() => _send(SonyCdpIrCodes.openClose);

  @override
  Future<VoidResult> nextTrack() => _send(SonyCdpIrCodes.nextTrack);

  @override
  Future<VoidResult> prevTrack() => _send(SonyCdpIrCodes.prevTrack);
}
