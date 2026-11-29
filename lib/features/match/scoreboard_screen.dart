import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../../state/app_controller.dart';
import '../../ui/common.dart';
import '../../ui/design.dart';
import '../history/history_screen.dart';
import '../setup/widgets/coin_toss.dart';
import 'match.dart';
import 'widgets/score_panel.dart';

enum _MatchAction { reset, abandon }

class ScoreboardScreen extends StatefulWidget {
  final AppController c;
  const ScoreboardScreen(this.c, {super.key});

  @override
  State<ScoreboardScreen> createState() => _ScoreboardScreenState();
}

class _ScoreboardScreenState extends State<ScoreboardScreen>
    with WidgetsBindingObserver {
  bool _foreground = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.c.addListener(_syncAwake);
    _syncAwake();
  }

  void _syncAwake() {
    WakelockPlus.toggle(
      enable: _foreground && !(widget.c.active?.finished ?? true),
    ).catchError((Object _) {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _syncAwake();
  }

  @override
  void dispose() {
    widget.c.removeListener(_syncAwake);
    WidgetsBinding.instance.removeObserver(this);
    WakelockPlus.disable().catchError((Object _) {});
    super.dispose();
  }

  Future<void> _nextSet() async {
    final m = widget.c.active!;
    int? first;
    if (m.deciding) {
      var selected = 0;
      first = await showDialog<int>(
        context: context,
        builder: (context) => StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: const Text(
              'Deciding set toss',
              textAlign: TextAlign.center,
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CoinToss(
                  names: m.names,
                  colors: m.colors,
                  selected: selected,
                  haptics: widget.c.haptics,
                  size: 88,
                  onResult: (winner) => setDialogState(() => selected = winner),
                ),
              ],
            ),
            actions: [
              for (var t = 0; t < 2; t++)
                TextButton(
                  onPressed: () => Navigator.pop(context, t),
                  child: Text(m.names[t]),
                ),
            ],
          ),
        ),
      );
      if (first == null) return;
    }
    await widget.c.change((m) => m.startNextSet(firstServer: first));
  }

  Future<void> _addPoint(int team) async {
    final saved = await widget.c.change((m) => m.point(team));
    if (saved && widget.c.haptics) {
      HapticFeedback.lightImpact();
    }
  }

  Future<void> _removePoint(int team) async {
    final saved = await widget.c.change((m) => m.removePoint(team));
    if (saved && widget.c.haptics) {
      HapticFeedback.mediumImpact();
    }
  }

  Future<void> _undo() async {
    if (!(widget.c.active?.canUndo ?? false)) return;
    final saved = await widget.c.change((m) => m.undo());
    if (saved && widget.c.haptics) {
      HapticFeedback.selectionClick();
    }
  }

  Future<void> _handleMenu(_MatchAction action) async {
    if (widget.c.busy) return;
    if (action == _MatchAction.reset) {
      if (await confirm(
        context,
        'Reset match?',
        'Clear all points and sets back to 0–0?',
        confirmLabel: 'Reset',
        destructive: true,
      )) {
        await widget.c.change((m) => m.reset());
      }
    } else if (action == _MatchAction.abandon) {
      if (await confirm(
        context,
        'Abandon match?',
        'End this match and save it as abandoned?',
        confirmLabel: 'Abandon',
        destructive: true,
      )) {
        await widget.c.change((m) => m.abandon());
      }
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.c,
    builder: (context, _) {
      final p = context.palette;
      final c = widget.c;
      final m = c.active!;
      final order = m.swapped ? [1, 0] : [0, 1];
      final compact = MediaQuery.sizeOf(context).height < 500;

      final titleText = m.finished
          ? 'Match finished'
          : 'Set ${m.setNumber} · to ${m.target}${m.isDeuce ? ' · Deuce' : ''}';

      return Scaffold(
        backgroundColor: p.background,
        appBar: AppBar(
          toolbarHeight: compact ? 48 : kToolbarHeight,
          title: Text(
            titleText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          actions: [
            if (!m.finished)
              IconButton(
                icon: const Icon(Icons.swap_horiz_rounded),
                onPressed: c.busy
                    ? null
                    : () => c.change((m) => m.swapSides()),
                tooltip: 'Swap sides',
              ),
            IconButton(
              icon: const Icon(Icons.undo_rounded),
              onPressed: !m.canUndo || c.busy ? null : _undo,
              tooltip: 'Undo',
            ),
            if (!m.finished)
              PopupMenuButton<_MatchAction>(
                tooltip: 'More options',
                onSelected: _handleMenu,
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: _MatchAction.reset,
                    child: Text('Reset match'),
                  ),
                  PopupMenuItem(
                    value: _MatchAction.abandon,
                    child: Text(
                      'Abandon match',
                      style: TextStyle(color: p.danger),
                    ),
                  ),
                ],
              ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              // Quiet completed-set scores line
              if (m.sets.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 6,
                    horizontal: 16,
                  ),
                  color: p.surface,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (int i = 0; i < m.sets.length; i++)
                          Padding(
                            padding: const EdgeInsets.only(right: 14),
                            child: Text(
                              'S${i + 1} ${m.sets[i][0]}–${m.sets[i][1]}',
                              style: TextStyle(
                                fontSize: 12,
                                color: p.textMuted,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

              // Main two-side court
              Expanded(
                child:
                    m.status == MatchStatus.playing ||
                        m.status == MatchStatus.betweenSets
                    ? Row(
                        children: [
                          ScorePanel(
                            match: m,
                            team: order[0],
                            busy: c.busy,
                            compact: compact,
                            onAddPoint: () => _addPoint(order[0]),
                            onRemovePoint: m.scores[order[0]] > 0
                                ? () => _removePoint(order[0])
                                : null,
                            onLongPressUndo: m.canUndo ? _undo : null,
                          ),
                          Container(width: 1, color: p.hairline),
                          ScorePanel(
                            match: m,
                            team: order[1],
                            busy: c.busy,
                            compact: compact,
                            onAddPoint: () => _addPoint(order[1]),
                            onRemovePoint: m.scores[order[1]] > 0
                                ? () => _removePoint(order[1])
                                : null,
                            onLongPressUndo: m.canUndo ? _undo : null,
                          ),
                        ],
                      )
                    : Padding(
                        padding: const EdgeInsets.all(20),
                        child: SingleChildScrollView(child: MatchSummary(m)),
                      ),
              ),

              SaveError(c),

              // Court-change reminder bar
              if (m.reminderPending)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: p.surface,
                    border: Border(top: BorderSide(color: p.hairline)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Switch court sides',
                          style: TextStyle(
                            color: p.warning,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: c.busy
                            ? null
                            : () => c.change(
                                (m) => m.dismissReminder(swap: true),
                              ),
                        child: const Text('Swap'),
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: p.textMuted,
                        ),
                        onPressed: c.busy
                            ? null
                            : () => c.change((m) => m.dismissReminder()),
                        child: const Text('Dismiss'),
                      ),
                    ],
                  ),
                ),

              // Between-sets sheet
              if (m.status == MatchStatus.betweenSets)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
                  decoration: BoxDecoration(
                    color: p.surface,
                    border: Border(top: BorderSide(color: p.hairline)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${m.names[m.scores[0] > m.scores[1] ? 0 : 1]} won Set ${m.setNumber} (${m.scores[0]}–${m.scores[1]})',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.popUntil(
                                context,
                                (route) => route.isFirst,
                              ),
                              child: const Text('Home'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: FilledButton(
                              onPressed: c.busy ? null : _nextSet,
                              child: Text('Start Set ${m.setNumber + 1}'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

              // Match finished CTA
              if (m.finished)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
                  decoration: BoxDecoration(
                    color: p.surface,
                    border: Border(top: BorderSide(color: p.hairline)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.popUntil(
                            context,
                            (route) => route.isFirst,
                          ),
                          child: const Text('Home'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: FilledButton(
                          onPressed: () => Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ResultScreen(c, m),
                            ),
                          ),
                          child: const Text('View summary'),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}
