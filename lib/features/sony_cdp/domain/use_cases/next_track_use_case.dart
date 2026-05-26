import '../../../../core/result.dart';
import '../../../../core/use_case.dart';
import '../repositories/sony_cdp_repository.dart';

class NextTrackUseCase implements UseCase<NoParams, void> {
  const NextTrackUseCase(this._repository);
  final SonyCdpRepository _repository;

  @override
  Future<VoidResult> execute(NoParams params) => _repository.nextTrack();
}
