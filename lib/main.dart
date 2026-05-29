import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'features/settings/presentation/settings_screen.dart';
import 'features/settings/presentation/settings_view_model.dart';
import 'features/sherwood/data/sherwood_repository_impl.dart';
import 'features/sherwood/domain/use_cases/mute_toggle_use_case.dart';
import 'features/sherwood/domain/use_cases/power_use_case.dart';
import 'features/sherwood/domain/use_cases/set_input_use_case.dart';
import 'features/sherwood/domain/use_cases/volume_down_use_case.dart';
import 'features/sherwood/domain/use_cases/volume_up_use_case.dart';
import 'features/sherwood/presentation/sherwood_screen.dart';
import 'features/sherwood/presentation/sherwood_view_model.dart';
import 'features/sony_cdp/data/sony_cdp_repository_impl.dart';
import 'features/sony_cdp/domain/use_cases/next_track_use_case.dart';
import 'features/sony_cdp/domain/use_cases/open_close_use_case.dart';
import 'features/sony_cdp/domain/use_cases/pause_use_case.dart';
import 'features/sony_cdp/domain/use_cases/play_use_case.dart';
import 'features/sony_cdp/domain/use_cases/prev_track_use_case.dart';
import 'features/sony_cdp/domain/use_cases/stop_use_case.dart';
import 'features/sony_cdp/presentation/sony_cdp_screen.dart';
import 'features/sony_cdp/presentation/sony_cdp_view_model.dart';
import 'generated/l10n.dart';
import 'infrastructure/broadlink/broadlink_client.dart';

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
    // Read the saved IP (or use default) to build the Broadlink client.
    final ip = prefs.getString('broadlink_ip') ?? '192.168.1.100';
    final broadlinkClient = BroadlinkClient(host: ip);

    // Repositories
    final sherwoodRepo = SherwoodRepositoryImpl(broadlinkClient);
    final sonyRepo = SonyCdpRepositoryImpl(broadlinkClient);

    return MultiProvider(
      providers: [
        // Settings
        ChangeNotifierProvider(
          create: (_) => SettingsViewModel(prefs),
        ),
        // Sherwood
        ChangeNotifierProvider(
          create: (_) => SherwoodViewModel(
            power: PowerUseCase(sherwoodRepo),
            volumeUp: VolumeUpUseCase(sherwoodRepo),
            volumeDown: VolumeDownUseCase(sherwoodRepo),
            muteToggle: MuteToggleUseCase(sherwoodRepo),
            setInput: SetInputUseCase(sherwoodRepo),
          ),
        ),
        // Sony CDP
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
          colorSchemeSeed: Colors.indigo,
          useMaterial3: true,
        ),
        localizationsDelegates: const [
          S.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: S.delegate.supportedLocales,
        home: const HomeScreen(),
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(s.appTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 16),
            _DeviceCard(
              title: s.homeSherwoodTitle,
              subtitle: s.homeSherwoodSubtitle,
              icon: Icons.speaker,
              color: Colors.indigo,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const SherwoodScreen()),
              ),
            ),
            const SizedBox(height: 16),
            _DeviceCard(
              title: s.homeSonyTitle,
              subtitle: s.homeSonySubtitle,
              icon: Icons.album,
              color: Colors.teal,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const SonyCdpScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeviceCard extends StatelessWidget {
  const _DeviceCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 36),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey.shade400),
            ],
          ),
        ),
      ),
    );
  }
}
