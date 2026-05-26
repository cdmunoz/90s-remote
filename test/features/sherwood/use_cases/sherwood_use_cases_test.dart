import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:remote_control/core/result.dart';
import 'package:remote_control/core/use_case.dart';
import 'package:remote_control/features/sherwood/domain/models/sherwood_input.dart';
import 'package:remote_control/features/sherwood/domain/models/sherwood_surround_mode.dart';
import 'package:remote_control/features/sherwood/domain/use_cases/mute_toggle_use_case.dart';
import 'package:remote_control/features/sherwood/domain/use_cases/set_input_use_case.dart';
import 'package:remote_control/features/sherwood/domain/use_cases/set_surround_mode_use_case.dart';
import 'package:remote_control/features/sherwood/domain/use_cases/volume_down_use_case.dart';
import 'package:remote_control/features/sherwood/domain/use_cases/volume_up_use_case.dart';

import '../../../mocks/mock_repositories.mocks.dart';

void main() {
  late MockSherwoodRepository repo;

  setUp(() {
    provideDummy<VoidResult>(voidSuccess);
    repo = MockSherwoodRepository();
  });

  // ─── helpers ──────────────────────────────────────────────────────────────

  void stubbedSuccess(Future<VoidResult> Function() method) {
    when(method()).thenAnswer((_) async => voidSuccess);
  }

  void stubbedFailure(Future<VoidResult> Function() method, String msg) {
    when(method()).thenAnswer((_) async => Failure(msg));
  }

  // ─── VolumeUpUseCase ──────────────────────────────────────────────────────

  group('VolumeUpUseCase', () {
    late VolumeUpUseCase useCase;

    setUp(() => useCase = VolumeUpUseCase(repo));

    test('returns voidSuccess when repo succeeds', () async {
      stubbedSuccess(repo.volumeUp);

      final result = await useCase.execute(NoParams.instance);

      expect(result.isSuccess, isTrue);
      verify(repo.volumeUp()).called(1);
    });

    test('propagates Failure from repo', () async {
      stubbedFailure(repo.volumeUp, 'timeout');

      final result = await useCase.execute(NoParams.instance);

      expect(result.isFailure, isTrue);
      result.when(
        success: (_) => fail('should be failure'),
        failure: (msg) => expect(msg, equals('timeout')),
      );
    });
  });

  // ─── VolumeDownUseCase ────────────────────────────────────────────────────

  group('VolumeDownUseCase', () {
    late VolumeDownUseCase useCase;

    setUp(() => useCase = VolumeDownUseCase(repo));

    test('returns voidSuccess when repo succeeds', () async {
      stubbedSuccess(repo.volumeDown);

      final result = await useCase.execute(NoParams.instance);

      expect(result.isSuccess, isTrue);
      verify(repo.volumeDown()).called(1);
    });

    test('propagates Failure from repo', () async {
      stubbedFailure(repo.volumeDown, 'network error');

      final result = await useCase.execute(NoParams.instance);

      expect(result.isFailure, isTrue);
    });
  });

  // ─── MuteToggleUseCase ────────────────────────────────────────────────────

  group('MuteToggleUseCase', () {
    late MuteToggleUseCase useCase;

    setUp(() => useCase = MuteToggleUseCase(repo));

    test('calls repo.mute() and returns success', () async {
      stubbedSuccess(repo.mute);

      final result = await useCase.execute(NoParams.instance);

      expect(result.isSuccess, isTrue);
      verify(repo.mute()).called(1);
    });
  });

  // ─── SetInputUseCase ─────────────────────────────────────────────────────

  group('SetInputUseCase', () {
    late SetInputUseCase useCase;

    setUp(() => useCase = SetInputUseCase(repo));

    test('calls repo.setInput with correct input', () async {
      when(repo.setInput(SherwoodInput.cd))
          .thenAnswer((_) async => voidSuccess);

      final result = await useCase.execute(SherwoodInput.cd);

      expect(result.isSuccess, isTrue);
      verify(repo.setInput(SherwoodInput.cd)).called(1);
    });

    test('passes through all inputs', () async {
      for (final input in SherwoodInput.values) {
        when(repo.setInput(input)).thenAnswer((_) async => voidSuccess);

        final result = await useCase.execute(input);

        expect(result.isSuccess, isTrue, reason: 'failed for $input');
      }
    });

    test('propagates Failure when repo fails', () async {
      when(repo.setInput(SherwoodInput.tuner))
          .thenAnswer((_) async => const Failure('IR send failed'));

      final result = await useCase.execute(SherwoodInput.tuner);

      expect(result.isFailure, isTrue);
    });
  });

  // ─── SetSurroundModeUseCase ───────────────────────────────────────────────

  group('SetSurroundModeUseCase', () {
    late SetSurroundModeUseCase useCase;

    setUp(() => useCase = SetSurroundModeUseCase(repo));

    test('calls repo.setSurroundMode with correct mode', () async {
      when(repo.setSurroundMode(SherwoodSurroundMode.heavy))
          .thenAnswer((_) async => voidSuccess);

      final result = await useCase.execute(SherwoodSurroundMode.heavy);

      expect(result.isSuccess, isTrue);
      verify(repo.setSurroundMode(SherwoodSurroundMode.heavy)).called(1);
    });

    test('passes through all surround modes', () async {
      for (final mode in SherwoodSurroundMode.values) {
        when(repo.setSurroundMode(mode))
            .thenAnswer((_) async => voidSuccess);

        final result = await useCase.execute(mode);

        expect(result.isSuccess, isTrue, reason: 'failed for $mode');
      }
    });
  });
}
