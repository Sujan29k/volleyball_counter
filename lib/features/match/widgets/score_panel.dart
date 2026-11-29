import 'package:flutter/material.dart';
import '../../../ui/design.dart';
import '../match.dart';

/// Clean, full-height scoring zone for one team (Light & Dark aware).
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
    final p = context.palette;
    final isDark = context.isDark;
    final accent = Color(match.colors[team]);
    final serving = match.server == team && match.status == MatchStatus.playing;
    final playing = match.status == MatchStatus.playing;
    final pressure = match.isMatchPoint(team)
        ? 'Match point'
        : match.isSetPoint(team)
        ? 'Set point'
        : null;
    final wins = match.wins[team];

    return Expanded(
      child: Material(
        color: serving
            ? Color.alphaBlend(
                accent.withValues(alpha: isDark ? 0.08 : 0.05),
                p.background,
              )
            : p.background,
        child: InkWell(
          splashColor: accent.withValues(alpha: 0.14),
          highlightColor: accent.withValues(alpha: 0.06),
          onTap: playing && !busy ? onAddPoint : null,
          onLongPress: playing && !busy ? onLongPressUndo : null,
          child: Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: serving ? accent : p.hairline,
                  width: serving ? 3 : 1,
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
                          horizontal: 16,
                          vertical: compact ? 8 : 20,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Team name & subtle serve dot
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (serving) ...[
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      color: accent,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 7),
                                ],
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 180,
                                  ),
                                  child: Text(
                                    match.names[team],
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: serving
                                          ? p.textPrimary
                                          : p.textMuted,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (pressure != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                pressure,
                                style: TextStyle(
                                  color: match.isMatchPoint(team)
                                      ? p.warning
                                      : accent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                            SizedBox(height: compact ? 4 : 10),

                            // Score figure (consistent box height keeps both sides aligned)
                            SizedBox(
                              height: compact ? 104 : 148,
                              width: compact ? 150 : 170,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Semantics(
                                  label:
                                      '${match.names[team]} score ${match.scores[team]}',
                                  liveRegion: true,
                                  excludeSemantics: true,
                                  child: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 140),
                                    child: Text(
                                      '${match.scores[team]}',
                                      key: ValueKey(match.scores[team]),
                                      style: TextStyle(
                                        color: accent,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                        letterSpacing: -4,
                                        fontSize: compact ? 104 : 148,
                                        fontWeight: FontWeight.w800,
                                        height: 1.0,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: compact ? 4 : 10),

                            // Quiet set count
                            Text(
                              wins == 1 ? '1 set' : '$wins sets',
                              style: TextStyle(
                                color: p.textMuted,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Quiet -1 button
                if (playing)
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      0,
                      16,
                      compact ? 8 : 16,
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: Size(44, compact ? 38 : 44),
                          backgroundColor: p.surface.withValues(alpha: 0.7),
                          foregroundColor: onRemovePoint != null
                              ? p.textMuted
                              : p.hairline,
                          side: BorderSide(
                            color: onRemovePoint != null
                                ? p.hairline
                                : p.hairline.withValues(alpha: 0.5),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: busy ? null : onRemovePoint,
                        child: const Text(
                          '−1',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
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
