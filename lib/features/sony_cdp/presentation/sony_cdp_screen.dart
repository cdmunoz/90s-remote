import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:remote_control/core/command_state.dart';

import '../../../generated/l10n.dart';
import 'sony_cdp_view_model.dart';

class SonyCdpScreen extends StatelessWidget {
  const SonyCdpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(s.sonyCdpScreenTitle),
        actions: [
          Consumer<SonyCdpViewModel>(
            builder: (_, vm, __) => _StatusIcon(state: vm.state),
          ),
        ],
      ),
      body: Consumer<SonyCdpViewModel>(
        builder: (context, vm, _) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Open / Close ─────────────────────────────────────────────
              _RemoteButton(
                icon: Icons.eject,
                label: s.sonyCdpOpenClose,
                onTap: vm.isBusy ? null : vm.onOpenClose,
                isWide: true,
              ),
              const SizedBox(height: 32),

              // ── Main transport controls ───────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _RemoteButton(
                    icon: Icons.skip_previous,
                    label: s.sonyCdpPrev,
                    onTap: vm.isBusy ? null : vm.onPrevTrack,
                  ),
                  const SizedBox(width: 12),
                  _RemoteButton(
                    icon: Icons.play_arrow,
                    label: s.sonyCdpPlay,
                    color: Colors.green.shade700,
                    onTap: vm.isBusy ? null : vm.onPlay,
                    large: true,
                  ),
                  const SizedBox(width: 12),
                  _RemoteButton(
                    icon: Icons.skip_next,
                    label: s.sonyCdpNext,
                    onTap: vm.isBusy ? null : vm.onNextTrack,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _RemoteButton(
                    icon: Icons.pause,
                    label: s.sonyCdpPause,
                    onTap: vm.isBusy ? null : vm.onPause,
                  ),
                  const SizedBox(width: 12),
                  _RemoteButton(
                    icon: Icons.stop,
                    label: s.sonyCdpStop,
                    color: Colors.red.shade700,
                    onTap: vm.isBusy ? null : vm.onStop,
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ── Error feedback ───────────────────────────────────────────
              if (vm.state == CommandState.error && vm.errorMessage != null)
                _ErrorBanner(message: vm.errorMessage!),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Auxiliary widgets ──────────────────────────────────────────────────────

class _RemoteButton extends StatelessWidget {
  const _RemoteButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
    this.large = false,
    this.isWide = false,
  });
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color? color;
  final bool large;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? Theme.of(context).colorScheme.primary;
    final size = large ? 48.0 : 32.0;

    Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: size, color: effectiveColor),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: effectiveColor,
            fontSize: large ? 15 : 13,
          ),
        ),
      ],
    );

    Widget button = Material(
      color: effectiveColor.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: large ? 28 : 20,
            vertical: large ? 24 : 18,
          ),
          child: content,
        ),
      ),
    );

    return isWide ? SizedBox(width: double.infinity, child: button) : button;
  }
}

class _StatusIcon extends StatelessWidget {
  const _StatusIcon({required this.state});
  final CommandState state;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 12),
        child: switch (state) {
          CommandState.sending => const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            ),
          CommandState.success =>
            const Icon(Icons.check_circle, color: Colors.greenAccent),
          CommandState.error =>
            const Icon(Icons.error_outline, color: Colors.redAccent),
          CommandState.idle => const SizedBox.shrink(),
        },
      );
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.red.shade200),
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: Colors.red, fontSize: 13),
              ),
            ),
          ],
        ),
      );
}
