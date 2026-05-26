import '../../../../core/result.dart';

/// Contrato del repositorio del Sony CDP-M202.
abstract interface class SonyCdpRepository {
  Future<VoidResult> play();
  Future<VoidResult> pause();
  Future<VoidResult> stop();
  Future<VoidResult> openClose();
  Future<VoidResult> nextTrack();
  Future<VoidResult> prevTrack();
}
