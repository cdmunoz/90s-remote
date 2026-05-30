import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/command_state.dart';
import '../features/settings/presentation/settings_view_model.dart';
import '../features/sherwood/domain/models/sherwood_input.dart';
import '../features/sherwood/presentation/sherwood_view_model.dart';
import '../features/sony_cdp/presentation/sony_cdp_view_model.dart';
import '../generated/l10n.dart';

class UnifiedRemoteScreen extends StatelessWidget {
  const UnifiedRemoteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: scheme.surfaceContainerLowest,
      appBar: AppBar(
        backgroundColor: scheme.surfaceContainerLowest,
        scrolledUnderElevation: 1,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.appTitle,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              'Classic Remote',
              style: TextStyle(fontSize: 11, color: scheme.outline),
            ),
          ],
        ),
        actions: [
          Consumer<SherwoodViewModel>(
            builder: (_, vm, __) =>
                _StatusDot(state: vm.state, color: scheme.primary),
          ),
          Consumer<SonyCdpViewModel>(
            builder: (_, vm, __) =>
                _StatusDot(state: vm.state, color: scheme.tertiary),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Configuración',
            onPressed: () => _openSettings(context),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: const SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16, 8, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SherwoodCard(),
            SizedBox(height: 12),
            _SonyCard(),
          ],
        ),
      ),
    );
  }

  void _openSettings(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => ChangeNotifierProvider.value(
        value: context.read<SettingsViewModel>(),
        child: const _SettingsSheet(),
      ),
    );
  }
}

// ── Sherwood card ─────────────────────────────────────────────────────────────

class _SherwoodCard extends StatelessWidget {
  const _SherwoodCard();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final s = S.of(context);

    return Card(
      elevation: 0,
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: scheme.outlineVariant, width: 0.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Consumer<SherwoodViewModel>(
          builder: (_, vm, __) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ───────────────────────────────────────────────────
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.speaker_rounded,
                      size: 18,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.homeSherwoodTitle,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurface,
                        ),
                      ),
                      Text(
                        vm.currentInput?.label ?? 'Standby',
                        style: TextStyle(fontSize: 11, color: scheme.outline),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // ── Power + Mute ──────────────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: vm.isBusy ? null : vm.onPower,
                      icon: const Icon(Icons.power_settings_new, size: 18),
                      label: Text(s.sherwoodPower),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: vm.isBusy ? null : vm.onMuteToggle,
                      icon: const Icon(Icons.volume_off_rounded, size: 18),
                      label: Text(s.sherwoodMute),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // ── Volume ────────────────────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: vm.isBusy ? null : vm.onVolumeDown,
                      icon: const Icon(Icons.volume_down_rounded, size: 18),
                      label: Text(s.sherwoodVolDown),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: vm.isBusy ? null : vm.onVolumeUp,
                      icon: const Icon(Icons.volume_up_rounded, size: 18),
                      label: Text(s.sherwoodVolUp),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // ── Input selector ────────────────────────────────────────────
              Text(
                s.sherwoodSectionInput,
                style: TextStyle(
                  fontSize: 11,
                  color: scheme.outline,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: SherwoodInput.values.map((input) {
                  final selected = vm.currentInput == input;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: _InputChip(
                        label: input.label,
                        selected: selected,
                        onTap: vm.isBusy ? null : () => vm.onSetInput(input),
                      ),
                    ),
                  );
                }).toList(),
              ),

