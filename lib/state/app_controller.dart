import 'package:flutter/material.dart';
import '../data/match_repository.dart';
import '../features/match/match.dart';

/// Application ViewModel / Controller coordinating active match state,
/// match history, and user preferences via [MatchRepository].
class AppController extends ChangeNotifier {
  final MatchRepository store;
  AppController(this.store);

  VolleyMatch? active;
  List<VolleyMatch> history = [];
  MatchRules custom = MatchRules.shortFriendly;
  bool haptics = true;
  ThemeMode themeMode = ThemeMode.system;
  bool busy = false;
  String? error;

  bool get hasResumableMatch => active != null && !active!.finished;

  int get completedCount =>
      history.where((m) => m.status == MatchStatus.completed).length;

  int get abandonedCount =>
      history.where((m) => m.status == MatchStatus.abandoned).length;

  Future<void> load() async {
    final unfinished = await store.matches(finished: false);
    active = unfinished.isEmpty ? null : unfinished.first;
    history = await store.matches(finished: true);
    final settings = await store.readPreference('custom');
    if (settings != null) {
      custom = MatchRules.fromJson(
        Map<String, dynamic>.from(settings as Map),
      );
    }
    haptics = (await store.readPreference('haptics') as bool?) ?? true;
    final savedTheme = await store.readPreference('themeMode') as String?;
    if (savedTheme != null) {
      themeMode = ThemeMode.values.firstWhere(
        (m) => m.name == savedTheme,
        orElse: () => ThemeMode.system,
      );
    }
    notifyListeners();
  }

  Future<bool> perform(Future<void> Function() operation) async {
    if (busy) return false;
    busy = true;
    error = null;
    notifyListeners();
    try {
      await operation();
      return true;
    } catch (_) {
      error =
          'Could not save locally. Your last saved score is unchanged. Please retry.';
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<bool> create(VolleyMatch m) => perform(() async {
    var historyDirty = false;
    if (active != null && !active!.finished) {
      active!.abandon();
      await store.save(active!);
      historyDirty = true;
    }
    await store.save(m);
    active = m;
    if (!m.rules.standard) {
      custom = m.rules;
      await store.preference('custom', custom.toJson());
    }
    if (historyDirty) {
      history = await store.matches(finished: true);
    }
  });

  Future<bool> change(void Function(VolleyMatch) update) => perform(() async {
    final previousFinished = active!.finished;
    final next = active!.copy();
    update(next);
    await store.save(next);
    active = next;
    if (previousFinished != next.finished) {
      history = await store.matches(finished: true);
    }
  });

  Future<bool> setHaptics(bool value) => perform(() async {
    await store.preference('haptics', value);
    haptics = value;
  });

  Future<bool> setThemeMode(ThemeMode mode) => perform(() async {
    await store.preference('themeMode', mode.name);
    themeMode = mode;
  });

  Future<bool> toggleTheme(Brightness currentBrightness) => setThemeMode(
    currentBrightness == Brightness.dark ? ThemeMode.light : ThemeMode.dark,
  );

  Future<bool> delete(String id) => perform(() async {
    await store.delete(id);
    history.removeWhere((m) => m.id == id);
    if (active?.id == id) active = null;
  });

  Future<bool> clearHistory() => perform(() async {
    await store.clearHistory();
    history = [];
    if (active?.finished ?? false) active = null;
  });
}

/// InheritedNotifier providing [AppController] throughout the widget tree
/// without manual prop-drilling.
class AppScope extends InheritedNotifier<AppController> {
  const AppScope({
    super.key,
    required AppController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'No AppScope found in context.');
    return scope!.notifier!;
  }

  static AppController read(BuildContext context) {
    final element = context.getElementForInheritedWidgetOfExactType<AppScope>();
    assert(element != null, 'No AppScope found in context.');
    return (element!.widget as AppScope).notifier!;
  }
}
