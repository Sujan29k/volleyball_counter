import 'dart:convert';

/// Immutable rule configuration for a volleyball match.
class MatchRules {
  final bool standard, winByTwo;
  final int bestOf, target, decider;
  final int? cap, endChange;

  const MatchRules({
    this.standard = true,
    this.bestOf = 5,
    this.target = 25,
    this.decider = 15,
    this.winByTwo = true,
    this.cap,
    this.endChange = 8,
  });

  /// Common presets for quick setup.
  static const standardIndoor = MatchRules();
  static const shortFriendly = MatchRules(
    standard: false,
    bestOf: 3,
    target: 15,
    decider: 11,
    endChange: 6,
  );
  static const beach21 = MatchRules(
    standard: false,
    bestOf: 3,
    target: 21,
    decider: 15,
    endChange: 7,
  );
  static const singleSet = MatchRules(
    standard: false,
    bestOf: 1,
    target: 25,
    decider: 15,
    endChange: null,
  );

  int get winsNeeded => bestOf ~/ 2 + 1;

  String? validate() {
    if (![1, 3, 5].contains(bestOf)) return 'Choose best of 1, 3 or 5.';
    if (target < 1 || decider < 1) {
      return 'Targets must be positive whole numbers.';
    }
    if (cap != null && (cap! < target || (bestOf > 1 && cap! < decider))) {
      return 'The cap must be at least every applicable set target.';
    }
    if (endChange != null && (endChange! < 1 || endChange! > decider)) {
      return 'End-change reminder must be between 1 and the deciding target.';
    }
    return null;
  }

  String get summary =>
      'Best of $bestOf • Sets to $target${bestOf > 1 ? ' • Decider to $decider' : ''} • ${winByTwo ? 'Win by 2' : 'First to target'} • ${cap == null ? 'No cap' : 'Cap $cap'}';

  Map<String, dynamic> toJson() => {
    'standard': standard,
    'bestOf': bestOf,
    'target': target,
    'decider': decider,
    'winByTwo': winByTwo,
    'cap': cap,
    'endChange': endChange,
  };

  factory MatchRules.fromJson(Map<String, dynamic> j) => MatchRules(
    standard: j['standard'] as bool,
    bestOf: j['bestOf'] as int,
    target: j['target'] as int,
    decider: j['decider'] as int,
    winByTwo: j['winByTwo'] as bool,
    cap: j['cap'] as int?,
    endChange: j['endChange'] as int?,
  );
}

enum MatchStatus { playing, betweenSets, completed, abandoned }

/// Immutable Memento capturing a reversible point-in-time snapshot of a match.
class MatchSnapshot {
  final List<int> scores;
  final List<List<int>> sets;
  final int server;
  final int setFirstServer;
  final bool swapped;
  final MatchStatus status;
  final bool reminderShown;
  final bool reminderPending;

  MatchSnapshot({
    required List<int> scores,
    required List<List<int>> sets,
    required this.server,
    required this.setFirstServer,
    required this.swapped,
    required this.status,
    required this.reminderShown,
    required this.reminderPending,
  }) : scores = List.unmodifiable(scores),
       sets = List.unmodifiable(sets.map(List<int>.unmodifiable));

  Map<String, dynamic> toJson() => {
    'scores': List<int>.of(scores),
    'sets': sets.map((s) => List<int>.of(s)).toList(),
    'server': server,
    'setFirstServer': setFirstServer,
    'swapped': swapped,
    'status': status.name,
    'reminderShown': reminderShown,
    'reminderPending': reminderPending,
  };

  factory MatchSnapshot.fromJson(Map<String, dynamic> j) => MatchSnapshot(
    scores: List<int>.from(j['scores'] as List),
    sets: (j['sets'] as List).map((s) => List<int>.from(s as List)).toList(),
    server: j['server'] as int,
    setFirstServer: j['setFirstServer'] as int,
    swapped: j['swapped'] as bool,
    status: MatchStatus.values.byName(j['status'] as String),
    reminderShown: j['reminderShown'] as bool,
    reminderPending: j['reminderPending'] as bool,
  );
}

/// Core volleyball match aggregate enforcing scoring, set transitions, and undo.
class VolleyMatch {
  final String id, createdAt;
  final List<String> names;
  final List<int> colors;
  final MatchRules rules;
  final int initialServer;

  List<int> scores = [0, 0];
  List<List<int>> sets = [];
  int server, setFirstServer;
  bool swapped = false, reminderShown = false, reminderPending = false;
  MatchStatus status = MatchStatus.playing;
  final List<MatchSnapshot> _undo = [];

  VolleyMatch({
    required this.id,
    required this.createdAt,
    required this.names,
    required this.colors,
    required this.rules,
    this.initialServer = 0,
  }) : server = initialServer,
       setFirstServer = initialServer;

  List<int> get wins => [
    sets.where((s) => s[0] > s[1]).length,
    sets.where((s) => s[1] > s[0]).length,
  ];

  bool get deciding =>
      rules.bestOf > 1 && wins.every((w) => w == rules.winsNeeded - 1);

  // During a finished set, its target is determined from the preceding sets.
  bool get currentDeciding => rules.bestOf > 1 && setNumber == rules.bestOf;

  int get target => currentDeciding ? rules.decider : rules.target;

