import 'package:flutter/material.dart';
import '../../state/app_controller.dart';
import '../../ui/common.dart';
import '../../ui/design.dart';
import '../history/history_screen.dart';
import '../match/match.dart';
import '../match/scoreboard_screen.dart';
import '../rules/rules_screen.dart';
import '../setup/setup_screen.dart';

class HomeScreen extends StatelessWidget {
  final AppController? controller;
  const HomeScreen({super.key, this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller ?? AppScope.of(context);
    final resumable = c.hasResumableMatch;

    void open(Widget page) =>
        Navigator.push(context, MaterialPageRoute(builder: (_) => page));

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'COURT',
              style: TextStyle(
                letterSpacing: 2.2,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              ' / ',
              style: TextStyle(
                color: electric,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              'SIDE',
              style: TextStyle(
                letterSpacing: 2.2,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: electric.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: electric.withValues(alpha: 0.25)),
              ),
              child: const Icon(
                Icons.sports_volleyball_outlined,
                color: electric,
                size: 18,
              ),
            ),
          ),
        ],
      ),
      body: PageBody(
        children: [
          const SizedBox(height: 6),
          const SectionLabel('The game, in your hands', color: electric),
          const SizedBox(height: 10),
          const Text(
            'Every rally.\nEvery point.',
            style: TextStyle(
              fontSize: 42,
              height: 1.04,
              letterSpacing: -1.8,
              fontWeight: FontWeight.w900,
              color: chalk,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Stay in the game. We’ll keep score.',
            style: TextStyle(color: muted, fontSize: 15),
          ),
          const SizedBox(height: 22),

          // Hero Court Card
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Container(
              decoration: BoxDecoration(
                color: panel,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderSubtle),
              ),
              child: Column(
                children: [
                  const CourtArt(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: resumable ? electric : amber,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            resumable
                                ? 'MATCH IN PROGRESS · SET ${c.active!.setNumber}'
                                : 'READY FOR THE FIRST SERVE',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: muted,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                        const StatusPill(
                          label: 'OFFLINE',
                          color: electric,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Active Match Live Resume Card
          if (resumable) ...[
            _ActiveMatchCard(
              match: c.active!,
              onResume: () => open(ScoreboardScreen(c)),
            ),
            const SizedBox(height: 12),
          ],

          // Primary CTA
          FilledButton.icon(
            onPressed: () => open(SetupScreen(c)),
            icon: const Icon(Icons.add_rounded),
            label: const Text('New match'),
          ),
          const SizedBox(height: 24),

          const SectionLabel('Courtside'),
          const SizedBox(height: 10),
          HomeLink(
            icon: Icons.history_rounded,
            title: 'Match history',
            subtitle: 'Completed and abandoned games',
            badge: c.history.isEmpty ? null : '${c.history.length}',
            onTap: () => open(HistoryScreen(c)),
          ),
          HomeLink(
            icon: Icons.tune_rounded,
            title: 'Rules and settings',
            subtitle: 'Haptics & quick FIVB indoor guide',
            onTap: () => open(RulesScreen(c)),
          ),
          const SizedBox(height: 16),
          const Text(
            'OFFLINE. ON COURT. ALL YOURS.',
            style: TextStyle(
              color: muted,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.8,
            ),
            textAlign: TextAlign.center,
          ),
          SaveError(c),
        ],
      ),
    );
  }
}

class _ActiveMatchCard extends StatelessWidget {
  final VolleyMatch match;
  final VoidCallback onResume;

  const _ActiveMatchCard({required this.match, required this.onResume});

  @override
  Widget build(BuildContext context) => SurfaceCard(
    borderColor: electric.withValues(alpha: 0.45),
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const StatusPill(
              label: 'LIVE MATCH',
              color: electric,
              icon: Icons.circle,
            ),
            const Spacer(),
            Text(
              'SET ${match.setNumber} · TO ${match.target}',
              style: const TextStyle(
                color: muted,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _TeamScoreChip(
                name: match.names[0],
                color: Color(match.colors[0]),
                score: match.scores[0],
                sets: match.wins[0],
                serving: match.server == 0,
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                'VS',
                style: TextStyle(
                  color: muted,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Expanded(
              child: _TeamScoreChip(
                name: match.names[1],
                color: Color(match.colors[1]),
                score: match.scores[1],
                sets: match.wins[1],
                serving: match.server == 1,
                alignEnd: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: electric,
            side: BorderSide(color: electric.withValues(alpha: 0.5)),
            backgroundColor: electric.withValues(alpha: 0.08),
          ),
          onPressed: onResume,
          icon: const Icon(Icons.play_arrow_rounded),
          label: Text(
            'Resume: ${match.names.join(' vs ')}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    ),
  );
}

class _TeamScoreChip extends StatelessWidget {
  final String name;
  final Color color;
  final int score;
  final int sets;
  final bool serving;
  final bool alignEnd;

  const _TeamScoreChip({
    required this.name,
    required this.color,
    required this.score,
    required this.sets,
    required this.serving,
    this.alignEnd = false,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: alignEnd
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: alignEnd
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: [
          if (!alignEnd) ...[
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
          ),
          if (alignEnd) ...[
            const SizedBox(width: 6),
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
          ],
        ],
      ),
      const SizedBox(height: 4),
      Row(
        mainAxisAlignment: alignEnd
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            '$score',
            style: TextStyle(
              color: color,
              fontSize: 28,
              fontWeight: FontWeight.w900,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '($sets)',
            style: const TextStyle(
              color: muted,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (serving) ...[
            const SizedBox(width: 4),
            Icon(Icons.sports_volleyball, size: 12, color: color),
          ],
        ],
      ),
    ],
  );
}
