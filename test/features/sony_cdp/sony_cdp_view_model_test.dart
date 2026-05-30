import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:remote_control/core/command_state.dart';
import 'package:remote_control/core/result.dart';
import 'package:remote_control/features/sony_cdp/domain/use_cases/next_track_use_case.dart';
import 'package:remote_control/features/sony_cdp/domain/use_cases/open_close_use_case.dart';
import 'package:remote_control/features/sony_cdp/domain/use_cases/pause_use_case.dart';
import 'package:remote_control/features/sony_cdp/domain/use_cases/play_use_case.dart';
import 'package:remote_control/features/sony_cdp/domain/use_cases/prev_track_use_case.dart';
import 'package:remote_control/features/sony_cdp/domain/use_cases/stop_use_case.dart';
import 'package:remote_control/features/sony_cdp/presentation/sony_cdp_view_model.dart';

import '../../mocks/mock_repositories.mocks.dart';

void main() {
  late MockSonyCdpRepository repo;
  late SonyCdpViewModel vm;

  setUp(() {
    provideDummy<VoidResult>(voidSuccess);
    repo = MockSonyCdpRepository();
    vm = SonyCdpViewModel(
      play: PlayUseCase(repo),
      pause: PauseUseCase(repo),
      stop: StopUseCase(repo),
      openClose: OpenCloseUseCase(repo),
      nextTrack: NextTrackUseCase(repo),
      prevTrack: PrevTrackUseCase(repo),
    );
  });

  tearDown(() => vm.dispose());

  // ─── Estado inicial ───────────────────────────────────────────────────────

  group('initial state', () {
    test('starts idle with no error', () {
      expect(vm.state, CommandState.idle);
      expect(vm.isBusy, isFalse);
      expect(vm.errorMessage, isNull);
    });
  });

  // ─── Play ─────────────────────────────────────────────────────────────────

  group('onPlay', () {
    test('goes sending → success on OK', () async {
      when(repo.play()).thenAnswer((_) async => voidSuccess);

      final states = <CommandState>[];
      vm.addListener(() => states.add(vm.state));

      await vm.onPlay();

      expect(
        states,
        containsAllInOrder([CommandState.sending, CommandState.success]),
      );
      verify(repo.play()).called(1);
    });

    test('goes sending → error on Failure', () async {
      when(repo.play()).thenAnswer((_) async => const Failure('IR send error'));

      await vm.onPlay();

      expect(vm.state, CommandState.error);
      expect(vm.errorMessage, equals('IR send error'));
    });

    test('isBusy is true while awaiting', () async {
      bool wasBusy = false;
      when(repo.play()).thenAnswer((_) async {
        wasBusy = vm.isBusy;
        return voidSuccess;
      });

      await vm.onPlay();

      expect(wasBusy, isTrue);
    });
  });

  // ─── Pause ────────────────────────────────────────────────────────────────

  group('onPause', () {
    test('succeeds and calls repo.pause()', () async {
      when(repo.pause()).thenAnswer((_) async => voidSuccess);

      await vm.onPause();

      expect(vm.state, CommandState.success);
      verify(repo.pause()).called(1);
    });

    test('errors when repo.pause() fails', () async {
      when(repo.pause())
          .thenAnswer((_) async => const Failure('network timeout'));

      await vm.onPause();

      expect(vm.state, CommandState.error);
      expect(vm.errorMessage, equals('network timeout'));
    });
  });

  // ─── Stop ─────────────────────────────────────────────────────────────────

  group('onStop', () {
    test('succeeds and calls repo.stop()', () async {
      when(repo.stop()).thenAnswer((_) async => voidSuccess);

      await vm.onStop();

      expect(vm.state, CommandState.success);
      verify(repo.stop()).called(1);
    });
  });

  // ─── Open / Close ─────────────────────────────────────────────────────────

  group('onOpenClose', () {
    test('succeeds and calls repo.openClose()', () async {
      when(repo.openClose()).thenAnswer((_) async => voidSuccess);

      await vm.onOpenClose();

      expect(vm.state, CommandState.success);
      verify(repo.openClose()).called(1);
    });

    test('shows error when repo.openClose() fails', () async {
      when(repo.openClose())
          .thenAnswer((_) async => const Failure('eject failed'));

      await vm.onOpenClose();

      expect(vm.state, CommandState.error);
      expect(vm.errorMessage, equals('eject failed'));
    });
  });

  // ─── Next / Prev Track ───────────────────────────────────────────────────

  group('onNextTrack', () {
    test('succeeds and calls repo.nextTrack()', () async {
      when(repo.nextTrack()).thenAnswer((_) async => voidSuccess);

      await vm.onNextTrack();

      expect(vm.state, CommandState.success);
      verify(repo.nextTrack()).called(1);
    });
  });

  group('onPrevTrack', () {
    test('succeeds and calls repo.prevTrack()', () async {
      when(repo.prevTrack()).thenAnswer((_) async => voidSuccess);

      await vm.onPrevTrack();

      expect(vm.state, CommandState.success);
      verify(repo.prevTrack()).called(1);
    });
  });

  // ─── Notificaciones ───────────────────────────────────────────────────────

  group('notifyListeners', () {
    test('emits at least 2 notifications per command (sending + result)',
        () async {
      when(repo.play()).thenAnswer((_) async => voidSuccess);

      int count = 0;
      vm.addListener(() => count++);

      await vm.onPlay();

      expect(count, greaterThanOrEqualTo(2));
    });
  });
}
