import '../../../../core/result.dart';
import '../../../../core/use_case.dart';
import '../models/sherwood_input.dart';
import '../repositories/sherwood_repository.dart';

class SetInputUseCase implements UseCase<SherwoodInput, void> {
  const SetInputUseCase(this._repository);
  final SherwoodRepository _repository;

  @override
  Future<VoidResult> execute(SherwoodInput params) =>
      _repository.setInput(params);
}
