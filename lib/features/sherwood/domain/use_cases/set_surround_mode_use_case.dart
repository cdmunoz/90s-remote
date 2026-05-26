import '../../../../core/result.dart';
import '../../../../core/use_case.dart';
import '../models/sherwood_surround_mode.dart';
import '../repositories/sherwood_repository.dart';

class SetSurroundModeUseCase implements UseCase<SherwoodSurroundMode, void> {
  const SetSurroundModeUseCase(this._repository);
  final SherwoodRepository _repository;

  @override
  Future<VoidResult> execute(SherwoodSurroundMode params) =>
      _repository.setSurroundMode(params);
}
