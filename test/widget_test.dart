import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sudoku/l10n/app_localizations.dart';
import 'package:sudoku/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('shows menu with play and how to play', (WidgetTester tester) async {
    await tester.pumpWidget(
      const SudokuApp(initialLocale: Locale('en')),
    );
    await tester.pumpAndSettle();

    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    expect(find.text(l10n.appTitle), findsWidgets);
    expect(find.text(l10n.menuPlay), findsOneWidget);
    expect(find.text(l10n.menuHowToPlay), findsOneWidget);
  });
}
