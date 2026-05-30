import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

import '../../../core/result.dart';
import '../../../core/use_case.dart';
import '../../../infrastructure/broadlink/broadlink_error.dart';
import '../domain/use_cases/next_track_use_case.dart';
import '../domain/use_cases/open_close_use_case.dart';
import '../domain/use_cases/pause_use_case.dart';
import '../domain/use_cases/play_use_case.dart';
import '../domain/use_cases/prev_track_use_case.dart';
import '../domain/use_cases/stop_use_case.dart';

enum CommandState { idle, sending, success, error }

class SonyCdpViewModel extends ChangeNotifier {
  SonyCdpViewModel({
    required PlayUseCase play,
    required PauseUseCase pause,
    required StopUseCase stop,
    required OpenCloseUseCase openClose,
    required NextTrackUseCase nextTrack,
    required PrevTrackUseCase prevTrack,
  })  : _play = play,
        _pause = pause,
        _stop = stop,
        _openClose = openClose,
        _nextTrack = nextTrack,
        _prevTrack = prevTrack;

  final PlayUseCase _play;
  final PauseUseCase _pause;
  final StopUseCase _stop;
  final OpenCloseUseCase _openClose;
  final NextTrackUseCase _nextTrack;
  final PrevTrackUseCase _prevTrack;

  CommandState _state = CommandState.idle;
  String? _errorMessage;

  CommandState get state => _state;
  String? get errorMessage => _errorMessage;
  bool get isBusy => _state == CommandState.sending;

  Future<void> onPlay() =>
      _run('play', () => _play.execute(NoParams.instance));
  Future<void> onPause() =>
      _run('pause', () => _pause.execute(NoParams.instance));
  Future<void> onStop() =>
      _run('stop', () => _stop.execute(NoParams.instance));
  Future<void> onOpenClose() =>
      _run('openClose', () => _openClose.execute(NoParams.instance));
  Future<void> onNextTrack() =>
      _run('nextTrack', () => _nextTrack.execute(NoParams.instance));
  Future<void> onPrevTrack() =>
      _run('prevTrack', () => _prevTrack.execute(NoParams.instance));

  Future<void> _run(String command, Future<dynamic> Function() action) async {
    // TODO(debug): remove once Sony CDP play/stop are verified.
    developer.log('command "$command" → sending', name: 'sony_cdp');
    _setState(CommandState.sending);
    final result = await action();
    if (result is Failure) {
      _errorMessage = localizeFailure(result);
      // TODO(debug): remove once Sony CDP play/stop are verified.
      developer.log(
        'command "$command" ← FAILURE code=${result.code} '
        'detail=${result.detail} message="${result.message}"',
        name: 'sony_cdp',
      );
      _setState(CommandState.error);
    } else {
      // TODO(debug): remove once Sony CDP play/stop are verified.
      developer.log('command "$command" ← success', name: 'sony_cdp');
      _setState(CommandState.success);
    }
    _scheduleIdleReset();
  }

  void _setState(CommandState s) {
    _state = s;
    notifyListeners();
  }

  void _scheduleIdleReset() {
    Future.delayed(const Duration(seconds: 2), () {
      _state = CommandState.idle;
      _errorMessage = null;
      notifyListeners();
    });
  }
}
