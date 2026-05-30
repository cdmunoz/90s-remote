import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'features/settings/presentation/settings_view_model.dart';
import 'features/sherwood/data/sherwood_repository_impl.dart';
import 'features/sherwood/domain/use_cases/mute_toggle_use_case.dart';
import 'features/sherwood/domain/use_cases/power_use_case.dart';
import 'features/sherwood/domain/use_cases/set_input_use_case.dart';
import 'features/sherwood/domain/use_cases/volume_down_use_case.dart';
import 'features/sherwood/domain/use_cases/volume_up_use_case.dart';
import 'features/sherwood/presentation/sherwood_view_model.dart';
import 'features/sony_cdp/data/sony_cdp_repository_impl.dart';
import 'features/sony_cdp/domain/use_cases/next_track_use_case.dart';
import 'features/sony_cdp/domain/use_cases/open_close_use_case.dart';
import 'features/sony_cdp/domain/use_cases/pause_use_case.dart';
import 'features/sony_cdp/domain/use_cases/play_use_case.dart';
import 'features/sony_cdp/domain/use_cases/prev_track_use_case.dart';
import 'features/sony_cdp/domain/use_cases/stop_use_case.dart';
import 'features/sony_cdp/presentation/sony_cdp_view_model.dart';
import 'generated/l10n.dart';
import 'infrastructure/broadlink/broadlink_client.dart';
import 'presentation/unified_remote_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(RemoteControlApp(prefs: prefs));
}

class RemoteControlApp extends StatelessWidget {
  const RemoteControlApp({super.key, required this.prefs});
  final SharedPreferences prefs;

  @override
  Widget build(BuildContext context) {
    final ip = prefs.getString('broadlink_ip') ?? '192.168.1.100';
    final broadlinkClient = BroadlinkClient(host: ip);

    final sherwoodRepo = SherwoodRepositoryImpl(broadlinkClient);
    final sonyRepo = SonyCdpRepositoryImpl(broadlinkClient);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SettingsViewModel(prefs, broadlinkClient),
        ),
        ChangeNotifierProvider(
          create: (_) => SherwoodViewModel(
            power: PowerUseCase(sherwoodRepo),
            volumeUp: VolumeUpUseCase(sherwoodRepo),
            volumeDown: VolumeDownUseCase(sherwoodRepo),
            muteToggle: MuteToggleUseCase(sherwoodRepo),
            setInput: SetInputUseCase(sherwoodRepo),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => SonyCdpViewModel(
            play: PlayUseCase(sonyRepo),
            pause: PauseUseCase(sonyRepo),
            stop: StopUseCase(sonyRepo),
            openClose: OpenCloseUseCase(sonyRepo),
            nextTrack: NextTrackUseCase(sonyRepo),
            prevTrack: PrevTrackUseCase(sonyRepo),
          ),
        ),
      ],
      child: MaterialApp(
        onGenerateTitle: (context) => S.of(context).appTitle,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: Colors.amber,
          useMaterial3: true,
        ),
        localizationsDelegates: const [
          S.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: S.delegate.supportedLocales,
        home: const UnifiedRemoteScreen(),
      ),
    );
  }
}
