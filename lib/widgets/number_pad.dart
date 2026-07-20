import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// A phone-style number pad: digits 1–9, with draft / undo / pause on the last row.
class NumberPad extends StatelessWidget {
  final ValueChanged<int> onNumberTap;
  final VoidCallback onUndo;
  final VoidCallback onPauseToggle;
  final VoidCallback onDraftToggle;
  final bool draftMode;
  final bool paused;
  final bool canUndo;

  const NumberPad({
    super.key,
    required this.onNumberTap,
    required this.onUndo,
    required this.onPauseToggle,
    required this.onDraftToggle,
    required this.draftMode,
    required this.paused,
    required this.canUndo,
  });

  @override
  Widget build(BuildContext context) {
    const gap = 8.0;
    final rows = <List<Widget>>[
      [
        for (final n in [1, 2, 3])
          _PadButton(label: '$n', onTap: () => onNumberTap(n)),
      ],
      [
        for (final n in [4, 5, 6])
          _PadButton(label: '$n', onTap: () => onNumberTap(n)),
      ],
      [
        for (final n in [7, 8, 9])
          _PadButton(label: '$n', onTap: () => onNumberTap(n)),
      ],
      [
        _PadButton(
          icon: Icons.edit_outlined,
          selected: draftMode,
          onTap: onDraftToggle,
        ),
        _PadButton(
          icon: Icons.undo,
          onTap: onUndo,
          enabled: canUndo,
        ),
        _PadButton(
          icon: paused ? Icons.play_arrow : Icons.pause,
          selected: paused,
          onTap: onPauseToggle,
        ),
      ],
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) const SizedBox(height: gap),
          Row(
            children: [
              for (var j = 0; j < rows[i].length; j++) ...[
                if (j > 0) const SizedBox(width: gap),
                Expanded(child: rows[i][j]),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _PadButton extends StatelessWidget {
  final String? label;
  final IconData? icon;
  final VoidCallback onTap;
  final bool selected;
  final bool enabled;

  const _PadButton({
    this.label,
    this.icon,
    required this.onTap,
    this.selected = false,
    this.enabled = true,
  }) : assert(label != null || icon != null);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final bg = !enabled
        ? colors.surfaceContainerHighest
        : selected
            ? colors.primary
            : colors.primaryContainer;
    final fg = !enabled
        ? colors.onSurface.withOpacity(0.35)
        : selected
            ? colors.onPrimary
            : colors.onPrimaryContainer;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          height: 48,
          child: Center(
            child: icon != null
                ? Icon(icon, color: fg, size: 22)
                : Text(
                    label!,
                    style: GoogleFonts.outfit(
                      fontSize: 22,
                      fontWeight: FontWeight.w300,
                      color: fg,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
