import '../../../../core/result.dart';
import '../../../../core/use_case.dart';
import '../repositories/sony_cdp_repository.dart';

class PauseUseCase implements UseCase<NoParams, void> {
  const PauseUseCase(this._repository);
  final SonyCdpRepository _repository;

  @override
  Future<VoidResult> execute(NoParams params) => _repository.pause();
}
