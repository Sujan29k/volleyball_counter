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
    final p = context.palette;
    final isDark = context.isDark;
    final resumable = c.hasResumableMatch;

    void open(Widget page) =>
        Navigator.push(context, MaterialPageRoute(builder: (_) => page));

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.sports_volleyball_rounded,
              color: p.primary,
              size: 22,
            ),
            const SizedBox(width: 8),
            const Text('Courtside'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              color: p.textMuted,
            ),
            onPressed: c.busy
                ? null
                : () => c.toggleTheme(Theme.of(context).brightness),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: PageBody(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Text(
            'Every rally, kept simple.',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Offline volleyball scoreboard for indoor and friendly play.',
            style: TextStyle(color: p.textMuted, fontSize: 14),
          ),
          const SizedBox(height: 18),

          // Clean court illustration card
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: p.hairline),
              ),
              child: const CourtArt(),
            ),
          ),
          const SizedBox(height: 18),

          if (resumable) ...[
            _ResumeMatchCard(
              match: c.active!,
              onTap: () => open(ScoreboardScreen(c)),
            ),
            const SizedBox(height: 12),
          ],

          FilledButton.icon(
            onPressed: () => open(SetupScreen(c)),
            icon: const Icon(Icons.add_rounded),
            label: const Text('New match'),
          ),
          const SizedBox(height: 20),

          GroupedCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _NavRow(
                  icon: Icons.history_rounded,
                  title: 'Match history',
                  trailingText: c.history.isEmpty ? null : '${c.history.length}',
                  onTap: () => open(HistoryScreen(c)),
                ),
                const Divider(indent: 52),
                _NavRow(
                  icon: Icons.tune_rounded,
                  title: 'Rules & settings',
                  onTap: () => open(RulesScreen(c)),
                ),
              ],
            ),
          ),
          SaveError(c),
        ],
      ),
    );
  }
}

class _ResumeMatchCard extends StatelessWidget {
  final VolleyMatch match;
  final VoidCallback onTap;

  const _ResumeMatchCard({required this.match, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Material(
      color: p.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: p.primary.withValues(alpha: 0.45)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(
                    'In progress · Set ${match.setNumber}',
                    style: TextStyle(
                      color: p.primary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Resume',
                    style: TextStyle(
                      color: p.primary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: p.primary,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: Color(match.colors[0]),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            match.names[0],
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      '${match.scores[0]} – ${match.scores[1]}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Text(
                            match.names[1],
                            textAlign: TextAlign.end,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        const SizedBox(width: 8),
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
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? trailingText;
  final VoidCallback onTap;

  const _NavRow({
    required this.icon,
    required this.title,
    this.trailingText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        child: Row(
          children: [
            Icon(icon, color: p.primary, size: 20),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (trailingText != null) ...[
              Text(
                trailingText!,
                style: TextStyle(color: p.textMuted, fontSize: 14),
              ),
              const SizedBox(width: 6),
            ],
            Icon(Icons.chevron_right_rounded, color: p.textMuted, size: 20),
          ],
        ),
      ),
    );
  }
}