              // ── Error ─────────────────────────────────────────────────────
              if (vm.state == CommandState.error &&
                  vm.errorMessage != null) ...[
                const SizedBox(height: 12),
                _ErrorBanner(message: vm.errorMessage!),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ── Sony card ─────────────────────────────────────────────────────────────────

class _SonyCard extends StatelessWidget {
  const _SonyCard();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final s = S.of(context);

    return Card(
      elevation: 0,
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: scheme.outlineVariant, width: 0.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Consumer<SonyCdpViewModel>(
          builder: (_, vm, __) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ───────────────────────────────────────────────────
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: scheme.tertiaryContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.album_rounded,
                      size: 18,
                      color: scheme.onTertiaryContainer,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    s.homeSonyTitle,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // ── Main transport ────────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _TransportButton(
                    icon: Icons.skip_previous_rounded,
                    label: s.sonyCdpPrev,
                    onTap: vm.isBusy ? null : vm.onPrevTrack,
                    diameter: 54,
                  ),
                  const SizedBox(width: 20),
                  _TransportButton(
                    icon: Icons.play_arrow_rounded,
                    label: s.sonyCdpPlay,
                    onTap: vm.isBusy ? null : vm.onPlay,
                    diameter: 70,
                    accent: true,
                  ),
                  const SizedBox(width: 20),
                  _TransportButton(
                    icon: Icons.skip_next_rounded,
                    label: s.sonyCdpNext,
                    onTap: vm.isBusy ? null : vm.onNextTrack,
                    diameter: 54,
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // ── Secondary controls ────────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: vm.isBusy ? null : vm.onPause,
                      icon: const Icon(Icons.pause_rounded, size: 18),
                      label: Text(s.sonyCdpPause),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: vm.isBusy ? null : vm.onStop,
                      icon: const Icon(Icons.stop_rounded, size: 18),
                      label: Text(s.sonyCdpStop),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                      ),
                    ),
                  ),
                ],
              ),

              // ── Error ─────────────────────────────────────────────────────
              if (vm.state == CommandState.error &&
                  vm.errorMessage != null) ...[
                const SizedBox(height: 12),
                _ErrorBanner(message: vm.errorMessage!),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ── Transport button ──────────────────────────────────────────────────────────

class _TransportButton extends StatelessWidget {
  const _TransportButton({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.diameter,
    this.accent = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final double diameter;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = accent ? scheme.tertiaryContainer : scheme.surfaceContainerHigh;
    final fg = accent ? scheme.onTertiaryContainer : scheme.onSurfaceVariant;
    final disabledFg = fg.withValues(alpha: 0.38);

    return Column(
      children: [
        Material(
          color: bg,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: diameter,
              height: diameter,
              child: Icon(
                icon,
                size: diameter * 0.5,
                color: onTap == null ? disabledFg : fg,
              ),
            ),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: TextStyle(fontSize: 10, color: scheme.outline),
        ),
      ],
    );
  }
}

// ── Input chip ────────────────────────────────────────────────────────────────

class _InputChip extends StatelessWidget {
  const _InputChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: selected ? scheme.primaryContainer : scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: selected ? scheme.primary : Colors.transparent,
          width: 0.5,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                color: selected
                    ? scheme.onPrimaryContainer
                    : scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Status dot ────────────────────────────────────────────────────────────────

class _StatusDot extends StatelessWidget {
  const _StatusDot({required this.state, required this.color});

  final CommandState state;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (state == CommandState.idle) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: switch (state) {
        CommandState.sending => SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(strokeWidth: 2, color: color),
          ),
        CommandState.success =>
          Icon(Icons.check_circle_outline, size: 16, color: color),
        CommandState.error => Icon(
            Icons.error_outline,
            size: 16,
            color: Theme.of(context).colorScheme.error,
          ),
        CommandState.idle => const SizedBox.shrink(),
      },
    );
  }
}

// ── Error banner ──────────────────────────────────────────────────────────────

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, size: 16, color: scheme.onErrorContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 12,
                color: scheme.onErrorContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Settings sheet ────────────────────────────────────────────────────────────

class _SettingsSheet extends StatefulWidget {
  const _SettingsSheet();

  @override
  State<_SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<_SettingsSheet> {
  late final TextEditingController _ipController;

  @override
  void initState() {
    super.initState();
    _ipController = TextEditingController(
      text: context.read<SettingsViewModel>().config.broadlinkIp,
    );
  }

  @override
  void dispose() {
    _ipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final s = S.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        16,
        24,
        MediaQuery.of(context).viewInsets.bottom + 32,
      ),
      child: Consumer<SettingsViewModel>(
        builder: (_, vm, __) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: scheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text(
              s.settingsScreenTitle,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              s.settingsBroadlinkDesc,
              style: TextStyle(fontSize: 13, color: scheme.outline),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _ipController,
              decoration: InputDecoration(
                labelText: s.settingsIpLabel,
                hintText: '192.168.1.100',
                prefixIcon: const Icon(Icons.wifi_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: vm.isTesting
                  ? null
                  : () async {
                      await vm.saveIp(_ipController.text.trim());
                      await vm.testConnection();
                    },
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: vm.isTesting
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(s.settingsSaveAndTest),
            ),
            const SizedBox(height: 12),
            _ConnectionFeedback(
              state: vm.connectionState,
              error: vm.errorMessage,
            ),
          ],
        ),
      ),
    );
  }
}

class _ConnectionFeedback extends StatelessWidget {
  const _ConnectionFeedback({required this.state, this.error});

  final BroadlinkConnectionState state;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final s = S.of(context);

    return switch (state) {
      BroadlinkConnectionState.idle => const SizedBox.shrink(),
      BroadlinkConnectionState.testing => Row(
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: scheme.primary,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              s.settingsConnecting,
              style: TextStyle(fontSize: 13, color: scheme.outline),
            ),
          ],
        ),
      BroadlinkConnectionState.connected => Row(
          children: [
            Icon(Icons.check_circle_outline, size: 18, color: scheme.primary),
            const SizedBox(width: 8),
            Text(
              s.settingsConnected,
              style: TextStyle(fontSize: 13, color: scheme.primary),
            ),
          ],
        ),
      BroadlinkConnectionState.error => Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: scheme.errorContainer,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Icon(
                Icons.error_outline,
                size: 16,
                color: scheme.onErrorContainer,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  error ?? s.settingsUnknownError,
                  style:
                      TextStyle(fontSize: 12, color: scheme.onErrorContainer),
                ),
              ),
            ],
          ),
        ),
    };
  }
}
