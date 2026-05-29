import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

import '../../../core/result.dart';
import '../../../core/use_case.dart';
import '../../../infrastructure/broadlink/broadlink_error.dart';
import '../domain/models/sherwood_input.dart';
import '../domain/models/sherwood_surround_mode.dart';
import '../domain/use_cases/mute_toggle_use_case.dart';
import '../domain/use_cases/power_use_case.dart';
import '../domain/use_cases/set_input_use_case.dart';
import '../domain/use_cases/set_surround_mode_use_case.dart';
import '../domain/use_cases/volume_down_use_case.dart';
import '../domain/use_cases/volume_up_use_case.dart';

enum CommandState { idle, sending, success, error }

class SherwoodViewModel extends ChangeNotifier {
  SherwoodViewModel({
    required PowerUseCase power,
    required VolumeUpUseCase volumeUp,
    required VolumeDownUseCase volumeDown,
    required MuteToggleUseCase muteToggle,
    required SetInputUseCase setInput,
    required SetSurroundModeUseCase setSurroundMode,
  })  : _power = power,
        _volumeUp = volumeUp,
        _volumeDown = volumeDown,
        _muteToggle = muteToggle,
        _setInput = setInput,
        _setSurroundMode = setSurroundMode;

  final PowerUseCase _power;
  final VolumeUpUseCase _volumeUp;
  final VolumeDownUseCase _volumeDown;
  final MuteToggleUseCase _muteToggle;
  final SetInputUseCase _setInput;
  final SetSurroundModeUseCase _setSurroundMode;

  CommandState _state = CommandState.idle;
  String? _errorMessage;
  SherwoodInput? _currentInput;
  SherwoodSurroundMode? _currentMode;

  CommandState get state => _state;

  String? get errorMessage => _errorMessage;

  SherwoodInput? get currentInput => _currentInput;

  SherwoodSurroundMode? get currentMode => _currentMode;

  bool get isBusy => _state == CommandState.sending;

  Future<void> onPower() => _run(() => _power.execute(NoParams.instance));

  Future<void> onVolumeUp() => _run(() => _volumeUp.execute(NoParams.instance));

  Future<void> onVolumeDown() =>
      _run(() => _volumeDown.execute(NoParams.instance));

  Future<void> onMuteToggle() =>
      _run(() => _muteToggle.execute(NoParams.instance));

  Future<void> onSetInput(SherwoodInput input) async {
    final result = await _runWithResult(() => _setInput.execute(input));
    if (result) _currentInput = input;
  }

  Future<void> onSetSurroundMode(SherwoodSurroundMode mode) async {
    final result = await _runWithResult(() => _setSurroundMode.execute(mode));
    if (result) _currentMode = mode;
  }

  // ── Internal helpers ──────────────────────────────────────────────────────

  Future<void> _run(Future<dynamic> Function() action) async {
    await _runWithResult(action);
  }

  /// Executes an action, updates state, and returns true if it succeeded.
  Future<bool> _runWithResult(Future<dynamic> Function() action) async {
    _setState(CommandState.sending);
    final result = await action();
    if (result is Failure) {
      _errorMessage = localizeFailure(result);
      // TODO(debug): remove once Sherwood CD path is verified.
      developer.log(
        'Failure code=${result.code} detail=${result.detail} message="${result.message}"',
        name: 'sherwood',
      );
      _setState(CommandState.error);
      _scheduleIdleReset();
      return false;
    }
    _setState(CommandState.success);
    _scheduleIdleReset();
    return true;
  }

  void _setState(CommandState s) {
    _state = s;
    notifyListeners();
  }

  void _scheduleIdleReset() {
    // Longer delay on error so the user can actually read the banner.
    final delay = _state == CommandState.error
        ? const Duration(seconds: 6)
        : const Duration(seconds: 2);
    Future.delayed(delay, () {
      _state = CommandState.idle;
      _errorMessage = null;
      notifyListeners();
    });
  }
}
