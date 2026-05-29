import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../generated/l10n.dart';
import 'settings_view_model.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _ipController;

  @override
  void initState() {
    super.initState();
    final vm = context.read<SettingsViewModel>();
    _ipController = TextEditingController(text: vm.config.broadlinkIp);
  }

  @override
  void dispose() {
    _ipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.settingsScreenTitle)),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Consumer<SettingsViewModel>(
          builder: (context, vm, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                s.settingsBroadlinkSectionTitle,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                s.settingsBroadlinkDesc,
                style: const TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _ipController,
                decoration: InputDecoration(
                  labelText: s.settingsIpLabel,
                  hintText: '192.168.1.100',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.wifi),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: vm.isTesting
                    ? null
                    : () async {
                        await vm.saveIp(_ipController.text.trim());
                        await vm.testConnection();
                      },
                child: vm.isTesting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(s.settingsSaveAndTest),
              ),
              const SizedBox(height: 20),
              _ConnectionStatus(
                state: vm.connectionState,
                error: vm.errorMessage,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConnectionStatus extends StatelessWidget {
  const _ConnectionStatus({required this.state, this.error});
  final BroadlinkConnectionState state;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return switch (state) {
      BroadlinkConnectionState.idle => const SizedBox.shrink(),
      BroadlinkConnectionState.testing => Row(
          children: [
            const CircularProgressIndicator(strokeWidth: 2),
            const SizedBox(width: 12),
            Text(s.settingsConnecting),
          ],
        ),
      BroadlinkConnectionState.connected => Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.green),
            const SizedBox(width: 8),
            Text(
              s.settingsConnected,
              style: const TextStyle(color: Colors.green),
            ),
          ],
        ),
      BroadlinkConnectionState.error => Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.red),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                error ?? s.settingsUnknownError,
                style: const TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
    };
  }
}
