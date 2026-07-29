import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/game_history.dart';

class GameHistoryStore {
  static const _storageKey = 'game_history_v1';
  static const int maxEntries = 10;

  static Future<List<GameHistoryEntry>> loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return const [];

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final entries = <GameHistoryEntry>[];
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          entries.add(GameHistoryEntry.fromJson(item));
        }
      }
      return entries;
    } catch (_) {
      return const [];
    }
  }

  static Future<void> appendHistory(GameHistoryEntry entry) async {
    final current = await loadHistory();
    final updated = [entry, ...current];
    if (updated.length > maxEntries) {
      updated.removeRange(maxEntries, updated.length);
    }

    final payload = jsonEncode([
      for (final item in updated) item.toJson(),
    ]);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, payload);
  }
}
