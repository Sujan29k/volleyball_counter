import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../state/app_controller.dart';
import '../../ui/common.dart';
import '../../ui/design.dart';

const fivbSource =
    'https://www.fivb.com/volleyball/the-game/official-volleyball-rules/';

const _rules = {
  'Every rally counts':
      'Each rally awards one point. Tap a team’s side to score; the app does not detect play or decide faults.',
  'Sets and matches':
      'Standard indoor matches are best of five. Win three sets to win the match. Sets go to 25; a fifth set goes to 15. Always lead by two, with no cap.',
  'Serving and rotation':
      'The rally winner serves next. When the receiving team wins the right to serve, its players rotate one position clockwise. A team that keeps winning keeps serving.',
  'First serve and court ends':
      'Alternate the starting server between non-deciding sets. A new toss decides first serve in the fifth set. Change ends between sets and when a team first reaches 8 in the fifth.',
  'Playing the ball':
      'Teams have three touches to return the ball, excluding a block contact. Do not catch or throw it. A ball touching a boundary line is in.',
  'What this app tracks':
      'Points, team serve, set wins, match completion, and end-change reminders. Swapping display sides only changes screen placement.',
  'What people enforce':
      'Players and referees handle rotations, positions, touches, faults, substitutions, and all official decisions. This manual counter is not a referee or an official scoresheet.',
  'Custom friendly matches':
      'Custom rules are not standard volleyball rules. A cap overrides the two-point lead. With win by two off, reaching the target wins. Best of one uses the normal target. Longer formats use the decider target only when both teams need one more set.',
};

class RulesScreen extends StatelessWidget {
  final AppController c;
  const RulesScreen(this.c, {super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (context, _) {
      final p = context.palette;
      return Scaffold(
        appBar: AppBar(title: const Text('Rules & settings')),
        body: PageBody(
          children: [
            GroupedCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Appearance',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  const SizedBox(height: 10),
                  SegmentedButton<ThemeMode>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: Text('System'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: Text('Light'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        label: Text('Dark'),
                      ),
                    ],
                    selected: {c.themeMode},
                    onSelectionChanged: c.busy
                        ? null
                        : (s) => c.setThemeMode(s.first),
                  ),
                  const SizedBox(height: 14),
                  const Divider(),
                  const SizedBox(height: 4),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Point haptics',
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                    subtitle: Text(
                      'Light vibration when a point is scored.',
                      style: TextStyle(color: p.textMuted, fontSize: 13),
                    ),
                    value: c.haptics,
                    onChanged: c.busy ? null : c.setHaptics,
                  ),
                ],
              ),
            ),
            SaveError(c),
            const SizedBox(height: 28),
            Text(
              'Indoor volleyball rules',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            for (final entry in _rules.entries) ...[
              Text(
                entry.key,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                entry.value,
                style: TextStyle(
                  color: p.textMuted,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 18),
            ],
            const Divider(),
            const SizedBox(height: 16),
            Text(
              'Verified against FIVB Official Volleyball Rules 2025–2028 (rules 6, 7.6, 8.3, 9, 12, 14.4, and 18.2). Available offline; opening the source requires internet.',
              style: TextStyle(color: p.textMuted, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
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
                            'Could not open the browser. Copy the link below.',
                          ),
                        ),
                      );
                    }
                  }
                },
                icon: const Icon(Icons.open_in_new_rounded, size: 16),
                label: const Text('Official FIVB rules'),
              ),
            ),
            SelectableText(
              fivbSource,
              style: TextStyle(color: p.textMuted, fontSize: 12),
            ),
          ],
        ),
      );
    },
  );
}
