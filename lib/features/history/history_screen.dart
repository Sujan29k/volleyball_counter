import 'package:flutter/material.dart';
import '../../state/app_controller.dart';
import '../../ui/common.dart';
import '../../ui/design.dart';
import '../match/match.dart';
import '../setup/setup_screen.dart';

class SetScores extends StatelessWidget {
  final VolleyMatch m;
  const SetScores(this.m, {super.key});

  @override
  Widget build(BuildContext context) {
    if (m.sets.isEmpty) {
      return const SurfaceCard(
        child: Text(
          'No completed sets yet.',
          style: TextStyle(color: muted),
        ),
      );
    }
    final colorA = Color(m.colors[0]);
    final colorB = Color(m.colors[1]);

    return SurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          for (int i = 0; i < m.sets.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: elevated,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'SET ${i + 1}',
                      style: const TextStyle(
                        color: muted,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      m.sets[i][0] > m.sets[i][1] ? m.names[0] : m.names[1],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: muted,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${m.sets[i][0]}',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          fontFeatures: const [FontFeature.tabularFigures()],
                          color: m.sets[i][0] > m.sets[i][1] ? colorA : muted,
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6),
                        child: Text('–', style: TextStyle(color: muted)),
                      ),
                      Text(
                        '${m.sets[i][1]}',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          fontFeatures: const [FontFeature.tabularFigures()],
                          color: m.sets[i][1] > m.sets[i][0] ? colorB : muted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class MatchSummary extends StatelessWidget {
  final VolleyMatch m;
  const MatchSummary(this.m, {super.key});

  @override
  Widget build(BuildContext context) {
    final colorA = Color(m.colors[0]);
    final colorB = Color(m.colors[1]);
    final date = m.createdAt.length >= 10
        ? m.createdAt.substring(0, 10)
        : m.createdAt;
    final statusLabel = m.status == MatchStatus.abandoned
        ? 'ABANDONED'
        : m.status == MatchStatus.completed
        ? 'COMPLETED'
        : 'IN PROGRESS';
    final statusColor = m.status == MatchStatus.abandoned
        ? amber
        : m.status == MatchStatus.completed
        ? electric
        : colorA;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SurfaceCard(
          child: Column(
            children: [
              Row(
                children: [
                  StatusPill(label: statusLabel, color: statusColor),
                  const Spacer(),
                  Text(
                    date,
                    style: const TextStyle(
                      color: muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: colorA,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          m.names[0],
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${m.wins[0]}',
                          style: TextStyle(
                            fontSize: 38,
                            fontWeight: FontWeight.w900,
                            color: colorA,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            '–',
                            style: TextStyle(
                              fontSize: 28,
                              color: muted,
                              fontWeight: FontWeight.w300,
                            ),
                          ),
                        ),
                        Text(
                          '${m.wins[1]}',
                          style: TextStyle(
                            fontSize: 38,
                            fontWeight: FontWeight.w900,
                            color: colorB,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: colorB,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          m.names[1],
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (m.status == MatchStatus.abandoned) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: amber.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Unfinished set: ${m.scores[0]} – ${m.scores[1]} · No winner',
                    style: const TextStyle(
                      color: amber,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              const Divider(height: 1),
              const SizedBox(height: 10),
              Text(
                '${m.rules.standard ? 'Standard indoor' : 'Custom friendly'} · ${m.rules.summary}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: muted, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const SectionLabel('Set breakdown'),
        const SizedBox(height: 8),
        SetScores(m),
      ],
    );
  }
}

class ResultScreen extends StatelessWidget {
  final AppController c;
  final VolleyMatch m;
  const ResultScreen(this.c, this.m, {super.key});

  @override
  Widget build(BuildContext context) {
    final winnerAccent = m.winner == null ? amber : Color(m.colors[m.winner!]);
    return Scaffold(
      appBar: AppBar(title: const Text('Match summary')),
      body: PageBody(
        children: [
          Center(
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: winnerAccent.withValues(alpha: 0.14),
                shape: BoxShape.circle,
                border: Border.all(
                  color: winnerAccent.withValues(alpha: 0.45),
                  width: 1.5,
                ),
              ),
              child: Icon(
                m.winner == null
                    ? Icons.flag_outlined
                    : Icons.emoji_events_rounded,
                size: 36,
                color: winnerAccent,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            m.winner == null ? 'Match abandoned' : '${m.names[m.winner!]} wins!',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 20),
          MatchSummary(m),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: c.hasResumableMatch
                ? null
                : () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SetupScreen(c, rematch: m),
                    ),
                  ),
            icon: const Icon(Icons.replay_rounded),
            label: const Text('Rematch · review setup'),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () =>
                Navigator.popUntil(context, (route) => route.isFirst),
            child: const Text('Back to home'),
          ),
        ],
      ),
    );
  }
}

class HistoryScreen extends StatelessWidget {
  final AppController c;
  const HistoryScreen(this.c, {super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (context, _) => Scaffold(
      appBar: AppBar(
        title: const Text('Match history'),
        actions: [
          if (c.history.isNotEmpty)
            TextButton(
              style: TextButton.styleFrom(foregroundColor: coral),
              onPressed: c.busy
                  ? null
                  : () async {
                      if (await confirm(
                        context,
                        'Clear match history?',
                        'Permanently delete all completed and abandoned matches? Your unfinished match will stay.',
                        confirmLabel: 'Clear all',
                        destructive: true,
                      )) {
                        await c.clearHistory();
                      }
                    },
              child: const Text('Clear'),
            ),
        ],
      ),
      body: PageBody(
        children: [
          if (c.history.isEmpty)
            const EmptyStateView(
              icon: Icons.sports_volleyball_outlined,
              title: 'A fresh court',
              message:
                  'Finished and abandoned matches will appear here with full set breakdowns.',
            )
          else ...[
            // Summary stats bar
            Row(
              children: [
                Expanded(
                  child: _StatTile(
                    label: 'MATCHES',
                    value: '${c.history.length}',
                    color: chalk,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatTile(
                    label: 'COMPLETED',
                    value: '${c.completedCount}',
                    color: electric,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatTile(
                    label: 'ABANDONED',
                    value: '${c.abandonedCount}',
                    color: amber,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const SectionLabel('Recent games'),
            const SizedBox(height: 8),
            for (final m in c.history)
              _HistoryMatchCard(
                match: m,
                busy: c.busy,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ResultScreen(c, m)),
                ),
                onDelete: () async {
                  if (await confirm(
                    context,
                    'Delete this match?',
                    'This saved match will be permanently removed.',
                    confirmLabel: 'Delete',
                    destructive: true,
                  )) {
                    await c.delete(m.id);
                  }
                },
              ),
          ],
          SaveError(c),
        ],
      ),
    ),
  );
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatTile({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => SurfaceCard(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    child: Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 22,
            fontWeight: FontWeight.w900,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: muted,
            fontSize: 9,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.1,
          ),
        ),
      ],
    ),
  );
}

class _HistoryMatchCard extends StatelessWidget {
  final VolleyMatch match;
  final bool busy;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _HistoryMatchCard({
    required this.match,
    required this.busy,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final date = match.createdAt.length >= 10
        ? match.createdAt.substring(0, 10)
        : match.createdAt;
    final abandoned = match.status == MatchStatus.abandoned;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: panel,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: borderSubtle),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    StatusPill(
                      label: abandoned
                          ? 'ABANDONED'
                          : '${match.names[match.winner!].toUpperCase()} WON',
                      color: abandoned
                          ? amber
                          : Color(match.colors[match.winner!]),
                    ),
                    const Spacer(),
                    Text(
                      date,
                      style: const TextStyle(color: muted, fontSize: 11),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Delete match',
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        size: 18,
                        color: muted,
                      ),
                      onPressed: busy ? null : onDelete,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: Color(match.colors[0]),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        match.names[0],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: elevated,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${match.wins[0]} – ${match.wins[1]}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        match.names[1],
                        textAlign: TextAlign.end,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: Color(match.colors[1]),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
                if (match.sets.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (int i = 0; i < match.sets.length; i++)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: ink.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: borderSubtle),
                          ),
                          child: Text(
                            '${match.sets[i][0]}–${match.sets[i][1]}',
                            style: const TextStyle(
                              color: muted,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