  int get setNumber => sets.length + (status == MatchStatus.playing ? 1 : 0);

  bool get finished =>
      status == MatchStatus.completed || status == MatchStatus.abandoned;

  bool get canUndo => _undo.isNotEmpty && status != MatchStatus.abandoned;

  int? get winner =>
      status == MatchStatus.completed ? (wins[0] > wins[1] ? 0 : 1) : null;

  int get totalPoints => scores[0] + scores[1];

  /// True when both teams are tied in win-by-two overtime (e.g., 24–24).
  bool get isDeuce =>
      status == MatchStatus.playing &&
      rules.winByTwo &&
      scores[0] == scores[1] &&
      scores[0] >= target - 1 &&
      (rules.cap == null || scores[0] < rules.cap! - 1);

  /// True if scoring the next point wins the current set for [team].
  bool isSetPoint(int team) =>
      status == MatchStatus.playing &&
      setWon(scores[team] + 1, scores[1 - team]);

  /// True if scoring the next point wins the entire match for [team].
  bool isMatchPoint(int team) =>
      isSetPoint(team) && wins[team] + 1 == rules.winsNeeded;

  /// Label describing high-stakes point status for [team], if any.
  String? pressureLabel(int team) {
    if (isMatchPoint(team)) return 'MATCH POINT';
    if (isSetPoint(team)) return 'SET POINT';
    return null;
  }

  bool setWon(int a, int b) =>
      (rules.cap != null && a >= rules.cap!) ||
      (a >= target && a - b >= (rules.winByTwo ? 2 : 1));

  void point(int team) {
    if (status != MatchStatus.playing || team < 0 || team > 1) return;
    _undo.add(_snapshot());
    scores[team]++;
    server = team;
    if (currentDeciding &&
        !reminderShown &&
        rules.endChange != null &&
        scores[team] >= rules.endChange!) {
      reminderShown = true;
      reminderPending = true;
    }
    if (setWon(scores[team], scores[1 - team])) {
      sets.add(List.of(scores));
      status = wins[team] == rules.winsNeeded
          ? MatchStatus.completed
          : MatchStatus.betweenSets;
    }
  }

  void removePoint(int team) {
    if (status != MatchStatus.playing ||
        team < 0 ||
        team > 1 ||
        scores[team] <= 0) {
      return;
    }
    _undo.add(_snapshot());
    scores[team]--;
  }

  void startNextSet({int? firstServer}) {
    if (status != MatchStatus.betweenSets) return;
    if (deciding && firstServer == null) {
      throw StateError('A deciding set needs a new toss.');
    }
    if (firstServer != null && firstServer != 0 && firstServer != 1) {
      throw ArgumentError('Invalid team');
    }
    setFirstServer = deciding ? firstServer! : 1 - setFirstServer;
    server = setFirstServer;
    scores = [0, 0];
    reminderShown = reminderPending = false;
    status = MatchStatus.playing;
  }

  void undo() {
    if (canUndo) _restore(_undo.removeLast());
  }

  void swapSides() {
    swapped = !swapped;
  }

  void dismissReminder({bool swap = false}) {
    reminderPending = false;
    if (swap) swapped = !swapped;
  }

  void abandon() {
    if (!finished) status = MatchStatus.abandoned;
  }

  void reset() {
    scores = [0, 0];
    sets = [];
    server = setFirstServer = initialServer;
    status = MatchStatus.playing;
    reminderShown = reminderPending = false;
    _undo.clear();
  }

  MatchSnapshot _snapshot() => MatchSnapshot(
    scores: scores,
    sets: sets,
    server: server,
    setFirstServer: setFirstServer,
    swapped: swapped,
    status: status,
    reminderShown: reminderShown,
    reminderPending: reminderPending,
  );

  void _restore(MatchSnapshot snap) {
    scores = List<int>.of(snap.scores);
    sets = snap.sets.map(List<int>.of).toList();
    server = snap.server;
    setFirstServer = snap.setFirstServer;
    swapped = snap.swapped;
    status = snap.status;
    reminderShown = snap.reminderShown;
    reminderPending = snap.reminderPending;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'createdAt': createdAt,
    'names': names,
    'colors': colors,
    'rules': rules.toJson(),
    'initialServer': initialServer,
    'state': _snapshot().toJson(),
    'undo': _undo.map((s) => s.toJson()).toList(),
  };

  factory VolleyMatch.fromJson(Map<String, dynamic> j) {
    final m = VolleyMatch(
      id: j['id'] as String,
      createdAt: j['createdAt'] as String,
      names: List<String>.from(j['names'] as List),
      colors: List<int>.from(j['colors'] as List),
      rules: MatchRules.fromJson(j['rules'] as Map<String, dynamic>),
      initialServer: j['initialServer'] as int,
    );
    m._restore(MatchSnapshot.fromJson(j['state'] as Map<String, dynamic>));
    m._undo.addAll(
      (j['undo'] as List).map(
        (s) => MatchSnapshot.fromJson(Map<String, dynamic>.from(s as Map)),
      ),
    );
    return m;
  }

  VolleyMatch copy() => VolleyMatch.fromJson(
    jsonDecode(jsonEncode(toJson())) as Map<String, dynamic>,
  );
}
