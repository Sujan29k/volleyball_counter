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
    final p = context.palette;
    if (m.sets.isEmpty) {
      return Text(
        'No completed sets.',
        style: TextStyle(color: p.textMuted, fontSize: 14),
      );
    }
    return GroupedCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(
        children: [
          for (int i = 0; i < m.sets.length; i++) ...[
            if (i > 0) const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Text(
                    'Set ${i + 1}',
                    style: TextStyle(color: p.textMuted, fontSize: 14),
                  ),
                  const Spacer(),
                  Text(
                    '${m.sets[i][0]} – ${m.sets[i][1]}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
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
    final p = context.palette;
    final date = m.createdAt.length >= 10
        ? m.createdAt.substring(0, 10)
        : m.createdAt;
    final statusText = m.status == MatchStatus.abandoned
        ? 'Abandoned'
        : m.status == MatchStatus.completed
        ? 'Completed'
        : 'In progress';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GroupedCard(
          child: Column(
            children: [
              Text(
                '$date · $statusText',
                style: TextStyle(color: p.textMuted, fontSize: 13),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: Color(m.colors[0]),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          m.names[0],
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Text(
                      '${m.wins[0]} – ${m.wins[1]}',
                      style: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w700,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: Color(m.colors[1]),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          m.names[1],
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (m.status == MatchStatus.abandoned) ...[
                const SizedBox(height: 12),
                Text(
                  'Unfinished set: ${m.scores[0]} – ${m.scores[1]}',
                  style: TextStyle(color: p.textMuted, fontSize: 13),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        SetScores(m),
        const SizedBox(height: 14),
        Text(
          m.rules.summary,
          style: TextStyle(color: p.textMuted, fontSize: 13),
        ),
      ],
    );
  }
}

class ResultScreen extends StatelessWidget {
  final AppController c;
  final VolleyMatch m;
  const ResultScreen(this.c, this.m, {super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Match summary')),
    body: PageBody(
      children: [
        Text(
          m.winner == null ? 'Match abandoned' : '${m.names[m.winner!]} wins',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 20),
        MatchSummary(m),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: c.hasResumableMatch
              ? null
              : () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => SetupScreen(c, rematch: m)),
                ),
          child: const Text('Rematch'),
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

class HistoryScreen extends StatelessWidget {
  final AppController c;
  const HistoryScreen(this.c, {super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (context, _) {
      final p = context.palette;
      return Scaffold(
        appBar: AppBar(
          title: const Text('Match history'),
          actions: [
            if (c.history.isNotEmpty)
              TextButton(
                style: TextButton.styleFrom(foregroundColor: p.danger),
                onPressed: c.busy
                    ? null
                    : () async {
                        if (await confirm(
                          context,
                          'Clear match history?',
                          'Permanently delete all saved matches? Your unfinished match will stay.',
                          confirmLabel: 'Clear',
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
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 48),
                child: Text(
                  'No matches yet.\nFinished and abandoned matches will appear here.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: p.textMuted, fontSize: 15),
                ),
              )
            else
              GroupedCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (int i = 0; i < c.history.length; i++) ...[
                      if (i > 0) const Divider(indent: 16),
                      _HistoryRow(
                        match: c.history[i],
                        busy: c.busy,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ResultScreen(c, c.history[i]),
                          ),
                        ),
                        onDelete: () async {
                          if (await confirm(
                            context,
                            'Delete this match?',
                            'This saved match will be permanently removed.',
                            confirmLabel: 'Delete',
                            destructive: true,
                          )) {
                            await c.delete(c.history[i].id);
                          }
                        },
                      ),
                    ],
                  ],
                ),
              ),
            SaveError(c),
          ],
        ),
      );
    },
  );
}

class _HistoryRow extends StatelessWidget {
  final VolleyMatch match;
  final bool busy;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _HistoryRow({
    required this.match,
    required this.busy,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final date = match.createdAt.length >= 10
        ? match.createdAt.substring(0, 10)
        : match.createdAt;
    final setLine = match.sets.map((s) => '${s[0]}–${s[1]}').join(', ');
    final status = match.status == MatchStatus.abandoned
        ? 'Abandoned'
        : '${match.names[match.winner!]} won';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          '${match.names[0]} vs ${match.names[1]}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${match.wins[0]}–${match.wins[1]}',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$date · $status${setLine.isEmpty ? '' : ' · $setLine'}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: p.textMuted, fontSize: 13),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Delete match',
              icon: Icon(
                Icons.delete_outline_rounded,
                size: 19,
                color: p.textMuted,
              ),
              onPressed: busy ? null : onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
