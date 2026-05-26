import '../../../../core/result.dart';
import '../../../../core/use_case.dart';
import '../repositories/sherwood_repository.dart';

class VolumeDownUseCase implements UseCase<NoParams, void> {
  const VolumeDownUseCase(this._repository);
  final SherwoodRepository _repository;

  @override
  Future<VoidResult> execute(NoParams params) => _repository.volumeDown();
}
