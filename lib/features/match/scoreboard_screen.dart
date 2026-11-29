import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../../state/app_controller.dart';
import '../../ui/common.dart';
import '../../ui/design.dart';
import '../history/history_screen.dart';
import 'match.dart';
import 'widgets/score_panel.dart';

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
      first = await showDialog<int>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Deciding set · new toss'),
          content: const Text(
            'Who serves first after the deciding-set coin toss?',
          ),
          actions: [
            for (var t = 0; t < 2; t++)
              TextButton(
                onPressed: () => Navigator.pop(context, t),
                child: Text('${t == 0 ? 'A' : 'B'} · ${m.names[t]}'),
              ),
          ],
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

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.c,
    builder: (context, _) {
      final c = widget.c;
      final m = c.active!;
      final order = m.swapped ? [1, 0] : [0, 1];
      final size = MediaQuery.sizeOf(context);
      final compact = size.height < 500;

      return Scaffold(
        backgroundColor: ink,
        appBar: AppBar(
          backgroundColor: ink,
          toolbarHeight: compact ? 48 : kToolbarHeight,
          title: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      m.finished ? 'MATCH FINISHED' : 'LIVE SCORE',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.1,
                      ),
                    ),
                    Text(
                      'SET ${m.setNumber} · TO ${m.target}${m.currentDeciding ? ' (DECIDER)' : ''}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (m.isDeuce) ...[
                const SizedBox(width: 8),
                const StatusPill(label: 'DEUCE', color: amber, filled: true),
              ],
            ],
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
          ],
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              // Completed set score strip (shown once at least 1 set is finished)
              if (m.sets.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 6,
                    horizontal: 12,
                  ),
                  decoration: const BoxDecoration(
                    color: panel,
                    border: Border(
                      bottom: BorderSide(color: borderSubtle, width: 1),
                    ),
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (int i = 0; i < m.sets.length; i++)
                          Container(
                            margin: const EdgeInsets.only(right: 6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: elevated,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: borderSubtle),
                            ),
                            child: Text(
                              'S${i + 1}  ${m.sets[i][0]}–${m.sets[i][1]}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: chalk,
                                fontWeight: FontWeight.w700,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

              // Main Scoreboard Area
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
                          Container(width: 1, color: borderSubtle),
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
                        padding: const EdgeInsets.all(16),
                        child: SingleChildScrollView(child: MatchSummary(m)),
                      ),
              ),

              SaveError(c),

              // Actionable court-change banner
              if (m.reminderPending)
                Container(
                  width: double.infinity,
                  color: amber,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.swap_horiz_rounded,
                        color: ink,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'COURT CHANGE TIME',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: ink,
                            fontWeight: FontWeight.w900,
                            fontSize: 12,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: ink,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        onPressed: c.busy
                            ? null
                            : () => c.change(
                                (m) => m.dismissReminder(swap: true),
                              ),
                        child: const Text(
                          'SWAP',
                          style: TextStyle(fontWeight: FontWeight.w900),
                        ),
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: ink.withValues(alpha: 0.75),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        onPressed: c.busy
                            ? null
                            : () => c.change((m) => m.dismissReminder()),
                        child: const Text('DISMISS'),
                      ),
                    ],
                  ),
                ),

              // Between-sets transition drawer
              if (m.status == MatchStatus.betweenSets)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                  decoration: const BoxDecoration(
                    color: panel,
                    border: Border(top: BorderSide(color: borderSubtle)),
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(22),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      StatusPill(
                        label: 'SET ${m.setNumber} FINISHED',
                        color: electric,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${m.names[m.scores[0] > m.scores[1] ? 0 : 1]} wins ${m.scores[0]}–${m.scores[1]}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: c.busy ? null : _nextSet,
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: const Text('START NEXT SET'),
                        ),
                      ),
                    ],
                  ),
                ),

              // Finished match CTA
              if (m.finished)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => ResultScreen(c, m)),
                      ),
                      icon: const Icon(Icons.emoji_events_outlined),
                      label: const Text('VIEW FINAL SUMMARY'),
                    ),
                  ),
                ),

              // Bottom quick controls (playing only)
              if (m.status == MatchStatus.playing)
                Container(
                  decoration: const BoxDecoration(
                    color: panel,
                    border: Border(top: BorderSide(color: borderSubtle)),
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: compact ? 2 : 6,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!compact)
                        const Padding(
                          padding: EdgeInsets.only(top: 2, bottom: 2),
                          child: Text(
                            'TAP SIDE TO SCORE · LONG PRESS TO UNDO',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 9,
                              color: muted,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.1,
                            ),
                          ),
                        ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Flexible(
                            child: TextButton.icon(
                              style: TextButton.styleFrom(
                                foregroundColor: coral,
                                visualDensity: VisualDensity.compact,
                              ),
                              onPressed: c.busy
                                  ? null
                                  : () async {
                                      if (await confirm(
                                        context,
                                        'Abandon match?',
                                        'Save this match to history as Abandoned?',
                                        confirmLabel: 'Abandon',
                                        destructive: true,
                                      )) {
                                        await c.change((m) => m.abandon());
                                      }
                                    },
                              icon: const Icon(Icons.flag_outlined, size: 15),
                              label: const Text(
                                'ABANDON',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          Flexible(
                            child: TextButton.icon(
                              style: TextButton.styleFrom(
                                foregroundColor: muted,
                                visualDensity: VisualDensity.compact,
                              ),
                              onPressed: c.busy
                                  ? null
                                  : () async {
                                      if (await confirm(
                                        context,
                                        'Reset match?',
                                        'Clear all points and sets back to 0–0?',
                                        confirmLabel: 'Reset',
                                        destructive: true,
                                      )) {
                                        await c.change((m) => m.reset());
                                      }
                                    },
                              icon: const Icon(Icons.refresh_rounded, size: 15),
                              label: const Text(
                                'RESET',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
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
