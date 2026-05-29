import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:remote_control/core/result.dart';
import 'package:remote_control/features/sherwood/domain/models/sherwood_input.dart';
import 'package:remote_control/features/sherwood/domain/models/sherwood_surround_mode.dart';
import 'package:remote_control/features/sherwood/domain/use_cases/mute_toggle_use_case.dart';
import 'package:remote_control/features/sherwood/domain/use_cases/power_use_case.dart';
import 'package:remote_control/features/sherwood/domain/use_cases/set_input_use_case.dart';
import 'package:remote_control/features/sherwood/domain/use_cases/set_surround_mode_use_case.dart';
import 'package:remote_control/features/sherwood/domain/use_cases/volume_down_use_case.dart';
import 'package:remote_control/features/sherwood/domain/use_cases/volume_up_use_case.dart';
import 'package:remote_control/features/sherwood/presentation/sherwood_view_model.dart';

import '../../mocks/mock_repositories.mocks.dart';

void main() {
  late MockSherwoodRepository repo;
  late SherwoodViewModel vm;

  setUp(() {
    provideDummy<VoidResult>(voidSuccess);
    repo = MockSherwoodRepository();
    vm = SherwoodViewModel(
      power: PowerUseCase(repo),
      volumeUp: VolumeUpUseCase(repo),
      volumeDown: VolumeDownUseCase(repo),
      muteToggle: MuteToggleUseCase(repo),
      setInput: SetInputUseCase(repo),
      setSurroundMode: SetSurroundModeUseCase(repo),
    );
  });

  tearDown(() => vm.dispose());

  // ─── Estado inicial ───────────────────────────────────────────────────────

  group('initial state', () {
    test('starts idle', () {
      expect(vm.state, CommandState.idle);
      expect(vm.isBusy, isFalse);
      expect(vm.errorMessage, isNull);
      expect(vm.currentInput, isNull);
      expect(vm.currentMode, isNull);
    });
  });

  // ─── Volume Up ────────────────────────────────────────────────────────────

  group('onVolumeUp', () {
    test('goes sending → success on OK', () async {
      when(repo.volumeUp()).thenAnswer((_) async => voidSuccess);

      final states = <CommandState>[];
      vm.addListener(() => states.add(vm.state));

      await vm.onVolumeUp();

      expect(states, containsAllInOrder([CommandState.sending, CommandState.success]));
    });

    test('goes sending → error on Failure', () async {
      when(repo.volumeUp()).thenAnswer((_) async => const Failure('device unreachable'));

      await vm.onVolumeUp();

      expect(vm.state, CommandState.error);
      expect(vm.errorMessage, equals('device unreachable'));
    });

    test('isBusy is true while sending', () async {
      // Use a completer to pause the repo call mid-flight
      bool wasBusy = false;
      when(repo.volumeUp()).thenAnswer((_) async {
        wasBusy = vm.isBusy;
        return voidSuccess;
      });

      await vm.onVolumeUp();

      expect(wasBusy, isTrue);
    });
  });

  // ─── Volume Down ──────────────────────────────────────────────────────────

  group('onVolumeDown', () {
    test('succeeds and emits correct states', () async {
      when(repo.volumeDown()).thenAnswer((_) async => voidSuccess);

      final states = <CommandState>[];
      vm.addListener(() => states.add(vm.state));

      await vm.onVolumeDown();

      expect(states, containsAllInOrder([CommandState.sending, CommandState.success]));
      verify(repo.volumeDown()).called(1);
    });
  });

  // ─── Mute Toggle ──────────────────────────────────────────────────────────

  group('onMuteToggle', () {
    test('calls mute and reaches success', () async {
      when(repo.mute()).thenAnswer((_) async => voidSuccess);

      await vm.onMuteToggle();

      expect(vm.state, CommandState.success);
      verify(repo.mute()).called(1);
    });
  });

  // ─── Set Input ────────────────────────────────────────────────────────────

  group('onSetInput', () {
    test('updates currentInput on success', () async {
      when(repo.setInput(SherwoodInput.cd)).thenAnswer((_) async => voidSuccess);

      await vm.onSetInput(SherwoodInput.cd);

      expect(vm.currentInput, SherwoodInput.cd);
      expect(vm.state, CommandState.success);
    });

    test('does NOT update currentInput on failure', () async {
      when(repo.setInput(SherwoodInput.tuner)).thenAnswer((_) async => const Failure('IR failed'));

      await vm.onSetInput(SherwoodInput.tuner);

      expect(vm.currentInput, isNull);
      expect(vm.state, CommandState.error);
    });

    test('switches input correctly between calls', () async {
      when(repo.setInput(any)).thenAnswer((_) async => voidSuccess);

      await vm.onSetInput(SherwoodInput.cd);
      expect(vm.currentInput, SherwoodInput.cd);

      await vm.onSetInput(SherwoodInput.tvAux);
      expect(vm.currentInput, SherwoodInput.tvAux);
    });
  });

  // ─── Set Surround Mode ────────────────────────────────────────────────────

  group('onSetSurroundMode', () {
    test('updates currentMode on success', () async {
      when(repo.setSurroundMode(SherwoodSurroundMode.heavy)).thenAnswer((_) async => voidSuccess);

      await vm.onSetSurroundMode(SherwoodSurroundMode.heavy);

      expect(vm.currentMode, SherwoodSurroundMode.heavy);
      expect(vm.state, CommandState.success);
    });

    test('does NOT update currentMode on failure', () async {
      when(repo.setSurroundMode(SherwoodSurroundMode.soft))
          .thenAnswer((_) async => const Failure('timeout'));

      await vm.onSetSurroundMode(SherwoodSurroundMode.soft);

      expect(vm.currentMode, isNull);
      expect(vm.state, CommandState.error);
    });
  });

  // ─── Notificaciones ───────────────────────────────────────────────────────

  group('notifyListeners', () {
    test('notifies on each state change', () async {
      when(repo.volumeUp()).thenAnswer((_) async => voidSuccess);

      int notifyCount = 0;
      vm.addListener(() => notifyCount++);

      await vm.onVolumeUp();

      // Al menos sending + success
      expect(notifyCount, greaterThanOrEqualTo(2));
    });
  });
}
