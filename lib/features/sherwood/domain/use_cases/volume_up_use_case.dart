import '../../../../core/result.dart';
import '../../../../core/use_case.dart';
import '../repositories/sherwood_repository.dart';

class VolumeUpUseCase implements UseCase<NoParams, void> {
  const VolumeUpUseCase(this._repository);
  final SherwoodRepository _repository;

  @override
  Future<VoidResult> execute(NoParams params) => _repository.volumeUp();
}
