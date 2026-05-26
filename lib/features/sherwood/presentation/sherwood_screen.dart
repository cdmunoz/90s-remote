import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../generated/l10n.dart';
import '../domain/models/sherwood_input.dart';
import '../domain/models/sherwood_surround_mode.dart';
import 'sherwood_view_model.dart';

class SherwoodScreen extends StatelessWidget {
  const SherwoodScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(s.sherwoodScreenTitle),
        actions: [
          Consumer<SherwoodViewModel>(
            builder: (_, vm, __) => _StatusIcon(state: vm.state),
          ),
        ],
      ),
      body: Consumer<SherwoodViewModel>(
        builder: (context, vm, _) => SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Power + Mute ─────────────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: _RemoteButton(
                      icon: Icons.power_settings_new,
                      label: s.sherwoodPower,
                      color: Colors.red.shade700,
                      onTap: vm.isBusy ? null : () {},
                      // TODO: add power use case if required
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _RemoteButton(
                      icon: Icons.volume_off,
                      label: s.sherwoodMute,
                      onTap: vm.isBusy ? null : vm.onMuteToggle,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ── Volume ───────────────────────────────────────────────────
              _SectionLabel(s.sherwoodSectionVolume),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _RemoteButton(
                      icon: Icons.volume_down,
                      label: s.sherwoodVolDown,
                      onTap: vm.isBusy ? null : vm.onVolumeDown,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _RemoteButton(
                      icon: Icons.volume_up,
                      label: s.sherwoodVolUp,
                      onTap: vm.isBusy ? null : vm.onVolumeUp,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ── Input Selector ───────────────────────────────────────────
              _SectionLabel(s.sherwoodSectionInput),
              const SizedBox(height: 8),
              ...SherwoodInput.values.map(
                (input) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _InputButton(
                    input: input,
                    isSelected: vm.currentInput == input,
                    onTap: vm.isBusy ? null : () => vm.onSetInput(input),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // ── Surround Mode ────────────────────────────────────────────
              _SectionLabel(s.sherwoodSectionSurround),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: SherwoodSurroundMode.values
                    .map(
                      (mode) => _ModeChip(
                        mode: mode,
                        isSelected: vm.currentMode == mode,
                        onTap: vm.isBusy
                            ? null
                            : () => vm.onSetSurroundMode(mode),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 16),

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

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Colors.black54,
          letterSpacing: 0.5,
        ),
      );
}

class _RemoteButton extends StatelessWidget {
  const _RemoteButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? Theme.of(context).colorScheme.primary;
    return Material(
      color: effectiveColor.withOpacity(0.1),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            children: [
              Icon(icon, size: 28, color: effectiveColor),
              const SizedBox(height: 6),
              Text(label,
                  style: TextStyle(
                      fontWeight: FontWeight.w600, color: effectiveColor)),
            ],
          ),
        ),
      ),
    );
  }
}

class _InputButton extends StatelessWidget {
  const _InputButton({
    required this.input,
    required this.isSelected,
    required this.onTap,
  });
  final SherwoodInput input;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = isSelected
        ? Theme.of(context).colorScheme.primary
        : Colors.grey.shade200;
    final textColor = isSelected ? Colors.white : Colors.black87;

    return Material(
      color: color,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(Icons.input,
                  size: 20,
                  color: isSelected ? Colors.white70 : Colors.black38),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(input.label,
                        style: TextStyle(
                            fontWeight: FontWeight.bold, color: textColor)),
                    Text(input.description,
                        style: TextStyle(
                            fontSize: 12,
                            color: isSelected
                                ? Colors.white70
                                : Colors.black54)),
                  ],
                ),
              ),
              if (isSelected)
                const Icon(Icons.check, color: Colors.white, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({
    required this.mode,
    required this.isSelected,
    required this.onTap,
  });
  final SherwoodSurroundMode mode;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(mode.label),
      selected: isSelected,
      onSelected: onTap == null ? null : (_) => onTap!(),
      tooltip: mode.description,
    );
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
                  strokeWidth: 2, color: Colors.white),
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
                child: Text(message,
                    style: const TextStyle(color: Colors.red, fontSize: 13))),
          ],
        ),
      );
}
