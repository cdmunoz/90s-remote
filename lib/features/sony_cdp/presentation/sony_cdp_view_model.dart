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

  Future<void> onPlay() => _run(() => _play.execute(NoParams.instance));
  Future<void> onPause() => _run(() => _pause.execute(NoParams.instance));
  Future<void> onStop() => _run(() => _stop.execute(NoParams.instance));
  Future<void> onOpenClose() =>
      _run(() => _openClose.execute(NoParams.instance));
  Future<void> onNextTrack() =>
      _run(() => _nextTrack.execute(NoParams.instance));
  Future<void> onPrevTrack() =>
      _run(() => _prevTrack.execute(NoParams.instance));

  Future<void> _run(Future<dynamic> Function() action) async {
    _setState(CommandState.sending);
    final result = await action();
    if (result is Failure) {
      _errorMessage = localizeFailure(result);
      _setState(CommandState.error);
    } else {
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
