import '../features/match/match.dart';

/// Persistence contract for matches and user preferences (Repository pattern).
///
/// Decouples [AppController] and UI layers from the concrete SQLite backend,
/// making state management straightforward to test and swap.
abstract class MatchRepository {
  Future<void> save(VolleyMatch match);
  Future<List<VolleyMatch>> matches({required bool finished});
  Future<void> delete(String id);
  Future<void> clearHistory();
  Future<void> preference(String key, Object value);
  Future<dynamic> readPreference(String key);
}

/// Lightweight in-memory [MatchRepository] implementation for tests and previews.
class InMemoryMatchRepository implements MatchRepository {
  final Map<String, VolleyMatch> _matches = {};
  final Map<String, Object> _prefs = {};

  @override
  Future<void> save(VolleyMatch match) async {
    _matches[match.id] = match.copy();
  }

  @override
  Future<List<VolleyMatch>> matches({required bool finished}) async {
    final list = _matches.values
        .where((m) => m.finished == finished)
        .map((m) => m.copy())
        .toList();
    list.sort((a, b) => b.id.compareTo(a.id));
    return list;
  }

  @override
  Future<void> delete(String id) async {
    _matches.remove(id);
  }

  @override
  Future<void> clearHistory() async {
    _matches.removeWhere((_, m) => m.finished);
  }

  @override
  Future<void> preference(String key, Object value) async {
    _prefs[key] = value;
  }

  @override
  Future<dynamic> readPreference(String key) async => _prefs[key];
}
