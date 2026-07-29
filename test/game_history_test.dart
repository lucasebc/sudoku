import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku/models/game_history.dart';

void main() {
  group('GameMoveRecord serialization', () {
    test('round-trips granular completion bonus sources', () {
      const sources = [
        MoveSource.bonusRowCompletion,
        MoveSource.bonusColCompletion,
        MoveSource.bonusBoxCompletion,
      ];

      for (final source in sources) {
        final record = GameMoveRecord(
          pointsGained: 100,
          runningScore: 200,
          combo: 3,
          source: source,
        );

        final restored = GameMoveRecord.fromJson(record.toJson());
        expect(restored.source, source);
        expect(restored.pointsGained, 100);
        expect(restored.runningScore, 200);
      }
    });

    test('unknown source falls back to manual for legacy safety', () {
      final restored = GameMoveRecord.fromJson(
        <String, dynamic>{
          'pointsGained': 10,
          'runningScore': 20,
          'combo': 1,
          'source': 'unknown_future_source',
        },
      );

      expect(restored.source, MoveSource.manual);
    });
  });
}
