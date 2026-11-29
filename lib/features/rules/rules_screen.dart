import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../state/app_controller.dart';
import '../../ui/common.dart';
import '../../ui/design.dart';

const fivbSource =
    'https://www.fivb.com/volleyball/the-game/official-volleyball-rules/';

class _RuleItem {
  final IconData icon;
  final String title;
  final String body;
  const _RuleItem(this.icon, this.title, this.body);
}

const _ruleGuide = [
  _RuleItem(
    Icons.bolt_rounded,
    'Every rally counts',
    'Each rally awards one point. Tap a team’s side to score; the app does not detect play or decide faults.',
  ),
  _RuleItem(
    Icons.emoji_events_outlined,
    'Sets and matches',
    'Standard indoor matches are best of five. Win three sets to win the match. Sets go to 25; a fifth set goes to 15. Always lead by two, with no cap.',
  ),
  _RuleItem(
    Icons.rotate_right_rounded,
    'Serving and rotation',
    'The rally winner serves next. When the receiving team wins the right to serve, its players rotate one position clockwise. A team that keeps winning keeps serving.',
  ),
  _RuleItem(
    Icons.swap_horiz_rounded,
    'First serve and court ends',
    'Alternate the starting server between non-deciding sets. A new toss decides first serve in the fifth set. Change ends between sets and when a team first reaches 8 in the fifth.',
  ),
  _RuleItem(
    Icons.sports_volleyball_outlined,
    'Playing the ball',
    'Teams have three touches to return the ball, excluding a block contact. Do not catch or throw it. A ball touching a boundary line is in.',
  ),
  _RuleItem(
    Icons.scoreboard_outlined,
    'What this app tracks',
    'Points, team serve, set wins, match completion, and end-change reminders. Swapping display sides only changes screen placement.',
  ),
  _RuleItem(
    Icons.gavel_rounded,
    'What people enforce',
    'Players and referees handle rotations, positions, touches, faults, substitutions, and all official decisions. This manual counter is not a referee or an official scoresheet.',
  ),
  _RuleItem(
    Icons.tune_rounded,
    'Custom friendly matches',
    'Custom rules are not standard volleyball rules. A cap overrides the two-point lead. With win by two off, reaching the target wins. Best of one uses the normal target. Longer formats use the decider target only when both teams need one more set.',
  ),
];

class RulesScreen extends StatelessWidget {
  final AppController c;
  const RulesScreen(this.c, {super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (context, _) => Scaffold(
      appBar: AppBar(title: const Text('Rules and settings')),
      body: PageBody(
        children: [
          const SectionLabel('Preferences', color: electric),
          const SizedBox(height: 10),
          SurfaceCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: electric.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.vibration_rounded,
                  color: electric,
                  size: 20,
                ),
              ),
              title: const Text(
                'Point haptics',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: const Text(
                'A light vibration when a point is saved.',
                style: TextStyle(color: muted, fontSize: 12),
              ),
              value: c.haptics,
              onChanged: c.busy ? null : c.setHaptics,
            ),
          ),
          SaveError(c),
          const SizedBox(height: 24),
          const SectionLabel('Quick indoor guide'),
          const SizedBox(height: 6),
          Text(
            'A quick guide to indoor volleyball',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 14),
          for (final item in _ruleGuide)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SurfaceCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: elevated,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: borderSubtle),
                      ),
                      child: Icon(item.icon, color: electric, size: 18),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.body,
                            style: const TextStyle(color: muted, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          SurfaceCard(
            backgroundColor: elevated.withValues(alpha: 0.45),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionLabel('Official source', color: amber),
                const SizedBox(height: 8),
                const Text(
                  'Verified against FIVB Official Volleyball Rules 2025–2028, current edition, on 23 October 2026. See rules 6, 7.6, 8.3, 9, 12, 14.4 and 18.2. Guide available offline; opening the source requires internet.',
                  style: TextStyle(color: muted, fontSize: 12),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    try {
                      if (!await launchUrl(
                        Uri.parse(fivbSource),
                        mode: LaunchMode.externalApplication,
                      )) {
                        throw StateError('Unavailable');
                      }
                    } catch (_) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Could not open the browser. Copy the source link below.',
                            ),
                          ),
                        );
                      }
                    }
                  },
                  icon: const Icon(Icons.open_in_new_rounded, size: 16),
                  label: const Text('Official FIVB rules'),
                ),
                const SizedBox(height: 8),
                const SelectableText(
                  fivbSource,
                  style: TextStyle(color: muted, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
