import '../../../../core/result.dart';
import '../../../../core/use_case.dart';
import '../repositories/sherwood_repository.dart';

class PowerUseCase implements UseCase<NoParams, void> {
  const PowerUseCase(this._repository);
  final SherwoodRepository _repository;

  @override
  Future<VoidResult> execute(NoParams params) => _repository.power();
}
