import 'dart:convert';

import '../domain/journal.dart';
import 'app_database.dart';

class JournalStore {
  static Future<void> _ensure(AppDatabase db) => db.customStatement(
    'CREATE TABLE IF NOT EXISTS player_journal (id INTEGER PRIMARY KEY, data TEXT NOT NULL)',
  );
  static Future<Journal> read(AppDatabase db) async {
    await _ensure(db);
    final row = await db
        .customSelect('SELECT data FROM player_journal WHERE id=1')
        .getSingleOrNull();
    return row == null
        ? const Journal()
        : Journal.fromJson(jsonDecode(row.read<String>('data')));
  }

  static Future<void> write(AppDatabase db, Journal journal) async {
    await _ensure(db);
    await db.customStatement(
      'INSERT OR REPLACE INTO player_journal (id,data) VALUES (1,?)',
      [jsonEncode(journal.toJson())],
    );
  }
}
