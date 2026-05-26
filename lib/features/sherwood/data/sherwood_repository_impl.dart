import '../../../core/result.dart';
import '../../../infrastructure/broadlink/broadlink_client.dart';
import '../../../infrastructure/ir/pronto_to_broadlink.dart';
import '../../../infrastructure/ir/sherwood_ir_codes.dart';
import '../domain/models/sherwood_input.dart';
import '../domain/models/sherwood_surround_mode.dart';
import '../domain/repositories/sherwood_repository.dart';

/// Concrete implementation — sends IR commands to the Sherwood RD-6105
/// through the Broadlink RM4 Mini.
class SherwoodRepositoryImpl implements SherwoodRepository {
  const SherwoodRepositoryImpl(this._client);
  final BroadlinkClient _client;

  Future<VoidResult> _send(String prontoHex) =>
      _client.sendIr(ProntoToBroadlink.convert(prontoHex));

  @override
  Future<VoidResult> power() => _send(SherwoodIrCodes.power);

  @override
  Future<VoidResult> volumeUp() => _send(SherwoodIrCodes.volumeUp);

  @override
  Future<VoidResult> volumeDown() => _send(SherwoodIrCodes.volumeDown);

  @override
  Future<VoidResult> mute() => _send(SherwoodIrCodes.mute);

  @override
  Future<VoidResult> setInput(SherwoodInput input) => switch (input) {
        SherwoodInput.cd => _send(SherwoodIrCodes.inputCd),
        SherwoodInput.tuner => _send(SherwoodIrCodes.inputTuner),
        SherwoodInput.tvAux => _send(SherwoodIrCodes.inputTvAux),
      };

  @override
  Future<VoidResult> setSurroundMode(SherwoodSurroundMode mode) =>
      switch (mode) {
        SherwoodSurroundMode.heavy => _send(SherwoodIrCodes.surroundHeavy),
        SherwoodSurroundMode.soft => _send(SherwoodIrCodes.surroundSoft),
        SherwoodSurroundMode.vocal => _send(SherwoodIrCodes.surroundVocal),
        SherwoodSurroundMode.clear => _send(SherwoodIrCodes.surroundClear),
      };
}
