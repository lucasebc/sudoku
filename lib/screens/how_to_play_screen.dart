import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Basic Sudoku rules from the first three sections of Ajuda_Sudoku.md.
class HowToPlayScreen extends StatelessWidget {
  const HowToPlayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Como jogar',
          style: GoogleFonts.outfit(fontWeight: FontWeight.w600),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          _Section(
            title: 'O que é Sudoku?',
            children: [
              Text(
                'Sudoku é um quebra-cabeça lógico em uma grade 9×9 '
                'dividida em 9 quadrantes 3×3.',
                style: _bodyStyle(colors),
              ),
              const SizedBox(height: 12),
              Text('Objetivo:', style: _subtitleStyle(colors)),
              const SizedBox(height: 6),
              const _Bullet(
                'Preencher todas as células com números de 1 a 9.',
              ),
              const _Bullet(
                'Cada linha deve conter todos os números de 1 a 9 '
                'sem repetição.',
              ),
              const _Bullet(
                'Cada coluna deve conter todos os números de 1 a 9 '
                'sem repetição.',
              ),
              const _Bullet(
                'Cada quadrante 3×3 deve conter todos os números de 1 a 9 '
                'sem repetição.',
              ),
            ],
          ),
          const SizedBox(height: 20),
          _Section(
            title: 'Como jogar',
            children: [
              const _NumberedStep(
                number: 1,
                text: 'Escolha uma célula vazia.',
              ),
              const _NumberedStep(
                number: 2,
                text: 'Analise a linha, coluna e quadrante.',
              ),
              const _NumberedStep(
                number: 3,
                text: 'Insira apenas um número que não viole as regras.',
              ),
              const _NumberedStep(
                number: 4,
                text:
                    'Utilize rascunhos quando houver mais de uma possibilidade.',
              ),
              const _NumberedStep(
                number: 5,
                text: 'Continue até completar toda a grade.',
              ),
            ],
          ),
          const SizedBox(height: 20),
          _Section(
            title: 'Rascunhos',
            children: [
              Text(
                'Os rascunhos representam todos os candidatos possíveis '
                'para uma célula e ajudam a aplicar técnicas de resolução.',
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

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withOpacity(0.45),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: colors.primary,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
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
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '•  ',
            style: GoogleFonts.outfit(
              fontSize: 15,
              color: colors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.outfit(
                fontSize: 15,
                height: 1.4,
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
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.primary.withOpacity(0.14),
              shape: BoxShape.circle,
            ),
            child: Text(
              '$number',
              style: GoogleFonts.outfit(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: colors.primary,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(
                text,
                style: GoogleFonts.outfit(
                  fontSize: 15,
                  height: 1.4,
                  color: colors.onSurface,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
