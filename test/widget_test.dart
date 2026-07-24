import 'package:flutter_test/flutter_test.dart';

import 'package:sudoku/main.dart';

void main() {
  testWidgets('shows menu with play and how to play', (WidgetTester tester) async {
    await tester.pumpWidget(const SudokuApp());

    expect(find.text('Sudoku'), findsOneWidget);
    expect(find.text('Jogar'), findsOneWidget);
    expect(find.text('Como jogar'), findsOneWidget);
  });
}
