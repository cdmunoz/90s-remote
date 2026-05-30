import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/result.dart';
import '../../../infrastructure/broadlink/broadlink_client.dart';
import '../../../infrastructure/broadlink/broadlink_error.dart';
import '../domain/models/device_config.dart';

// Custom name to avoid collision with Flutter's built-in ConnectionState.
enum BroadlinkConnectionState { idle, testing, connected, error }

class SettingsViewModel extends ChangeNotifier {
  /// [liveClient] is the shared BroadlinkClient used by all device repositories.
  /// Updating the IP here also updates the live client so changes take effect
  /// immediately without restarting the app.
  SettingsViewModel(this._prefs, this._liveClient) {
    _load();
  }

  final SharedPreferences _prefs;
  final BroadlinkClient _liveClient;
  static const _keyIp = 'broadlink_ip';

  DeviceConfig _config =
      const DeviceConfig(broadlinkIp: DeviceConfig.defaultIp);
  BroadlinkConnectionState _connectionState = BroadlinkConnectionState.idle;
  String? _errorMessage;

  DeviceConfig get config => _config;
  BroadlinkConnectionState get connectionState => _connectionState;
  String? get errorMessage => _errorMessage;
  bool get isTesting => _connectionState == BroadlinkConnectionState.testing;

  void _load() {
    final ip = _prefs.getString(_keyIp);
    if (ip != null && ip.isNotEmpty) {
      _config = DeviceConfig(broadlinkIp: ip);
    }
  }

  Future<void> saveIp(String ip) async {
    await _prefs.setString(_keyIp, ip);
    _config = _config.copyWith(broadlinkIp: ip);
    // Update the live shared client so repositories use the new IP immediately.
    _liveClient
      ..host = ip
      ..resetAuth();
    notifyListeners();
  }

  Future<void> testConnection() async {
    _connectionState = BroadlinkConnectionState.testing;
    _errorMessage = null;
    notifyListeners();

    // Test against the live client (same instance used by all repositories).
    final result = await _liveClient.authenticate();

    if (result is Failure) {
      _connectionState = BroadlinkConnectionState.error;
      _errorMessage = localizeFailure(result);
    } else {
      _connectionState = BroadlinkConnectionState.connected;
    }
    notifyListeners();
  }
}
