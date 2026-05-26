import '../../../../core/result.dart';
import '../../../../core/use_case.dart';
import '../repositories/sony_cdp_repository.dart';

class PlayUseCase implements UseCase<NoParams, void> {
  const PlayUseCase(this._repository);
  final SonyCdpRepository _repository;

  @override
  Future<VoidResult> execute(NoParams params) => _repository.play();
}
