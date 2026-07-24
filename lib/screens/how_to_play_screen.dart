import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../l10n/app_localizations.dart';

/// Basic Sudoku rules from the first three sections of Ajuda_Sudoku.md.
class HowToPlayScreen extends StatelessWidget {
  const HowToPlayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.howToTitle,
          style: GoogleFonts.outfit(fontWeight: FontWeight.w600),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          _Section(
            title: l10n.howToWhatIsTitle,
            children: [
              Text(
                l10n.howToWhatIsBody,
                style: _bodyStyle(colors),
              ),
              const SizedBox(height: 12),
              Text(l10n.howToObjective, style: _subtitleStyle(colors)),
              const SizedBox(height: 6),
              _Bullet(l10n.howToBulletFill),
              _Bullet(l10n.howToBulletRow),
              _Bullet(l10n.howToBulletCol),
              _Bullet(l10n.howToBulletBox),
            ],
          ),
          const SizedBox(height: 20),
          _Section(
            title: l10n.howToHowTitle,
            children: [
              _NumberedStep(number: 1, text: l10n.howToStep1),
              _NumberedStep(number: 2, text: l10n.howToStep2),
              _NumberedStep(number: 3, text: l10n.howToStep3),
              _NumberedStep(number: 4, text: l10n.howToStep4),
              _NumberedStep(number: 5, text: l10n.howToStep5),
            ],
          ),
          const SizedBox(height: 20),
          _Section(
            title: l10n.howToNotesTitle,
            children: [
              Text(
                l10n.howToNotesBody,
                style: _bodyStyle(colors),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static TextStyle _bodyStyle(ColorScheme colors) {
    return GoogleFonts.outfit(
      fontSize: 15,
      height: 1.45,
      fontWeight: FontWeight.w400,
      color: colors.onSurface,
    );
  }

  static TextStyle _subtitleStyle(ColorScheme colors) {
    return GoogleFonts.outfit(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      color: colors.onSurface,
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _Section({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.outfit(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: colors.primary,
          ),
        ),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }
}

class _Bullet extends StatelessWidget {
  final String text;

  const _Bullet(this.text);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '•  ',
            style: GoogleFonts.outfit(
              fontSize: 15,
              height: 1.45,
              color: colors.onSurface,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.outfit(
                fontSize: 15,
                height: 1.45,
                fontWeight: FontWeight.w400,
                color: colors.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NumberedStep extends StatelessWidget {
  final int number;
  final String text;

  const _NumberedStep({required this.number, required this.text});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 28,
            child: Text(
              '$number.',
              style: GoogleFonts.outfit(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: colors.primary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.outfit(
                fontSize: 15,
                height: 1.45,
                fontWeight: FontWeight.w400,
                color: colors.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
