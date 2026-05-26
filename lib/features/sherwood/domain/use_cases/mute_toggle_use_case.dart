import '../../../../core/result.dart';
import '../../../../core/use_case.dart';
import '../repositories/sherwood_repository.dart';

class MuteToggleUseCase implements UseCase<NoParams, void> {
  const MuteToggleUseCase(this._repository);
  final SherwoodRepository _repository;

  @override
  Future<VoidResult> execute(NoParams params) => _repository.mute();
}
