import '../../../../core/result.dart';
import '../models/sherwood_input.dart';
import '../models/sherwood_surround_mode.dart';

/// Repository contract for the Sherwood RD-6105.
/// The concrete implementation handles IR transport via Broadlink.
abstract interface class SherwoodRepository {
  Future<VoidResult> power();
  Future<VoidResult> volumeUp();
  Future<VoidResult> volumeDown();
  Future<VoidResult> mute();
  Future<VoidResult> setInput(SherwoodInput input);
  Future<VoidResult> setSurroundMode(SherwoodSurroundMode mode);
}
