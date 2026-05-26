import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:remote_control/core/result.dart';
import 'package:remote_control/core/use_case.dart';
import 'package:remote_control/features/sony_cdp/domain/use_cases/next_track_use_case.dart';
import 'package:remote_control/features/sony_cdp/domain/use_cases/open_close_use_case.dart';
import 'package:remote_control/features/sony_cdp/domain/use_cases/pause_use_case.dart';
import 'package:remote_control/features/sony_cdp/domain/use_cases/play_use_case.dart';
import 'package:remote_control/features/sony_cdp/domain/use_cases/prev_track_use_case.dart';
import 'package:remote_control/features/sony_cdp/domain/use_cases/stop_use_case.dart';

import '../../../mocks/mock_repositories.mocks.dart';

void main() {
  late MockSonyCdpRepository repo;

  setUp(() {
    provideDummy<VoidResult>(voidSuccess);
    repo = MockSonyCdpRepository();
  });

  // ─── PlayUseCase ──────────────────────────────────────────────────────────

  group('PlayUseCase', () {
    late PlayUseCase useCase;

    setUp(() => useCase = PlayUseCase(repo));

    test('returns success when repo.play() succeeds', () async {
      when(repo.play()).thenAnswer((_) async => voidSuccess);

      final result = await useCase.execute(NoParams.instance);

      expect(result.isSuccess, isTrue);
      verify(repo.play()).called(1);
    });

    test('propagates Failure from repo', () async {
      when(repo.play()).thenAnswer((_) async => const Failure('timeout'));

      final result = await useCase.execute(NoParams.instance);

      expect(result.isFailure, isTrue);
      result.when(
        success: (_) => fail('expected failure'),
        failure: (msg) => expect(msg, equals('timeout')),
      );
    });
  });

  // ─── PauseUseCase ─────────────────────────────────────────────────────────

  group('PauseUseCase', () {
    late PauseUseCase useCase;

    setUp(() => useCase = PauseUseCase(repo));

    test('calls repo.pause() and returns success', () async {
      when(repo.pause()).thenAnswer((_) async => voidSuccess);

      final result = await useCase.execute(NoParams.instance);

      expect(result.isSuccess, isTrue);
      verify(repo.pause()).called(1);
    });
  });

  // ─── StopUseCase ──────────────────────────────────────────────────────────

  group('StopUseCase', () {
    late StopUseCase useCase;

    setUp(() => useCase = StopUseCase(repo));

    test('calls repo.stop() and returns success', () async {
      when(repo.stop()).thenAnswer((_) async => voidSuccess);

      final result = await useCase.execute(NoParams.instance);

      expect(result.isSuccess, isTrue);
      verify(repo.stop()).called(1);
    });

    test('returns Failure when IR send fails', () async {
      when(repo.stop())
          .thenAnswer((_) async => const Failure('IR error'));

      final result = await useCase.execute(NoParams.instance);

      expect(result.isFailure, isTrue);
    });
  });

  // ─── OpenCloseUseCase ─────────────────────────────────────────────────────

  group('OpenCloseUseCase', () {
    late OpenCloseUseCase useCase;

    setUp(() => useCase = OpenCloseUseCase(repo));

    test('calls repo.openClose() and returns success', () async {
      when(repo.openClose()).thenAnswer((_) async => voidSuccess);

      final result = await useCase.execute(NoParams.instance);

      expect(result.isSuccess, isTrue);
      verify(repo.openClose()).called(1);
    });
  });

  // ─── NextTrackUseCase ─────────────────────────────────────────────────────

  group('NextTrackUseCase', () {
    late NextTrackUseCase useCase;

    setUp(() => useCase = NextTrackUseCase(repo));

    test('calls repo.nextTrack() and returns success', () async {
      when(repo.nextTrack()).thenAnswer((_) async => voidSuccess);

      final result = await useCase.execute(NoParams.instance);

      expect(result.isSuccess, isTrue);
      verify(repo.nextTrack()).called(1);
    });
  });

  // ─── PrevTrackUseCase ─────────────────────────────────────────────────────

  group('PrevTrackUseCase', () {
    late PrevTrackUseCase useCase;

    setUp(() => useCase = PrevTrackUseCase(repo));

    test('calls repo.prevTrack() and returns success', () async {
      when(repo.prevTrack()).thenAnswer((_) async => voidSuccess);

      final result = await useCase.execute(NoParams.instance);

      expect(result.isSuccess, isTrue);
      verify(repo.prevTrack()).called(1);
    });
  });
}
