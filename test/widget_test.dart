import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sudoku/main.dart';

void main() {
  testWidgets('shows menu with difficulty options', (WidgetTester tester) async {
    await tester.pumpWidget(const SudokuApp());

    expect(find.text('Sudoku'), findsOneWidget);
    expect(find.text('Easy'), findsOneWidget);
    expect(find.text('Medium'), findsOneWidget);
    expect(find.text('Hard'), findsOneWidget);
    expect(find.text('Expert'), findsOneWidget);
    expect(find.text('Extreme'), findsOneWidget);
  });
}
