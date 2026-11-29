import 'package:flutter/material.dart';
import '../../../ui/design.dart';
import '../match.dart';

/// Interactive half-court scoring panel for one team.
class ScorePanel extends StatelessWidget {
  final VolleyMatch match;
  final int team;
  final bool busy;
  final bool compact;
  final VoidCallback onAddPoint;
  final VoidCallback? onRemovePoint;
  final VoidCallback? onLongPressUndo;

  const ScorePanel({
    super.key,
    required this.match,
    required this.team,
    required this.busy,
    required this.compact,
    required this.onAddPoint,
    required this.onRemovePoint,
    required this.onLongPressUndo,
  });

  @override
  Widget build(BuildContext context) {
    final accent = Color(match.colors[team]);
    final serving = match.server == team && match.status == MatchStatus.playing;
    final playing = match.status == MatchStatus.playing;
    final pressure = match.pressureLabel(team);
    final wins = match.wins[team];
    final winsNeeded = match.rules.winsNeeded;

    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          splashColor: accent.withValues(alpha: 0.22),
          highlightColor: accent.withValues(alpha: 0.1),
          onTap: playing && !busy ? onAddPoint : null,
          onLongPress: playing && !busy ? onLongPressUndo : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  accent.withValues(alpha: serving ? 0.18 : 0.06),
                  accent.withValues(alpha: 0.03),
                ],
              ),
              border: Border(
                top: BorderSide(
                  color: accent.withValues(alpha: serving ? 1.0 : 0.22),
                  width: serving ? 4 : 1.5,
                ),
              ),
            ),
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: compact ? 8 : 16,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Team name & serving badge
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (serving)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 6),
                                    child: Icon(
                                      Icons.sports_volleyball,
                                      size: 16,
                                      color: accent,
                                    ),
                                  ),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 180,
                                  ),
                                  child: Text(
                                    match.names[team].toUpperCase(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: serving ? chalk : muted,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 1.4,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (pressure != null) ...[
                              const SizedBox(height: 6),
                              StatusPill(
                                label: pressure,
                                color: pressure == 'MATCH POINT'
                                    ? amber
                                    : accent,
                                filled: pressure == 'MATCH POINT',
                              ),
                            ],
                            SizedBox(height: compact ? 2 : 8),

                            // Animated score figure
                            Semantics(
                              label:
                                  '${match.names[team]} score ${match.scores[team]}',
                              liveRegion: true,
                              excludeSemantics: true,
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 160),
                                transitionBuilder: (child, anim) =>
                                    ScaleTransition(
                                      scale: Tween<double>(
                                        begin: 0.88,
                                        end: 1.0,
                                      ).animate(anim),
                                      child: FadeTransition(
                                        opacity: anim,
                                        child: child,
                                      ),
                                    ),
                                child: Text(
                                  '${match.scores[team]}',
                                  key: ValueKey(match.scores[team]),
                                  style: TextStyle(
                                    color: accent,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                    letterSpacing: -5,
                                    fontSize: compact ? 110 : 148,
                                    fontWeight: FontWeight.w900,
                                    height: 1.0,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: compact ? 4 : 10),

                            // Set win pips + SETS badge
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: accent.withValues(alpha: 0.3),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  for (var i = 0; i < winsNeeded; i++) ...[
                                    Container(
                                      width: 8,
                                      height: 8,
                                      margin: const EdgeInsets.only(right: 4),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: i < wins
                                            ? accent
                                            : accent.withValues(alpha: 0.22),
                                      ),
                                    ),
                                  ],
                                  const SizedBox(width: 4),
                                  Text(
                                    'SETS $wins',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 11,
                                      letterSpacing: 0.8,
                                      color: accent,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Dedicated -1 adjustment button
                if (playing)
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      10,
                      0,
                      10,
                      compact ? 6 : 12,
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: Size(44, compact ? 36 : 44),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          backgroundColor: ink.withValues(alpha: 0.55),
                          foregroundColor: accent,
                          side: BorderSide(
                            color: accent.withValues(
                              alpha: onRemovePoint != null ? 0.38 : 0.14,
                            ),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: busy ? null : onRemovePoint,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.remove_rounded, size: 16),
                              const SizedBox(width: 4),
                              Text(
                                '-1 ${match.names[team]}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
