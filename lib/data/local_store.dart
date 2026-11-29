import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import '../features/match/match.dart';
import 'match_repository.dart';

/// SQLite-backed implementation of [MatchRepository].
class LocalStore implements MatchRepository {
  final Database db;
  LocalStore(this.db);

  static Future<LocalStore> open({
    DatabaseFactory? factory,
    String? path,
  }) async {
    final f = factory ?? databaseFactory;
    final location = path ?? '${await f.getDatabasesPath()}/courtside.db';
    return LocalStore(
      await f.openDatabase(
        location,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, _) async {
            await db.execute(
              'CREATE TABLE matches (id TEXT PRIMARY KEY, finished INTEGER NOT NULL, data TEXT NOT NULL)',
            );
            await db.execute(
              'CREATE TABLE preferences (key TEXT PRIMARY KEY, value TEXT NOT NULL)',
            );
          },
        ),
      ),
    );
  }

  @override
  Future<void> save(VolleyMatch match) async => db.insert('matches', {
    'id': match.id,
    'finished': match.finished ? 1 : 0,
    'data': jsonEncode(match.toJson()),
  }, conflictAlgorithm: ConflictAlgorithm.replace);

  @override
  Future<List<VolleyMatch>> matches({required bool finished}) async =>
      (await db.query(
            'matches',
            where: 'finished = ?',
            whereArgs: [finished ? 1 : 0],
            orderBy: 'id DESC',
          ))
          .map(
            (r) => VolleyMatch.fromJson(
              jsonDecode(r['data'] as String) as Map<String, dynamic>,
            ),
          )
          .toList();

  @override
  Future<void> delete(String id) async =>
      db.delete('matches', where: 'id = ?', whereArgs: [id]);

  @override
  Future<void> clearHistory() async =>
      db.delete('matches', where: 'finished = 1');

  @override
  Future<void> preference(String key, Object value) async => db.insert(
    'preferences',
    {'key': key, 'value': jsonEncode(value)},
    conflictAlgorithm: ConflictAlgorithm.replace,
  );

  @override
  Future<dynamic> readPreference(String key) async {
    final rows = await db.query(
      'preferences',
      where: 'key = ?',
      whereArgs: [key],
    );
    return rows.isEmpty ? null : jsonDecode(rows.first['value'] as String);
  }
}
